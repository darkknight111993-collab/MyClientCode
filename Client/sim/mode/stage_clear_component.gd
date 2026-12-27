# @orig_class: CStageClearComponent
# @c_ref: ca_part1.c:sub_755F54 (L696025 ctor, case 14), sub_755BE4 (L695841 dtor), sub_7563FC (L696305 time limits & revival), sub_756F14 (L696874 RTTI CMapScriptStageClear XML load), sub_755C72 (L695860 tick), sub_75535F (L695462)
# @status: done
class_name StageClearComponent
extends MonsterComponent

# Exact C++ mode case ID in sub_73D4B0: case 14 -> CStageClearComponent
const MODE_CASE_ID: int = 14

# Exact time limits from ca_part1.c:sub_7563FC (L696305):
const TIME_LIMIT_DEFAULT_MS: int = 120000
const TIME_LIMIT_MAP_244_MS: int = 600000
const TIME_LIMIT_EXTENDED_MS: int = 330000
const EXTENDED_TIME_MAP_TYPES: Array[int] = [247, 131, 134]
const LONG_TIME_MAP_TYPE: int = 244

const PACKET_OP_STAGE_OBJ_340: int = 340
const PACKET_OP_STAGE_EVENT_580: int = 580

# Exact map-theme sets from ca_unpacked.exe:sub_988B51 / sub_988B7D / sub_988DB8
const SNOWY_CHAMP_MAP_TYPES: Array[int] = [116, 117, 118, 119, 121, 122]
const SEA_CHAMP_MAP_TYPES: Array[int] = [124, 125, 126, 127, 128, 129]
const BNB_OLYMPIC_MAP_TYPES: Array[int] = [131, 132, 133, 134, 136]

var stage_no: int = 1
var stage_idx: int = 0                         # 0-based stage index (sub_7B5B56; Horde checks stage_idx + 1 == 3 || 6)
var is_final_stage: bool = false               # this[15] in sub_7560FB
var time_limit_ms: int = TIME_LIMIT_DEFAULT_MS # this[19]
var clear_condition_flag: int = 1              # this[20]: 3 if sub_71CA34(script) else 1
var stage_packet_events: Array[Dictionary] = []
var active_stage_glyphs: Array[GameObject] = []


# @orig_method: 0x00755F54 CStageClearComponent::CStageClearComponent
func _init() -> void:
	super._init(MODE_CASE_ID, "CStageClearComponent")
	stage_no = 1
	stage_idx = 0
	is_final_stage = false
	time_limit_ms = TIME_LIMIT_DEFAULT_MS
	clear_condition_flag = 1
	stage_packet_events = []
	# sub_7563FC configures AddOn 6 revival with (0, 1, 1, 0)
	if revival_addon != null:
		revival_addon.allow_auto_revive = false
		revival_addon.consume_life_on_revive = true
		revival_addon.grant_invulnerable_on_revive = true
		revival_addon.reset_items_on_revive = false


# @orig_method: 0x007563FC CStageClearComponent::ComputeTimeLimitForMapType
static func compute_time_limit_ms(map_type: int) -> int:
	if map_type == LONG_TIME_MAP_TYPE:
		return TIME_LIMIT_MAP_244_MS
	if EXTENDED_TIME_MAP_TYPES.has(map_type):
		return TIME_LIMIT_EXTENDED_MS
	return TIME_LIMIT_DEFAULT_MS


# @orig_method: 0x007563FC CStageClearComponent::OnInitStage
func init_stage_clear(
	map_type: int,
	has_special_script_flag: bool = false,
	p_stage_idx: int = 0,
	p_is_final_stage: bool = false
) -> void:
	stage_idx = maxi(0, p_stage_idx)
	stage_no = stage_idx + 1
	is_final_stage = p_is_final_stage
	init_stage(stage_no)
	time_limit_ms = compute_time_limit_ms(map_type)
	clear_condition_flag = 3 if has_special_script_flag else 1
	if skill_addon != null:
		skill_slots = skill_addon.init_skill_slots(4) # sub_7BCE47
	stage_packet_events.clear()


# @orig_method: 0x00756F14 CStageClearComponent::BindAndLoadStageScript
# @c_ref: ca_part1.c:sub_756F14 (L696874): RTTI-casts CMapScript -> CMapScriptStageClear,
# reads UTF-16LE BOM / UTF-8 stage script XML and calls CMapScriptStageClear::sub_7546DF.
func bind_and_load_stage_script(
	play_map: PlayMap,
	xml_text: String = "",
	game_context: Variant = null,
	mon_level: int = 0,
	difficulty: int = 0,
	assets_root: String = "",
	current_tick: int = 0
) -> MapScriptStageClear:
	var sc_script: MapScriptStageClear = null
	if play_map != null:
		sc_script = play_map.get_stage_clear_script()
	if sc_script == null:
		sc_script = MapScriptStageClear.new()
		if play_map != null:
			play_map.map_scripts.append(sc_script)
	if not xml_text.is_empty():
		sc_script.load_stage_xml(xml_text, game_context, mon_level, difficulty, assets_root, current_tick)
	bind_map_script_stage_clear(sc_script)
	return sc_script


# @orig_method: 0x0075535F CStageClearComponent::MarkConditionMet
func mark_clear_condition_met() -> void:
	clear_condition_flag = 1


# @orig_method: 0x00755902 CStageClearComponent::InitOlympicShootingBomber
# @c_ref: ca_part1.c:695658-695694 / code_0346.c (RTTI cast CGOStageClearBomber -> CGOOlympicShootingBomber for themes 132 || 136)
static func is_olympic_shooting_theme(map_type: int) -> bool:
	return map_type == 132 or map_type == 136


# @orig_method: 0x00756621 CStageClearComponent::SpawnStartBanner
# @c_ref: ca_unpacked.exe:sub_756621 (249 -> StageChangeMonBig, 247 -> GolemRun_ready, 244 -> Antarctic_Ready, SnowyChamp, SeaChamp, BnbOlympic, else StageStart + 108 GolemGuide)
static func get_start_banner_candidates(map_type: int, p_stage_idx: int = 0) -> Array[String]:
	if p_stage_idx == 0:
		if map_type == 249:
			return [GOStageChangeGlyph.resolve_sprite_for_map(249), "Game/Start"]
		if map_type == 247:
			return ["Game/GolemRun_ready", "Game/Start"]
		if map_type == LONG_TIME_MAP_TYPE:
			return ["Antarctic/Antarctic_Ready", "Game/Start"]
		if SNOWY_CHAMP_MAP_TYPES.has(map_type):
			return [StartReadySnowyChampImage.SPRITE_KEY, "Game/Start"]
		if SEA_CHAMP_MAP_TYPES.has(map_type):
			return [StartReadySeaChampImage.SPRITE_KEY, "Game/Start"]
		if BNB_OLYMPIC_MAP_TYPES.has(map_type):
			return [StartReadyBnbOlympicImage.SPRITE_KEY, "Game/Start"]
	return ["Game/Start"]


# @orig_method: 0x00756621 CStageClearComponent::OnStageStart
func spawn_stage_start_glyphs(map_type: int) -> Array[GameObject]:
	var spawned: Array[GameObject] = []
	if stage_idx == 0:
		if map_type == 249:
			var chg := GOStageChangeGlyph.new()
			chg.init_for_map(249)
			spawned.append(chg)
		elif map_type == 247:
			var r247 := StartReadyImage.new("Game/GolemRun_ready")
			r247.init_ready(129, 134, 311)
			spawned.append(r247)
		elif map_type == LONG_TIME_MAP_TYPE:
			var r244 := StartReadyImage.new("Antarctic/Antarctic_Ready")
			r244.init_ready(92, 96, 378)
			spawned.append(r244)
		elif SNOWY_CHAMP_MAP_TYPES.has(map_type):
			spawned.append(StartReadySnowyChampImage.new())
		elif SEA_CHAMP_MAP_TYPES.has(map_type):
			spawned.append(StartReadySeaChampImage.new())
		elif BNB_OLYMPIC_MAP_TYPES.has(map_type):
			spawned.append(StartReadyBnbOlympicImage.new())
	if spawned.is_empty():
		var start_glyph := GOStageStartGlyph.new(stage_idx, 0, 0)
		start_glyph.play_stage_start(stage_idx + 1)
		spawned.append(start_glyph)
		if stage_idx == 0 and map_type == 108:
			spawned.append(StageClearGolemGuide.new())
	active_stage_glyphs.append_array(spawned)
	return spawned


# @orig_method: 0x00755898 CStageClearComponent::OnStageChange
func spawn_stage_change_glyph(map_type: int, next_stage_idx: int, next_is_final: bool = false) -> GOStageChangeGlyph:
	stage_idx = maxi(0, next_stage_idx)
	stage_no = stage_idx + 1
	is_final_stage = next_is_final
	var chg := GOStageChangeGlyph.new()
	chg.init_for_map(map_type)
	active_stage_glyphs.append(chg)
	return chg


# @orig_method: 0x007560FB CStageClearComponent::OnStageClear
func spawn_stage_clear_glyph() -> GameObject:
	var glyph: GameObject = null
	if is_final_stage:
		var all_clear := GOAllClearGlyph.new()
		all_clear.play_all_clear()
		glyph = all_clear
	else:
		var clear_glyph := GOStageClearGlyph.new(stage_idx)
		clear_glyph.play_stage_clear(stage_idx + 1)
		glyph = clear_glyph
	active_stage_glyphs.append(glyph)
	return glyph


# @orig_method: 0x00588D19 / 0x00756621
# @c_ref: code_0153.c (sub_588D19 stores a2/a3 in this[38]/this[39]; ONLY a4 is passed to sound player sub_6734D5)
static func get_start_banner_sound_id(map_type: int) -> int:
	if map_type == 247:
		return 311
	if map_type == LONG_TIME_MAP_TYPE:
		return 378
	return -1


# @orig_method: 0x007560FB CStageClearComponent::SpawnWinGlyph
# @c_ref: ca_part1.c:696122-696175 / code_0346.c (this[15] is_final_stage -> StageClear/ClearAll (sub_587987) else StageClear/Clear (sub_5875BF))
func get_win_banner_candidates() -> Array[String]:
	if is_final_stage:
		return ["StageClear/ClearAll", "StageClear/Clear", "Game/Win"]
	return ["StageClear/Clear", "Game/Win"]


# @orig_method: 0x00756CDA CStageClearComponent::HandlePacket
# @c_ref: ca_part1.c:696767-696822 / code_0346.c:
#   340 -> sub_728F9E(play_map, v15, v17, v18, v16, v8, v9, 10, "", v13)
#   580 -> sub_6E4431(game_ctx, v6)
#   else -> CMonsterComponent::sub_7B66EA (299, 357, 541-543)
func handle_monster_packet(opcode: int, payload: Dictionary = {}) -> bool:
	if opcode == PACKET_OP_STAGE_OBJ_340:
		var ev340: Dictionary = {
			"opcode": PACKET_OP_STAGE_OBJ_340,
			"obj_x": int(payload.get("v8", payload.get("x", 0))),
			"obj_y": int(payload.get("v9", payload.get("y", 0))),
			"flag_a": int(payload.get("v18", payload.get("flag_a", 0))),
			"flag_b": int(payload.get("v16", payload.get("flag_b", 0))),
			"param_1": int(payload.get("v15", payload.get("param_1", 0))),
			"param_2": int(payload.get("v17", payload.get("param_2", 0))),
			"param_3": int(payload.get("v13", payload.get("param_3", 0))),
			"layer": 10,
		}
		stage_packet_events.append(ev340)
		return true
	if opcode == PACKET_OP_STAGE_EVENT_580:
		var ev580: Dictionary = {
			"opcode": PACKET_OP_STAGE_EVENT_580,
			"event_id": int(payload.get("v6", payload.get("event_id", 0))),
		}
		stage_packet_events.append(ev580)
		return true
	return super.handle_monster_packet(opcode, payload)


# @orig_method: 0x00755C72 CStageClearComponent::Step
func step_stage_clear_component(delta_ms: int) -> void:
	super.step(delta_ms)
