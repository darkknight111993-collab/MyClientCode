# @orig_class: CScriptObject
# @c_ref: ca_part1.c:sub_7E0CD4 (L821359 ctor), sub_7E0BA7 (L821299 dtor), sub_7E0C26 (L821330 init), sub_7E098E (L821161), sub_7E09E4 (L821177), sub_7E0B1F (L821270), sub_7E0A7B (L821233)
# @status: done
class_name ScriptObject
extends RefCounted

# C++ fields on CScriptObject:
# this[1]  = context (CGameContext*)
# this[2]  = default trigger id (init -1)
# this[3]  = createDefault trigger id (init -1)
# this[4..7]  = listenPuzzle vector
# this[8..11] = listenTriggerId vector
# this[12..13] = script_param_0, script_param_1 (v5[40..41])
# this[14] = action_runner (sub_7E1A93 / sub_7E1E58)
# this[15] = trigger_manager (sub_7E28C7 / sub_7E2937)
# this[16] = finished/flag (sub_7E0A68 / sub_7E0A6C)
# this[17] = object_class (v5[16], init -1)

var owner: Variant = null
var game_context: Variant = null
var default_trigger_id: int = -1
var create_default_trigger_id: int = -1
var listen_puzzle: Array[int] = []
var listen_trigger_id: Array[int] = []
var script_param_0: int = 0
var script_param_1: int = 0
var script_flag: int = 0
var object_class: int = -1

# Runtime trigger/action tables populated by sub_7E098E & sub_7E09E4
var action_lists: Dictionary = {}
var trigger_time_blocks: Array[Dictionary] = []
var time_relative_base_ms: int = 0
var current_time_block_index: int = 0
var active_action_list_name: String = ""
var active_action_index: int = 0
var last_triggered_event_id: int = -1


# @orig_method: 0x007E0CD4 CScriptObject::CScriptObject
func _init(p_owner: Variant = null) -> void:
	owner = p_owner
	default_trigger_id = -1
	create_default_trigger_id = -1
	listen_puzzle = []
	listen_trigger_id = []
	script_param_0 = 0
	script_param_1 = 0
	script_flag = 0
	object_class = -1
	action_lists = {}
	trigger_time_blocks = []
	time_relative_base_ms = 0
	current_time_block_index = 0
	active_action_list_name = ""
	active_action_index = 0
	last_triggered_event_id = -1


# @orig_method: 0x007E0C26 CScriptObject::InitFromScriptInfo
# @c_ref: ca_part1.c:L821330-821356
func init_from_script_info(p_context: Variant, info: StageClearScriptObjectInfo, current_tick: int = 0) -> void:
	game_context = p_context
	if info == null:
		return
	object_class = info.object_class
	# sub_7E098E: bind action lists (a2 + 112)
	init_action_lists(info)
	# sub_7E09E4: bind trigger time-blocks (a2 + 96) with timeRelative offset (30 * cur_tick if a2[19])
	init_triggers(info, current_tick)
	# Advance initial time block for 30 * cur_tick (sub_7E2099)
	update_time_block(30 * current_tick)
	# L821347: if create_default_trigger_id != -1 && info.use_create_default && has_trigger(...)
	if create_default_trigger_id != -1 and info.use_create_default and has_trigger(create_default_trigger_id):
		dispatch_trigger(create_default_trigger_id)
		return
	if default_trigger_id != -1:
		dispatch_trigger(default_trigger_id)
	listen_puzzle = info.listen_puzzle.duplicate()
	listen_trigger_id = info.listen_trigger_id.duplicate()
	script_param_0 = info.script_param_0
	script_param_1 = info.script_param_1


# @orig_method: 0x007E098E CScriptObject::InitActionLists
func init_action_lists(info: StageClearScriptObjectInfo) -> void:
	action_lists = info.action_lists.duplicate(true)


# @orig_method: 0x007E09E4 CScriptObject::InitTriggers
func init_triggers(info: StageClearScriptObjectInfo, current_tick: int = 0) -> void:
	trigger_time_blocks = []
	for blk: Dictionary in info.trigger_time_blocks:
		trigger_time_blocks.append(blk.duplicate(true))
	# L821190: if ( *(a2 + 76) ) v4 = 30 * sub_6E2146(ctx)
	time_relative_base_ms = 30 * current_tick if info.time_relative else 0
	current_time_block_index = 0


# @c_ref: ca_part1.c:sub_7E2099 (time-block advancement based on 30 * cur_tick)
func update_time_block(elapsed_ms: int) -> bool:
	if trigger_time_blocks.is_empty():
		return false
	var prev_idx: int = current_time_block_index
	var rel_ms: int = elapsed_ms - time_relative_base_ms
	for i: int in range(trigger_time_blocks.size()):
		var until_ms: int = int(trigger_time_blocks[i].get("until_ms", -1))
		if until_ms < 0 or rel_ms <= until_ms:
			current_time_block_index = i
			return current_time_block_index != prev_idx
	current_time_block_index = trigger_time_blocks.size() - 1
	return current_time_block_index != prev_idx


# @orig_method: 0x007E0AD3 CScriptObject::HasTrigger
func has_trigger(trigger_id: int) -> bool:
	return not resolve_action_list_for_trigger(trigger_id).is_empty()


# @c_ref: ca_part1.c:sub_7E21B2 (lookup actionList name for trigger_id in active time block)
func resolve_action_list_for_trigger(trigger_id: int) -> String:
	if trigger_time_blocks.is_empty():
		return ""
	var idx: int = clampi(current_time_block_index, 0, trigger_time_blocks.size() - 1)
	var triggers: Array = trigger_time_blocks[idx].get("triggers", [])
	for trig: Variant in triggers:
		if trig is Dictionary and int(trig.get("type_id", -1)) == trigger_id:
			return str(trig.get("action_list", ""))
	return ""


# @orig_method: 0x007E0A7B CScriptObject::DispatchTrigger
func dispatch_trigger(trigger_id: int) -> bool:
	last_triggered_event_id = trigger_id
	var action_list_name: String = resolve_action_list_for_trigger(trigger_id)
	if action_list_name.is_empty():
		return false
	if not action_lists.has(action_list_name):
		return false
	active_action_list_name = action_list_name
	active_action_index = 0
	return true


# @orig_method: 0x007E0B1F CScriptObject::UpdateScript
func step_script(current_tick: int) -> void:
	if update_time_block(30 * current_tick) and default_trigger_id != -1:
		dispatch_trigger(default_trigger_id)


# @orig_method: 0x007E0A68 CScriptObject::GetFlag
func get_flag() -> int:
	return script_flag


# @orig_method: 0x007E0A6C CScriptObject::SetFlag
func set_flag() -> void:
	script_flag = 1


# @orig_method: 0x007E0A77 CScriptObject::GetClass
func get_object_class() -> int:
	return object_class


# @orig_method: 0x007E0BA7 CScriptObject::~CScriptObject
func reset() -> void:
	active_action_list_name = ""
	active_action_index = 0
	current_time_block_index = 0
	last_triggered_event_id = -1
	script_flag = 0
