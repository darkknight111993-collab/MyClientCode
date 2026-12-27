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
var skill_provider: MonSeason2SkillProvider = null # sub_7DB601 -> sub_57017F (4 slots)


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
	skill_provider = MonSeason2SkillProvider.new(self, 4)
	skill_slots = skill_provider.get_skill_slots().duplicate()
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


const PACKET_OP_MON_SEASON2_169: int = 169
const SFX_RECOVERY_358: int = 358
const FX_RECOVERY_SPRITE: String = "Monster2nd/Effect_Recovery"
const COMBO_GLYPH_S2_OFFSET_X: int = -60
const COMBO_GLYPH_S2_OFFSET_Y: int = -70

var packet_169_fx_events: Array[Dictionary] = []
var slot_sync_states: Dictionary = {}   # int(slot 0..3) -> {v31, v43, v41, v45}


func is_boss_stage() -> bool:
	return is_final_stage


func get_start_banner_candidates() -> Array[String]:
	if is_final_stage:
		if stage_type == STAGE_TYPE_115:
			return [GOMonS2BossIn.SPRITE_STAGE_115, GOMonS2FinalReadyImage.SPRITE_STAGE_115, "Game/Start"]
		return [GOMonS2BossIn.SPRITE_STAGE_113, GOMonS2FinalReadyImage.SPRITE_STAGE_113, "Game/Start"]
	if stage_type == STAGE_TYPE_115:
		return [GOMonS2ReadyImage.SPRITE_STAGE_115, "Game/Start"]
	return [GOMonS2ReadyImage.SPRITE_STAGE_113, "Game/Start"]


# @orig_method: 0x007DBE7B CMonSeason2Component::HandlePacket169
# @c_ref: ca_part1.c:816980-817213 / code_0402.c (cases 0..7):
#   0: sync boss/slot state (sub_7D3E91)
#   1: skill / missile dispatch (sub_979CC9 / sub_97988E)
#   2: summon / sub-object (sub_7DB35F)
#   3: change slot/NPC state (sub_7DA96D)
#   4 & 5: recovery (sub_7D41B2), Monster2nd/Effect_Recovery (sub_7DCDD6, 180 B), SFX 358 (sub_6734D5)
#   6: CGOComboGlyphEffect (sub_7A6B75) at (x - 60, y - 70)
#   7: sync 4 slots (0..3) HP/shield bytes (sub_7D4172)
func handle_mon_season2_packet_169(sub_op: int, slot_or_idx: int, payload: Dictionary = {}) -> bool:
	match sub_op:
		0:
			var s_a: int = int(payload.get("v53", payload.get("state_a", 0)))
			var s_b: int = int(payload.get("v52", payload.get("state_b", 0)))
			slot_sync_states[slot_or_idx] = {"case": 0, "state_a": s_a, "state_b": s_b}
			packet_169_fx_events.append({"case": 0, "slot": slot_or_idx, "state_a": s_a, "state_b": s_b})
			return true
		1:
			var skill_id: int = int(payload.get("skill_id", payload.get("v36", 0)))
			var is_special: bool = bool(payload.get("is_special", payload.get("v37", false)))
			packet_169_fx_events.append({"case": 1, "slot": slot_or_idx, "skill_id": skill_id, "is_special": is_special})
			return true
		2:
			packet_169_fx_events.append({"case": 2, "slot": slot_or_idx, "data": payload.duplicate()})
			return true
		3:
			var new_state: int = int(payload.get("state", payload.get("v14", 0)))
			slot_sync_states[slot_or_idx] = {"case": 3, "state": new_state}
			packet_169_fx_events.append({"case": 3, "slot": slot_or_idx, "state": new_state})
			return true
		4, 5:
			var amount: int = int(payload.get("amount", payload.get("v15", 0)))
			last_sfx_id = SFX_RECOVERY_358
			packet_169_fx_events.append({
				"case": sub_op,
				"slot": slot_or_idx,
				"amount": amount,
				"sprite": FX_RECOVERY_SPRITE,
				"sfx_id": SFX_RECOVERY_358,
				"x": int(payload.get("x", 0)),
				"y": int(payload.get("y", 0)),
			})
			return true
		6:
			var combo_val: int = int(payload.get("combo", payload.get("value", 0)))
			var tx: int = int(payload.get("x", 0)) + COMBO_GLYPH_S2_OFFSET_X
			var ty: int = int(payload.get("y", 0)) + COMBO_GLYPH_S2_OFFSET_Y
			var glyph_ev: Dictionary = {
				"case": 6,
				"slot": slot_or_idx,
				"combo": combo_val,
				"x": tx,
				"y": ty,
				"effect_class": "CGOComboGlyphEffect",
			}
			spawned_combo_glyphs.append(glyph_ev)
			packet_169_fx_events.append(glyph_ev)
			return true
		7:
			var entries: Array = payload.get("slots", []) as Array
			for idx: int in range(mini(4, entries.size())):
				if typeof(entries[idx]) != TYPE_DICTIONARY:
					continue
				var entry: Dictionary = entries[idx] as Dictionary
				if not bool(entry.get("present", true)):
					continue
				var sync_rec: Dictionary = {
					"v31": int(entry.get("hp", entry.get("v31", 0))),
					"v43": int(entry.get("max_hp", entry.get("v43", 0))),
					"v41": int(entry.get("shield", entry.get("v41", 0))),
					"v45": int(entry.get("flags", entry.get("v45", 0))),
				}
				slot_sync_states[idx] = sync_rec
			if payload.has("boss_hp") and boss_hp_bar != null and boss_hp_bar.bound_boss != null:
				boss_hp_bar.bound_boss.hp = maxi(0, int(payload.get("boss_hp", boss_hp_bar.bound_boss.hp)))
				if payload.has("boss_max_hp"):
					boss_hp_bar.bound_boss.max_hp = maxi(1, int(payload.get("boss_max_hp", boss_hp_bar.bound_boss.max_hp)))
				boss_hp_bar.sync_from_boss()
			packet_169_fx_events.append({"case": 7, "slots_synced": entries.size()})
			return true
		_:
			return false


func handle_monster_packet(opcode: int, payload: Dictionary = {}) -> bool:
	if opcode == PACKET_OP_MON_SEASON2_169:
		return handle_mon_season2_packet_169(
			int(payload.get("sub_op", payload.get("case", -1))),
			int(payload.get("slot", payload.get("target_slot", 0))),
			payload
		)
	return super.handle_monster_packet(opcode, payload)


func step_banners() -> void:
	if boss_in_banner != null:
		boss_in_banner.step_banner()
	if ready_banner != null:
		ready_banner.step_banner()
	if final_ready_banner != null:
		final_ready_banner.step_banner()
