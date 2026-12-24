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

var stage_no: int = 1
var time_limit_ms: int = TIME_LIMIT_DEFAULT_MS # this[19]
var clear_condition_flag: int = 1              # this[20]: 3 if sub_71CA34(script) else 1


# @orig_method: 0x00755F54 CStageClearComponent::CStageClearComponent
func _init() -> void:
	super._init(MODE_CASE_ID, "CStageClearComponent")
	stage_no = 1
	time_limit_ms = TIME_LIMIT_DEFAULT_MS
	clear_condition_flag = 1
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
func init_stage_clear(map_type: int, has_special_script_flag: bool = false) -> void:
	init_stage(stage_no)
	time_limit_ms = compute_time_limit_ms(map_type)
	clear_condition_flag = 3 if has_special_script_flag else 1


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


# @orig_method: 0x00755C72 CStageClearComponent::Step
func step_stage_clear_component(delta_ms: int) -> void:
	super.step(delta_ms)
