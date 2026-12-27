# @orig_class: CMapScriptStageClear
# @c_ref: ca_part1.c:sub_7DFB75 (L820334 ctor), sub_75505C (L695386 dtor), sub_753AC9 (L694259 find boss), sub_75460C (L694826 reset), sub_7546A5 (L694872), sub_7546DF (L694883), sub_754AC5 (L695162 bgm timer), sub_754BF6 (L695211 tick), sub_754E58 (L695292), sub_75529F (L695413)
# @status: done
class_name MapScriptStageClear
extends MapScript

var stage_index: int = 0
var parser: StageClearScriptParser = null

# Parsed 372-byte SStageClearScriptObjectInfo records (global dword_E60AB8 in sub_4A1EEF)
var script_object_infos: Array[StageClearScriptObjectInfo] = []
# Active spawned script objects (this[6]..this[7] in CMapScriptStageClear)
var script_objects: Array[GONpcObject] = []

# Custom trigger registries (this+69 via sub_754E58 & this+73 via sub_75529F)
var custom_triggers: Array[Dictionary] = []
var trigger_id_to_name: Dictionary = {}

# Stage BGM / timer state (this[58], this[59], this[65] in sub_75460C / sub_754AC5)
var bgm_delay_ms: int = 0
var bgm_start_tick: int = 0
var bgm_track_index: int = -1
var bgm_name: String = ""
var bgm_schedule: Array[Dictionary] = []
var game_end_wait_ms: int = 0
var clear_bonuses: Array[Dictionary] = []


# @orig_method: 0x007DFB75 CMapScriptStageClear::CMapScriptStageClear
func _init() -> void:
	super._init("stageclearscript")
	stage_index = 0
	parser = StageClearScriptParser.new()
	script_object_infos = []
	script_objects = []
	custom_triggers = []
	trigger_id_to_name = {}
	bgm_delay_ms = 0
	bgm_start_tick = 0
	bgm_track_index = -1
	bgm_name = ""
	bgm_schedule = []
	game_end_wait_ms = 0
	clear_bonuses = []


# @orig_method: 0x007546A5 CMapScriptStageClear::LoadFromXml
# @c_ref: ca_part1.c:sub_7546A5 (L694872) -> sub_4A217F (L131486) -> sub_4A1EEF (L131330)
func load_from_xml(
	xml_text: String,
	game_context: Variant = null,
	mon_level: int = 0,
	difficulty: int = 0,
	assets_root: String = "",
	current_tick: int = 0
) -> int:
	script_object_infos.clear()
	script_objects.clear()
	custom_triggers.clear()
	trigger_id_to_name.clear()
	return _load_and_spawn(xml_text, game_context, mon_level, difficulty, assets_root, current_tick)


# @orig_method: 0x007546DF CMapScriptStageClear::LoadStageXml
# @c_ref: ca_part1.c:sub_7546DF (L694883) -> sub_4A21DD (L131502) -> sub_4A1EEF (L131330)
func load_stage_xml(
	xml_text: String,
	game_context: Variant = null,
	mon_level: int = 0,
	difficulty: int = 0,
	assets_root: String = "",
	current_tick: int = 0
) -> int:
	return _load_and_spawn(xml_text, game_context, mon_level, difficulty, assets_root, current_tick)


func _load_and_spawn(
	xml_text: String,
	game_context: Variant,
	mon_level: int,
	difficulty: int,
	assets_root: String,
	current_tick: int
) -> int:
	var parsed: Dictionary = parser.parse_stage_clear_xml(xml_text, mon_level, difficulty, assets_root)
	bgm_name = str(parsed.get("bgm_name", ""))
	bgm_schedule.clear()
	for be: Variant in parsed.get("bgm_schedule", []):
		if be is Dictionary:
			bgm_schedule.append(be as Dictionary)
	game_end_wait_ms = int(parsed.get("game_end_wait_ms", 0))
	clear_bonuses.clear()
	for cb: Variant in parsed.get("clear_bonuses", []):
		if cb is Dictionary:
			clear_bonuses.append(cb as Dictionary)
	var ct_list: Array = parsed.get("custom_triggers", [])
	for ct: Variant in ct_list:
		if ct is Dictionary:
			register_custom_trigger(
				int(ct.get("trigger_id", -1)),
				str(ct.get("trigger_type", "")),
				int(ct.get("event_code", -1))
			)

	var infos: Array = parsed.get("object_infos", [])
	var spawned_count: int = 0
	var next_id: int = script_objects.size() + 1
	for item: Variant in infos:
		if not (item is StageClearScriptObjectInfo):
			continue
		var info: StageClearScriptObjectInfo = item as StageClearScriptObjectInfo
		script_object_infos.append(info)
		# sub_4A1EEF (L131445): only spawn immediately when fromStart (info[17]) is true
		if info.from_start:
			var npc: GONpcObject = NpcObjectFactory.create_npc_object(info.object_type, next_id)
			if npc != null:
				next_id += 1
				register_script_object(npc)
				# vtable+244: InitFromScriptInfo(context, info)
				var ctx_arg: Variant = game_context if game_context != null else self
				npc.init_from_script_info(ctx_arg, info, current_tick)
				spawned_count += 1
	return spawned_count


# @c_ref: CMapScriptStageClear vtable+32 (register spawned CScriptObject* into this[6]..this[7])
func register_script_object(npc: GONpcObject) -> void:
	if npc != null and not script_objects.has(npc):
		script_objects.append(npc)


# @orig_method: 0x00753AC9 CMapScriptStageClear::FindBossScriptObject
# @c_ref: ca_part1.c:sub_753AC9 (L694259): queries vtable+48(13, 0, &v5) (isBoss) across this[6]..this[7]
func find_boss_script_object() -> GONpcObject:
	for npc: GONpcObject in script_objects:
		if npc != null and npc.is_boss:
			return npc
	return null


# @orig_method: 0x00754E58 CMapScriptStageClear::RegisterCustomTrigger
func register_custom_trigger(trigger_id: int, trigger_name: String, event_code: int = -1) -> void:
	custom_triggers.append({
		"trigger_id": trigger_id,
		"trigger_name": trigger_name,
		"event_code": event_code,
	})
	register_trigger_name(trigger_id, trigger_name)


# @orig_method: 0x0075529F CMapScriptStageClear::RegisterTriggerName
func register_trigger_name(trigger_id: int, trigger_name: String) -> void:
	trigger_id_to_name[trigger_id] = trigger_name


# @c_ref: ca_part1.c:sub_7DAEAB (CMonSeason2Component pushes {idx, 3, 150} entries to CMapScriptStageClear)
func push_stage_entry(slot_idx: int, param_a: int, param_b: int) -> void:
	bgm_schedule.append({
		"slot": slot_idx,
		"param_a": param_a,
		"param_b": param_b,
	})


# @orig_method: 0x00754AC5 CMapScriptStageClear::StepBgmTimer
# @c_ref: ca_part1.c:sub_754AC5 (L695162): 30 * (cur_tick - this[59]) >= this[58]
func step_bgm_timer(current_tick: int) -> bool:
	if bgm_delay_ms <= 0:
		return false
	if 30 * (current_tick - bgm_start_tick) >= bgm_delay_ms:
		bgm_start_tick = current_tick
		return true
	return false


# @orig_method: 0x00754BF6 CMapScriptStageClear::StepScript
# @c_ref: ca_part1.c:sub_754BF6 (L695211): calls sub_754AC5 then ticks each CScriptObject* via vtable+20 (sub_7E0B1F)
func step_stage_clear(
	current_tick: int,
	grid: TileGrid = null,
	bombers: Array[GOBomber] = [],
	bomb_cells: Dictionary = {},
	passable_tiles: Dictionary = {}
) -> void:
	step_bgm_timer(current_tick)
	for npc: GONpcObject in script_objects:
		if npc != null and npc.is_valid and npc.script_obj != null:
			if npc.max_hp > 0 and npc.hp <= 0:
				continue
			npc.script_obj.step_script(current_tick, grid, bombers, bomb_cells, passable_tiles)


# @orig_method: 0x0075460C CMapScriptStageClear::Reset
# @c_ref: ca_part1.c:sub_75460C (L694826): resets bgm timers (this[59]=0, this[58]=0, this[65]=-1) and script objects
func reset_stage_clear() -> void:
	bgm_start_tick = 0
	bgm_delay_ms = 0
	bgm_track_index = -1
	for npc: GONpcObject in script_objects:
		if npc != null and npc.script_obj != null:
			npc.script_obj.reset()
