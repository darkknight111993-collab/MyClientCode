# @orig_class: CScriptObject
# @c_ref: ca_part1.c:sub_7E0CD4 (L821359 ctor), sub_7E0BA7 (L821299 dtor), sub_7E0C26 (L821330 init), sub_7E098E (L821161), sub_7E09E4 (L821177), sub_7E0B1F (L821270), sub_7E0A7B (L821233), sub_7E16AE (L821889 CActionRunner::Update), sub_7E15FA (L821860 NextAction), sub_7E15CC (L821851 NextActionList), sub_773AA7 (CMapActionObjState), sub_7748EF/sub_774302/sub_77436A/sub_7743B4 (CMapActionPattern), sub_778043/sub_77818C/sub_778FB9/sub_778D84/sub_778849/sub_77872C (CPatternHandler*), sub_777C29/sub_777CD3 (CMapActionWait), sub_777AE5/sub_777B39 (CMapActionTurn), sub_77234D (CMapActionMove), sub_772B03 (CMapActionObjAnim)
# @status: done
class_name ScriptObject
extends RefCounted

# Pattern handler IDs matching CMapActionPattern::sub_774171 (ca_part1.c:L721676-721708)
const PATTERN_NONE: int = 0
const PATTERN_LINE: int = 1
const PATTERN_FREE: int = 2
const PATTERN_CHASE: int = 3
const PATTERN_AVOID: int = 4
const PATTERN_DEFENSE: int = 5
const PATTERN_MON_CHASE: int = 6

# Max instantaneous actions chained in a single tick (guard against zero-duration loops)
const MAX_CHAINED_ACTIONS_PER_TICK: int = 16

# C++ fields on CScriptObject:
# this[1]    = context (CGameContext*)
# this[2]    = default trigger id (init -1; set to 0 in CGONpcBasicMon::sub_75F186 L705100)
# this[3]    = createDefault trigger id (init -1)
# this[4..7] = listenPuzzle vector
# this[8..11]= listenTriggerId vector
# this[12..13]= script_param_0, script_param_1 (v5[40..41])
# this[14]   = action_runner (sub_7E1A93 / sub_7E1E58)
# this[15]   = trigger_manager (sub_7E28C7 / sub_7E2937)
# this[16]   = finished/flag (sub_7E0A68 / sub_7E0A6C)
# this[17]   = object_class (v5[16], init -1)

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
var _action_lists_lower: Dictionary = {}
var trigger_time_blocks: Array[Dictionary] = []
var time_relative_base_ms: int = 0
var current_time_block_index: int = 0
var active_action_list_name: String = ""
var active_action_index: int = 0
var last_triggered_event_id: int = -1

# Active CMapAction execution state (CActionRunner sub_7E16AE)
var _action_initialized: bool = false
var _action_start_tick: int = 0
var _action_duration_ms: int = 0
var _pattern_func_id: int = PATTERN_NONE
var _pattern_event_id: int = PATTERN_NONE
var _pattern_user_dist: int = 5
var _pattern_wait_flag: bool = false
var _pattern_think_flag: bool = true
var _pattern_first_tick: bool = true
var _pattern_prev_open_neighbors: int = -1
var _pattern_prev_cell: Vector2i = Vector2i(-1, -1)
var _move_target_dir: int = -1
var _move_remaining_px: float = 0.0
var _rng := RandomNumberGenerator.new()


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
	_action_lists_lower = {}
	trigger_time_blocks = []
	time_relative_base_ms = 0
	current_time_block_index = 0
	active_action_list_name = ""
	active_action_index = 0
	last_triggered_event_id = -1
	_reset_action_runtime()
	_rng.randomize()


func _reset_action_runtime() -> void:
	_action_initialized = false
	_action_start_tick = 0
	_action_duration_ms = 0
	_pattern_func_id = PATTERN_NONE
	_pattern_event_id = PATTERN_NONE
	_pattern_user_dist = 5
	_pattern_wait_flag = false
	_pattern_think_flag = true
	_pattern_first_tick = true
	_pattern_prev_open_neighbors = -1
	_pattern_prev_cell = Vector2i(-1, -1)
	_move_target_dir = -1
	_move_remaining_px = 0.0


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
	# L821350-821354: copy listenPuzzle, listenTriggerId, script_param_0..1
	listen_puzzle = info.listen_puzzle.duplicate()
	listen_trigger_id = info.listen_trigger_id.duplicate()
	script_param_0 = info.script_param_0
	script_param_1 = info.script_param_1
	# L821347-821349: if create_default_trigger_id != -1 && info.use_create_default && has_trigger(...)
	if create_default_trigger_id != -1 and info.use_create_default and has_trigger(create_default_trigger_id):
		dispatch_trigger(create_default_trigger_id)
		return
	if default_trigger_id != -1:
		dispatch_trigger(default_trigger_id)


# @orig_method: 0x007E098E CScriptObject::InitActionLists
func init_action_lists(info: StageClearScriptObjectInfo) -> void:
	action_lists = info.action_lists.duplicate(true)
	_action_lists_lower.clear()
	for k: Variant in action_lists.keys():
		_action_lists_lower[str(k).to_lower()] = str(k)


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


func _resolve_action_list_key(name: String) -> String:
	if name.is_empty():
		return ""
	if action_lists.has(name):
		return name
	var low: String = name.to_lower()
	if _action_lists_lower.has(low):
		return str(_action_lists_lower[low])
	for k: Variant in action_lists.keys():
		if str(k).to_lower() == low:
			_action_lists_lower[low] = str(k)
			return str(k)
	return ""


# @orig_method: 0x007E0A7B CScriptObject::DispatchTrigger
func dispatch_trigger(trigger_id: int) -> bool:
	last_triggered_event_id = trigger_id
	var raw_name: String = resolve_action_list_for_trigger(trigger_id)
	var resolved: String = _resolve_action_list_key(raw_name)
	if resolved.is_empty():
		return false
	active_action_list_name = resolved
	active_action_index = 0
	_reset_action_runtime()
	return true


# @orig_method: 0x007E15CC CActionRunner::SwitchActionList
func _switch_action_list(next_name: String) -> bool:
	var resolved: String = _resolve_action_list_key(next_name)
	if resolved.is_empty():
		active_action_list_name = ""
		active_action_index = 0
		_reset_action_runtime()
		return false
	active_action_list_name = resolved
	active_action_index = 0
	_reset_action_runtime()
	return true


# @orig_method: 0x007E15FA CActionRunner::AdvanceAction
func _advance_action() -> bool:
	var list_key: String = _resolve_action_list_key(active_action_list_name)
	if list_key.is_empty():
		return false
	var list_def: Dictionary = action_lists[list_key] as Dictionary
	var actions: Array = list_def.get("actions", [])
	active_action_index += 1
	_reset_action_runtime()
	if active_action_index >= actions.size():
		var next_name: String = str(list_def.get("next", ""))
		if next_name.is_empty():
			active_action_list_name = ""
			active_action_index = 0
			return false
		return _switch_action_list(next_name)
	return true


# @orig_method: 0x007E0B1F CScriptObject::UpdateScript -> sub_7E16AE CActionRunner::Update
func step_script(
	current_tick: int,
	grid: TileGrid = null,
	bombers: Array[GOBomber] = [],
	bomb_cells: Dictionary = {},
	passable_tiles: Dictionary = {}
) -> void:
	# L821281-821289: time-block transition dispatches default trigger
	if update_time_block(30 * current_tick) and default_trigger_id != -1:
		dispatch_trigger(default_trigger_id)
	# L821293 -> sub_7E16AE: step active CMapAction
	if active_action_list_name.is_empty():
		return
	var chained: int = 0
	while chained < MAX_CHAINED_ACTIONS_PER_TICK and not active_action_list_name.is_empty():
		var list_key: String = _resolve_action_list_key(active_action_list_name)
		if list_key.is_empty():
			active_action_list_name = ""
			break
		var list_def: Dictionary = action_lists[list_key] as Dictionary
		var actions: Array = list_def.get("actions", [])
		if actions.is_empty():
			var next_name: String = str(list_def.get("next", ""))
			if next_name.is_empty() or not _switch_action_list(next_name):
				active_action_list_name = ""
				break
			chained += 1
			continue
		if active_action_index < 0 or active_action_index >= actions.size():
			if not _advance_action():
				break
			chained += 1
			continue
		var action_dict: Dictionary = actions[active_action_index] as Dictionary
		var finished: bool = _execute_action(action_dict, current_tick, grid, bombers, bomb_cells, passable_tiles)
		if not finished:
			break
		if not _advance_action():
			break
		chained += 1


static func _attr_ci(attrs: Dictionary, key_lower: String, default_val: String = "") -> String:
	for k: Variant in attrs.keys():
		if str(k).to_lower() == key_lower:
			return str(attrs[k])
	return default_val


static func _has_attr_ci(attrs: Dictionary, key_lower: String) -> bool:
	for k: Variant in attrs.keys():
		if str(k).to_lower() == key_lower:
			return true
	return false


func _parse_duration_range_ms(raw: String) -> int:
	var s: String = raw.strip_edges()
	if s.is_empty():
		return 0
	var tilde: int = s.find("~")
	if tilde >= 0:
		var min_ms: int = int(s.substr(0, tilde).strip_edges())
		var max_ms: int = int(s.substr(tilde + 1).strip_edges())
		if max_ms > min_ms:
			return min_ms + (_rng.randi() % (max_ms - min_ms))
		return maxi(min_ms, 0)
	return maxi(int(s), 0)


static func _parse_direction(raw: String) -> int:
	var low: String = raw.strip_edges().to_lower()
	match low:
		"left", "0":
			return 0
		"up", "1":
			return 1
		"right", "2":
			return 2
		"down", "3":
			return 3
		_:
			return -1


static func _parse_vec2i(s: String) -> Vector2i:
	var parts: PackedStringArray = s.replace(";", ",").split(",", false)
	if parts.size() < 2:
		return Vector2i.ZERO
	return Vector2i(int(parts[0].strip_edges()), int(parts[1].strip_edges()))


func _execute_action(
	action_dict: Dictionary,
	current_tick: int,
	grid: TileGrid,
	bombers: Array[GOBomber],
	bomb_cells: Dictionary,
	passable_tiles: Dictionary
) -> bool:
	var action_name: String = str(action_dict.get("name", "")).strip_edges().to_lower()
	var attrs: Dictionary = action_dict.get("attrs", {}) as Dictionary
	match action_name:
		"setstate":
			return _exec_set_state(attrs)
		"pattern":
			return _exec_pattern(attrs, current_tick, grid, bombers, bomb_cells, passable_tiles)
		"wait":
			return _exec_wait(attrs, current_tick)
		"turn":
			return _exec_turn(attrs)
		"move":
			return _exec_move(attrs, current_tick, grid, bomb_cells, passable_tiles)
		"playanim":
			return _exec_play_anim(attrs, current_tick)
		"teleport":
			return _exec_teleport(attrs)
		"orderscript":
			return _exec_order_script(attrs)
		_:
			# Unimplemented visual/network actions (say, showEffect, changeBGM, etc.) advance immediately.
			return true


# @orig_class: CMapActionObjState
# @c_ref: ca_part1.c:sub_773AA7 (L721384 parse) & L721030-721281 (execute)
func _exec_set_state(attrs: Dictionary) -> bool:
	if not (owner is GONpcObject):
		return true
	var npc: GONpcObject = owner as GONpcObject
	if _has_attr_ci(attrs, "speed"):
		var sp: int = int(_attr_ci(attrs, "speed", "-1"))
		if sp >= 0:
			npc.move_speed = float(sp)
	if _has_attr_ci(attrs, "selfdamage"):
		var sd: int = int(_attr_ci(attrs, "selfdamage", "1"))
		npc.take_damage(maxi(sd, 1))
	if _has_attr_ci(attrs, "collisionsize"):
		npc.collision_size = _parse_vec2i(_attr_ci(attrs, "collisionsize", "0,0"))
	if _has_attr_ci(attrs, "collisionbase"):
		npc.collision_base = _parse_vec2i(_attr_ci(attrs, "collisionbase", "0,0"))
	if _has_attr_ci(attrs, "centerbase"):
		npc.center_base = _parse_vec2i(_attr_ci(attrs, "centerbase", "0,0"))
	if _has_attr_ci(attrs, "collisionuser"):
		npc.collision_user = int(_attr_ci(attrs, "collisionuser", "0"))
	if _has_attr_ci(attrs, "collisionbomb"):
		npc.collision_bomb = int(_attr_ci(attrs, "collisionbomb", "0"))
	if _has_attr_ci(attrs, "collisionflame"):
		npc.collision_flames = int(_attr_ci(attrs, "collisionflame", "0"))
	if _has_attr_ci(attrs, "collisionnpc"):
		npc.collision_solid = int(_attr_ci(attrs, "collisionnpc", "0"))
	if _has_attr_ci(attrs, "valid"):
		var v: int = int(_attr_ci(attrs, "valid", "1"))
		npc.set_valid(v != 0)
		if v == 0:
			npc.collision_user = 0
			npc.collision_bomb = 0
			npc.collision_flames = 0
			npc.collision_solid = 0
	if _has_attr_ci(attrs, "vanish") and StageClearScriptParser._parse_bool(_attr_ci(attrs, "vanish", "0")):
		npc.set_valid(false)
	if _has_attr_ci(attrs, "disappear") and StageClearScriptParser._parse_bool(_attr_ci(attrs, "disappear", "0")):
		npc.set_valid(false)
	return true


# @orig_class: CMapActionWait
# @c_ref: ca_part1.c:sub_777C29 (L724786), sub_777C88 (L724810), sub_777CD3 (L724845)
func _exec_wait(attrs: Dictionary, current_tick: int) -> bool:
	if not _action_initialized:
		_action_initialized = true
		_action_start_tick = current_tick
		_action_duration_ms = _parse_duration_range_ms(_attr_ci(attrs, "duration", "0"))
		if owner is GONpcObject:
			var npc: GONpcObject = owner as GONpcObject
			var stop_st: int = 6 + clampi(npc.move_dir, 0, 3)
			if npc.state >= 2 and npc.state <= 5:
				npc.set_state_and_reset(stop_st)
	var elapsed_ms: int = 30 * (current_tick - _action_start_tick)
	return elapsed_ms >= _action_duration_ms


# @orig_class: CMapActionTurn
# @c_ref: ca_part1.c:sub_777AE5 (L724721), sub_777B39 (L724737), sub_777B8F (L724757)
func _exec_turn(attrs: Dictionary) -> bool:
	if owner is GONpcObject:
		var npc: GONpcObject = owner as GONpcObject
		var dir: int = _parse_direction(_attr_ci(attrs, "direction", ""))
		if dir >= 0 and dir <= 3:
			npc.move_dir = dir
			npc.set_state_and_reset(6 + dir)
	return true


# @orig_class: CMapActionObjAnim
# @c_ref: ca_part1.c:sub_772B03 (L720624)
func _exec_play_anim(attrs: Dictionary, current_tick: int) -> bool:
	if not _action_initialized:
		_action_initialized = true
		_action_start_tick = current_tick
		_action_duration_ms = _parse_duration_range_ms(_attr_ci(attrs, "duration", "0"))
		if owner is GONpcObject:
			var npc: GONpcObject = owner as GONpcObject
			var st_raw: String = _attr_ci(attrs, "state", _attr_ci(attrs, "anim", ""))
			if not st_raw.is_empty() and st_raw.is_valid_int():
				npc.set_state_and_reset(int(st_raw))
	if _action_duration_ms <= 0:
		return true
	return 30 * (current_tick - _action_start_tick) >= _action_duration_ms


# @orig_class: CMapActionMove
# @c_ref: ca_part1.c:sub_77234D (L720331)
func _exec_move(attrs: Dictionary, current_tick: int, grid: TileGrid, bomb_cells: Dictionary, passable_tiles: Dictionary) -> bool:
	if not (owner is GONpcObject):
		return true
	var npc: GONpcObject = owner as GONpcObject
	if not _action_initialized:
		_action_initialized = true
		_action_start_tick = current_tick
		_action_duration_ms = _parse_duration_range_ms(_attr_ci(attrs, "duration", "0"))
		var dir: int = _parse_direction(_attr_ci(attrs, "direction", ""))
		if dir < 0:
			dir = clampi(npc.move_dir, 0, 3)
		_move_target_dir = dir
		var dist_tiles: int = int(_attr_ci(attrs, "distance", "0"))
		_move_remaining_px = float(dist_tiles * 40) if dist_tiles > 0 else 0.0
		npc.set_walk_direction(dir)
	if _action_duration_ms > 0:
		if 30 * (current_tick - _action_start_tick) >= _action_duration_ms:
			return true
		return false
	if _move_remaining_px > 0.0:
		_move_remaining_px -= maxf(npc.move_speed, 1.0)
		return _move_remaining_px <= 0.0
	# If neither duration nor distance given, advance until blocked
	if grid != null and _move_target_dir >= 0:
		var cell: Vector2i = npc.get_grid_cell()
		var d: Vector2i = GOBomb.BOMB_DIR_DELTAS[_move_target_dir]
		if not NpcCollideStrategy.can_npc_move_between_cells(
			npc, grid, cell.x, cell.y, cell.x + d.x, cell.y + d.y, _move_target_dir,
			bomb_cells.has(Vector2i(cell.x + d.x, cell.y + d.y)), passable_tiles
		):
			return true
	return true


func _exec_teleport(attrs: Dictionary) -> bool:
	if owner is GONpcObject:
		var npc: GONpcObject = owner as GONpcObject
		var pos_str: String = _attr_ci(attrs, "pos", "")
		if not pos_str.is_empty():
			var cell: Vector2i = _parse_vec2i(pos_str)
			npc.set_pos(40 * cell.x, 40 * cell.y + 39)
			npc.sync_last_update_pos()
	return true


func _exec_order_script(attrs: Dictionary) -> bool:
	var target_cls: int = int(_attr_ci(attrs, "class", "-1"))
	var trig_name: String = _attr_ci(attrs, "trigger", "")
	if target_cls >= 0 and not trig_name.is_empty() and game_context is MapScriptStageClear:
		var ms: MapScriptStageClear = game_context as MapScriptStageClear
		var trig_id: int = StageClearScriptParser.resolve_trigger_type_id(trig_name)
		if trig_id >= 0:
			for other: GONpcObject in ms.script_objects:
				if other != null and other.is_valid and other.object_class == target_cls and other.script_obj != null:
					other.script_obj.dispatch_trigger(trig_id)
	return true


# @orig_class: CMapActionPattern
# @c_ref: ca_part1.c:sub_7748EF (L722044 parse), sub_774302 (L721745 init), sub_77436A (L721798 tick), sub_7743B4 (L721822 step)
func _exec_pattern(
	attrs: Dictionary,
	current_tick: int,
	grid: TileGrid,
	bombers: Array[GOBomber],
	bomb_cells: Dictionary,
	passable_tiles: Dictionary
) -> bool:
	if not (owner is GONpcObject):
		return true
	var npc: GONpcObject = owner as GONpcObject
	if not _action_initialized:
		_action_initialized = true
		_action_start_tick = current_tick
		_action_duration_ms = _parse_duration_range_ms(_attr_ci(attrs, "duration", "0"))
		var func_low: String = _attr_ci(attrs, "func", "free").strip_edges().to_lower()
		if func_low == "line":
			_pattern_func_id = PATTERN_LINE
		elif func_low == "free":
			_pattern_func_id = PATTERN_FREE
		else:
			_pattern_func_id = PATTERN_FREE
		var event_low: String = _attr_ci(attrs, "event", "none").strip_edges().to_lower()
		match event_low:
			"chase":
				_pattern_event_id = PATTERN_CHASE
			"avoid":
				_pattern_event_id = PATTERN_AVOID
			"defense":
				_pattern_event_id = PATTERN_DEFENSE
			"monchase":
				_pattern_event_id = PATTERN_MON_CHASE
			_:
				_pattern_event_id = PATTERN_NONE
		_pattern_user_dist = maxi(int(_attr_ci(attrs, "userdist", "5")), 1)
		_pattern_wait_flag = StageClearScriptParser._parse_bool(_attr_ci(attrs, "wait", "0"))
		_pattern_think_flag = StageClearScriptParser._parse_bool(_attr_ci(attrs, "think", "1"))
		_pattern_first_tick = true
		_pattern_prev_open_neighbors = -1
		_pattern_prev_cell = npc.get_grid_cell()

	# L721839: if 30 * (cur_tick - start_tick) > duration_ms -> finished
	var elapsed_ms: int = 30 * (current_tick - _action_start_tick)
	if _action_duration_ms > 0 and elapsed_ms > _action_duration_ms:
		return true

	# L721798: try event handler first (Chase/Avoid/Defense/MonChase); if returns false, run base func (Line/Free)
	if grid != null:
		var handled: bool = false
		if _pattern_event_id != PATTERN_NONE:
			handled = _step_pattern_handler(_pattern_event_id, npc, grid, bombers, bomb_cells, passable_tiles)
		if not handled and _pattern_func_id != PATTERN_NONE:
			_step_pattern_handler(_pattern_func_id, npc, grid, bombers, bomb_cells, passable_tiles)
	return false


func _step_pattern_handler(
	handler_id: int,
	npc: GONpcObject,
	grid: TileGrid,
	bombers: Array[GOBomber],
	bomb_cells: Dictionary,
	passable_tiles: Dictionary
) -> bool:
	match handler_id:
		PATTERN_LINE:
			return _step_pattern_line(npc, grid, bomb_cells, passable_tiles)
		PATTERN_FREE:
			return _step_pattern_free(npc, grid, bomb_cells, passable_tiles)
		PATTERN_CHASE, PATTERN_MON_CHASE:
			return _step_pattern_chase(npc, grid, bombers, bomb_cells, passable_tiles)
		PATTERN_AVOID:
			return _step_pattern_avoid(npc, grid, bombers, bomb_cells, passable_tiles)
		_:
			return false


# @c_ref: ca_part1.c:sub_778043 (L725081) — returns true if target cell is BLOCKED for NPC entering along dir
func _is_cell_blocked_for_npc(
	npc: GONpcObject,
	grid: TileGrid,
	from_cell: Vector2i,
	to_cell: Vector2i,
	dir: int,
	bomb_cells: Dictionary,
	passable_tiles: Dictionary
) -> bool:
	if not _is_within_movable_area(npc, to_cell):
		return true
	return not NpcCollideStrategy.can_npc_move_between_cells(
		npc, grid, from_cell.x, from_cell.y, to_cell.x, to_cell.y, dir,
		bomb_cells.has(to_cell), passable_tiles
	)


func _is_within_movable_area(npc: GONpcObject, cell: Vector2i) -> bool:
	if not (npc is GONpcBasicMon):
		return true
	var bm: GONpcBasicMon = npc as GONpcBasicMon
	if not bm.movable_force:
		return true
	var area: Vector4i = bm.movable_area
	if area == Vector4i.ZERO:
		return true
	if bm.movable_absolute_pos:
		return cell.x >= area.x and cell.y >= area.y and cell.x <= area.z and cell.y <= area.w
	var origin: Vector2i = TileGrid.pixel_to_grid(bm.spawn_origin_px.x, bm.spawn_origin_px.y)
	return (
		cell.x >= origin.x + area.x
		and cell.y >= origin.y + area.y
		and cell.x <= origin.x + area.z
		and cell.y <= origin.y + area.w
	)


# @orig_method: 0x0077818C CPatternHandler::ChooseRandomDirection
# @c_ref: ca_part1.c:sub_77818C (L725149-725222):
# Evaluates all 4 dirs (0=L, 1=U, 2=R, 3=D); avoids immediate reverse back to _pattern_prev_cell unless it is the only open option.
func _choose_random_valid_dir(
	npc: GONpcObject,
	grid: TileGrid,
	bomb_cells: Dictionary,
	passable_tiles: Dictionary
) -> bool:
	var cur: Vector2i = npc.get_grid_cell()
	var back_dir: int = -1
	if _pattern_prev_cell.x >= 0:
		if _pattern_prev_cell.x < cur.x:
			back_dir = 0
		elif _pattern_prev_cell.x > cur.x:
			back_dir = 2
		elif _pattern_prev_cell.y < cur.y:
			back_dir = 1
		elif _pattern_prev_cell.y > cur.y:
			back_dir = 3
	var candidates: Array[int] = []
	var fallback_back: int = -1
	for d: int in range(4):
		var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[d]
		var nxt := Vector2i(cur.x + delta.x, cur.y + delta.y)
		if not _is_cell_blocked_for_npc(npc, grid, cur, nxt, d, bomb_cells, passable_tiles):
			if d == back_dir:
				fallback_back = d
			else:
				candidates.append(d)
	if not candidates.is_empty():
		var chosen: int = candidates[_rng.randi() % candidates.size()]
		npc.set_walk_direction(chosen)
		return true
	if fallback_back != -1:
		npc.set_walk_direction(fallback_back)
		return true
	return false


# @orig_class: CPatternHandlerLine
# @c_ref: ca_part1.c:sub_778FB9 (L726066-726104):
# Walks straight until blocked, then chooses a new valid direction via sub_77818C.
func _step_pattern_line(
	npc: GONpcObject,
	grid: TileGrid,
	bomb_cells: Dictionary,
	passable_tiles: Dictionary
) -> bool:
	var cur: Vector2i = npc.get_grid_cell()
	if cur != _pattern_prev_cell and _pattern_prev_cell.x >= 0:
		_pattern_prev_cell = cur
	if _pattern_first_tick:
		_pattern_first_tick = false
		if _pattern_think_flag:
			return _choose_random_valid_dir(npc, grid, bomb_cells, passable_tiles)
		npc.set_walk_direction(clampi(npc.move_dir, 0, 3))
		return true
	var dir: int = npc.get_walk_direction()
	if dir < 0:
		return _choose_random_valid_dir(npc, grid, bomb_cells, passable_tiles)
	var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[dir]
	var nxt := Vector2i(cur.x + delta.x, cur.y + delta.y)
	if _is_cell_blocked_for_npc(npc, grid, cur, nxt, dir, bomb_cells, passable_tiles):
		return _choose_random_valid_dir(npc, grid, bomb_cells, passable_tiles)
	return false


# @orig_class: CPatternHandlerFree
# @c_ref: ca_part1.c:sub_778D84 (L725913-725995):
# Picks random direction on first tick, when blocked ahead, OR when open-neighbor count changes at a junction.
func _step_pattern_free(
	npc: GONpcObject,
	grid: TileGrid,
	bomb_cells: Dictionary,
	passable_tiles: Dictionary
) -> bool:
	var cur: Vector2i = npc.get_grid_cell()
	if _pattern_first_tick:
		_pattern_first_tick = false
		_pattern_prev_cell = cur
		return _choose_random_valid_dir(npc, grid, bomb_cells, passable_tiles)
	var dir: int = npc.get_walk_direction()
	if dir < 0:
		return _choose_random_valid_dir(npc, grid, bomb_cells, passable_tiles)
	var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[dir]
	var nxt := Vector2i(cur.x + delta.x, cur.y + delta.y)
	if _is_cell_blocked_for_npc(npc, grid, cur, nxt, dir, bomb_cells, passable_tiles):
		return _choose_random_valid_dir(npc, grid, bomb_cells, passable_tiles)
	# L725980-725991: count open neighbors in all 4 directions; if count >= 1 && changed, re-roll at tile center
	var open_count: int = 0
	for d: int in range(4):
		var dd: Vector2i = GOBomb.BOMB_DIR_DELTAS[d]
		var nb := Vector2i(cur.x + dd.x, cur.y + dd.y)
		if not _is_cell_blocked_for_npc(npc, grid, cur, nb, d, bomb_cells, passable_tiles):
			open_count += 1
	if cur != _pattern_prev_cell and open_count >= 1 and open_count != _pattern_prev_open_neighbors:
		# Only turn near tile center so monster doesn't oscillate mid-tile
		var tile_anchor: Vector2i = TileGrid.grid_to_pixel_anchor(cur.x, cur.y)
		if absi(npc.pos_x - tile_anchor.x) <= 6 and absi(npc.pos_y - tile_anchor.y) <= 6:
			_pattern_prev_open_neighbors = open_count
			var res: bool = _choose_random_valid_dir(npc, grid, bomb_cells, passable_tiles)
			_pattern_prev_cell = cur
			return res
	if cur != _pattern_prev_cell:
		_pattern_prev_cell = cur
	return false


# @orig_class: CPatternHandlerChase
# @c_ref: ca_part1.c:sub_778849 (L725613-725692) & sub_77872C (L725534-725601):
# Same cell: moves toward bomber if |dx| > 10 or |dy| > 10.
# Same row/col within userDist tiles with clear line of sight (sub_77872C): chases straight along that axis.
func _step_pattern_chase(
	npc: GONpcObject,
	grid: TileGrid,
	bombers: Array[GOBomber],
	bomb_cells: Dictionary,
	passable_tiles: Dictionary
) -> bool:
	var mcell: Vector2i = npc.get_grid_cell()
	for b: GOBomber in bombers:
		if b == null or not b.is_valid or b.is_dead:
			continue
		var bcell: Vector2i = b.get_grid_cell()
		# L725662-725692: same cell pixel-threshold chase (> 10px)
		if bcell == mcell:
			var dx: int = npc.pos_x - b.pos_x
			if absi(dx) > 10:
				npc.set_walk_direction(0 if dx >= 0 else 2)
				return true
			var dy: int = npc.pos_y - b.pos_y
			if absi(dy) > 10:
				npc.set_walk_direction(1 if dy >= 0 else 3)
				return true
		# L725534: sub_77872C straight-line LOS within _pattern_user_dist
		var los_dir: int = _line_of_sight_dir(npc, mcell, bcell, grid, bomb_cells, passable_tiles)
		if los_dir >= 0:
			npc.set_walk_direction(los_dir)
			return true
	return false


# @orig_class: CPatternHandlerAvoid
# @c_ref: ca_part1.c:sub_7782A8 (moves opposite LOS direction when bomber within userDist)
func _step_pattern_avoid(
	npc: GONpcObject,
	grid: TileGrid,
	bombers: Array[GOBomber],
	bomb_cells: Dictionary,
	passable_tiles: Dictionary
) -> bool:
	var mcell: Vector2i = npc.get_grid_cell()
	for b: GOBomber in bombers:
		if b == null or not b.is_valid or b.is_dead:
			continue
		var bcell: Vector2i = b.get_grid_cell()
		var los_dir: int = _line_of_sight_dir(npc, mcell, bcell, grid, bomb_cells, passable_tiles)
		if los_dir >= 0:
			var opp: int = (los_dir + 2) % 4
			var dd: Vector2i = GOBomb.BOMB_DIR_DELTAS[opp]
			var nxt := Vector2i(mcell.x + dd.x, mcell.y + dd.y)
			if not _is_cell_blocked_for_npc(npc, grid, mcell, nxt, opp, bomb_cells, passable_tiles):
				npc.set_walk_direction(opp)
				return true
	return false


# @orig_method: 0x0077872C CPatternHandlerChase::CheckLineOfSight
func _line_of_sight_dir(
	npc: GONpcObject,
	from_cell: Vector2i,
	to_cell: Vector2i,
	grid: TileGrid,
	bomb_cells: Dictionary,
	passable_tiles: Dictionary
) -> int:
	if from_cell.x == to_cell.x:
		var dist: int = absi(from_cell.y - to_cell.y)
		if dist == 0 or dist > _pattern_user_dist:
			return -1
		var dir: int = 1 if from_cell.y > to_cell.y else 3
		var step: int = -1 if dir == 1 else 1
		var y: int = from_cell.y
		while y != to_cell.y:
			var ny: int = y + step
			if _is_cell_blocked_for_npc(npc, grid, Vector2i(from_cell.x, y), Vector2i(from_cell.x, ny), dir, bomb_cells, passable_tiles):
				return -1
			y = ny
		return dir
	if from_cell.y == to_cell.y:
		var dist: int = absi(from_cell.x - to_cell.x)
		if dist == 0 or dist > _pattern_user_dist:
			return -1
		var dir: int = 0 if from_cell.x > to_cell.x else 2
		var step: int = -1 if dir == 0 else 1
		var x: int = from_cell.x
		while x != to_cell.x:
			var nx: int = x + step
			if _is_cell_blocked_for_npc(npc, grid, Vector2i(x, from_cell.y), Vector2i(nx, from_cell.y), dir, bomb_cells, passable_tiles):
				return -1
			x = nx
		return dir
	return -1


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
	_reset_action_runtime()
