# @orig_class: CMonSeason2Component
# @c_ref: ca_part1.c:sub_7DB11E (L816225 ctor, case 22), sub_7DB1EA (L816257 dtor), sub_7DB74D (L816557 init), sub_7DB4ED (L816398 CMonSeasonBossHP bind), sub_7DB35F (L816318), sub_7DAEAB (L816088), L816054-816085 (banners)
# @status: done
class_name MonSeason2Component
extends MonsterComponent

# Exact C++ mode case ID in sub_73D4B0: case 22 -> CMonSeason2Component
const MODE_CASE_ID: int = 22
# Exact constants from ca_part1.c:sub_7DB74D (L816557):
const TIME_LIMIT_MS: int = 300000          # this[19] = 300000 (5 minutes)
const STAGE_TYPE_113: int = 113
const STAGE_TYPE_115: int = 115
const STAGE_ENTRY_PARAM_A: int = 3         # sub_7DAEAB pushes {0..2, 3, 150}
const STAGE_ENTRY_PARAM_B: int = 150

var season: int = 2
var stage_type: int = STAGE_TYPE_113       # 113 or 115 passed to banner ctors
var is_final_stage: bool = false           # this[15] in L816054-816085
var time_limit_ms: int = TIME_LIMIT_MS     # this[19]
var clear_condition_flag: int = 1          # this[20]: 3 if sub_71CA34(script) else 1

var boss_in_banner: GOMonS2BossIn = null
var ready_banner: GOMonS2ReadyImage = null
var final_ready_banner: GOMonS2FinalReadyImage = null
var hp_ui: MonSeason2HpUI = null


# @orig_method: 0x007DB11E CMonSeason2Component::CMonSeason2Component
func _init(p_stage_type: int = STAGE_TYPE_113) -> void:
	super._init(MODE_CASE_ID, "CMonSeason2Component")
	season = 2
	stage_type = p_stage_type
	is_final_stage = false
	time_limit_ms = TIME_LIMIT_MS
	clear_condition_flag = 1
	boss_in_banner = null
	ready_banner = null
	final_ready_banner = null
	hp_ui = MonSeason2HpUI.new()
	# sub_7DB601 configures AddOn 6 revival with (0, 1, 1, 0)
	if revival_addon != null:
		revival_addon.allow_auto_revive = false
		revival_addon.consume_life_on_revive = true
		revival_addon.grant_invulnerable_on_revive = true
		revival_addon.reset_items_on_revive = false


# @orig_method: 0x007DB74D CMonSeason2Component::InitMonSeason2
# @c_ref: ca_part1.c:sub_7DB74D (L816557): sets this[20]=1 (or 3), this[19]=300000,
# configures revival AddOn 6 (0,1,1,0), calls sub_7DAEAB when player/entry count >= 3.
func init_mon_season2(
	p_is_final_stage: bool = false,
	p_stage_type: int = STAGE_TYPE_113,
	has_special_script_flag: bool = false,
	entry_count: int = 0
) -> void:
	init_stage(1)
	is_final_stage = p_is_final_stage
	stage_type = p_stage_type
	time_limit_ms = TIME_LIMIT_MS
	clear_condition_flag = 3 if has_special_script_flag else 1
	if entry_count >= 3 and map_script != null:
		push_default_stage_entries()
	spawn_stage_banners()


# @orig_method: 0x007DB4ED CMonSeason2Component::BindMapScriptAndBossHP
# @c_ref: ca_part1.c:sub_7DB4ED (L816398): RTTI-casts CMapScript -> CMapScriptStageClear
# and constructs CMonSeasonBossHP(map_script, game_context).
func bind_map_script_and_boss_hp(play_map: PlayMap, game_context: Variant = null) -> MonSeasonBossHP:
	var sc_script: MapScriptStageClear = null
	if play_map != null:
		sc_script = play_map.get_stage_clear_script()
	bind_map_script_stage_clear(sc_script)
	boss_hp_bar = MonSeasonBossHP.new(sc_script, game_context)
	if sc_script != null:
		var boss: GONpcObject = sc_script.find_boss_script_object()
		if boss != null:
			boss_hp_bar.bind_boss(boss)
	return boss_hp_bar


# @orig_method: 0x007DAEAB CMonSeason2Component::PushStageEntries
# @c_ref: ca_part1.c:sub_7DAEAB (L816088): pushes 3 entries {0..2, 3, 150} to CMapScriptStageClear
func push_default_stage_entries() -> void:
	if map_script == null:
		return
	for i: int in range(3):
		map_script.push_stage_entry(i, STAGE_ENTRY_PARAM_A, STAGE_ENTRY_PARAM_B)


# @c_ref: ca_part1.c:L816054-816085: if this[15] (is_final_stage), spawns CGOMonS2BossIn + CGOMonS2FinalReadyImage;
# otherwise spawns CGOMonS2ReadyImage.
func spawn_stage_banners() -> void:
	if is_final_stage:
		boss_in_banner = GOMonS2BossIn.new(stage_type)
		boss_in_banner.play_boss_in()
		final_ready_banner = GOMonS2FinalReadyImage.new(stage_type)
		ready_banner = null
	else:
		ready_banner = GOMonS2ReadyImage.new(stage_type)
		boss_in_banner = null
		final_ready_banner = null


func is_boss_stage() -> bool:
	return is_final_stage


func step_banners() -> void:
	if boss_in_banner != null:
		boss_in_banner.step_banner()
	if ready_banner != null:
		ready_banner.step_banner()
	if final_ready_banner != null:
		final_ready_banner.step_banner()
