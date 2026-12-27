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

# Max call-stack depth for ActionList next="-1"/"back" (guard against malformed cyclic scripts)
const MAX_CALL_STACK_DEPTH: int = 32

# Runtime trigger/action tables populated by sub_7E098E & sub_7E09E4
var action_lists: Dictionary = {}
var _action_lists_lower: Dictionary = {}
var trigger_time_blocks: Array[Dictionary] = []
var time_relative_base_ms: int = 0
var current_time_block_index: int = 0
var active_action_list_name: String = ""
var active_action_index: int = 0
var last_triggered_event_id: int = -1
# Call stack for ActionList next="-1" / next="back" (ca_part1.c:sub_7E12C1, sub_7E13B5, sub_7E14AC L821824)
var _call_stack: Array[Dictionary] = []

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
var _pattern_prev_open_neighbors: int = 0
var _pattern_defense_rect: Rect2i = Rect2i()
var _pattern_defense_active: bool = false
var _move_func_mode: int = 0 # 1=absolute, 2=relative, 3=absolute2, 4=absolutex, 5=absolutey, 0=legacy
var _move_target_dir: int = -1
var _move_target_cell: Vector2i = Vector2i(-1, -1)
var _move_start_cell: Vector2i = Vector2i(-1, -1)
var _move_timeout_ticks: int = 0
var _move_last_progress_tick: int = 0
var _move_visited_cells: Dictionary = {}
var _move_remaining_px: float = 0.0
var _anim_wait_ticks: int = 0
var pending_attacks: Array[Dictionary] = []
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
	_call_stack = []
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
	_pattern_prev_open_neighbors = 0
	_pattern_defense_rect = Rect2i()
	_pattern_defense_active = false
	_move_func_mode = 0
	_move_target_dir = -1
	_move_target_cell = Vector2i(-1, -1)
	_move_start_cell = Vector2i(-1, -1)
	_move_timeout_ticks = 0
	_move_last_progress_tick = 0
	_move_visited_cells = {}
	_move_remaining_px = 0.0
	_anim_wait_ticks = 0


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
	_call_stack.clear()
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


# @orig_method: 0x007E12C1 CActionRunner::IsBackName
# @c_ref: ca_part1.c:sub_7E12C1 (L821667-821682): returns true for "-1" or "back"
static func _is_back_name(name: String) -> bool:
	var low: String = name.strip_edges().to_lower()
	return low == "-1" or low == "back"


# @orig_method: 0x007E0A7B CScriptObject::DispatchTrigger -> sub_7E0A4D -> sub_7E15CC(v5, 0, a2)
func dispatch_trigger(trigger_id: int, force_restart: bool = false) -> bool:
	last_triggered_event_id = trigger_id
	var raw_name: String = resolve_action_list_for_trigger(trigger_id)
	if raw_name.is_empty():
		return false
	if not _is_back_name(raw_name) and _resolve_action_list_key(raw_name).is_empty():
		return false
	return _switch_action_list(raw_name, false, force_restart)


# @orig_method: 0x007E15CC CActionRunner::SwitchActionList -> sub_7E13B5 (pop) / sub_7E14AC (push & enter)
# @c_ref: ca_part1.c:sub_7E13B5 (L821711), sub_7E14AC (L821774), sub_7E15CC (L821851)
func _switch_action_list(next_name: String, allow_restart_same: bool = true, force_restart: bool = false, depth: int = 0) -> bool:
	if depth > MAX_CALL_STACK_DEPTH:
		active_action_list_name = ""
		active_action_index = 0
		_reset_action_runtime()
		return false
	# sub_7E15CC L821853 -> sub_7E13B5 L821711: pop saved (list, index) when next is "-1" or "back"
	if _is_back_name(next_name):
		if _call_stack.is_empty():
			active_action_list_name = ""
			active_action_index = 0
			_reset_action_runtime()
			return false
		var saved: Dictionary = _call_stack.pop_back() as Dictionary
		var prev_list: String = str(saved.get("list", ""))
		var prev_idx: int = int(saved.get("index", 0))
		if prev_list.is_empty() or _resolve_action_list_key(prev_list).is_empty():
			active_action_list_name = ""
			active_action_index = 0
			_reset_action_runtime()
			return false
		active_action_list_name = _resolve_action_list_key(prev_list)
		active_action_index = prev_idx
		_reset_action_runtime()
		return true
	var resolved: String = _resolve_action_list_key(next_name)
	if resolved.is_empty():
		active_action_list_name = ""
		active_action_index = 0
		_reset_action_runtime()
		return false
	# sub_7E14AC L821817-821820: if already in same list and (!a3 && !a4), do not restart
	var is_same_list: bool = (active_action_list_name == resolved)
	if is_same_list and not allow_restart_same and not force_restart:
		return true
	var list_def: Dictionary = action_lists[resolved] as Dictionary
	var target_next: String = str(list_def.get("next", ""))
	# sub_7E14AC L821824-821828: push return frame when switching to a different list whose next is "-1"/"back"
	if not is_same_list and _is_back_name(target_next) and not active_action_list_name.is_empty():
		if _call_stack.size() < MAX_CALL_STACK_DEPTH:
			_call_stack.append({
				"list": active_action_list_name,
				"index": active_action_index,
			})
	var actions: Array = list_def.get("actions", [])
	# sub_7E14AC L821830-821840: EmptyActionList immediately follows its next(target_next, 0, 0)
	if actions.is_empty():
		if target_next.is_empty():
			active_action_list_name = ""
			active_action_index = 0
			_reset_action_runtime()
			return false
		return _switch_action_list(target_next, false, false, depth + 1)
	active_action_list_name = resolved
	active_action_index = 0
	_reset_action_runtime()
	return true


# @orig_method: 0x007E15FA CActionRunner::AdvanceAction
# @c_ref: ca_part1.c:sub_7E15FA (L821860-821875): calls sub_7E15CC(next, 1, 0) at end of list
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
		return _switch_action_list(next_name, true, false)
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
		var pre_list: String = active_action_list_name
		var pre_idx: int = active_action_index
		var action_dict: Dictionary = actions[active_action_index] as Dictionary
		var finished: bool = _execute_action(action_dict, current_tick, grid, bombers, bomb_cells, passable_tiles)
		if not finished:
			break
		# sub_7E16AE L821912: only advance if action execution did not switch lists (e.g. failAction / selfDamage trigger)
		if active_action_list_name == pre_list and active_action_index == pre_idx:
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
	var normalized: String = s.replace(";", ",").replace("x", ",").replace("X", ",")
	var parts: PackedStringArray = normalized.split(",", false)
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
		"attack":
			return _exec_attack(attrs)
		"say":
			return _exec_say(attrs)
		"teleport":
			return _exec_teleport(attrs)
		"orderscript":
			return _exec_order_script(attrs)
		_:
			# Unimplemented visual/network actions (say, showEffect, changeBGM, etc.) advance immediately.
			return true


static var _client_strings: Dictionary = {}
static var _client_strings_loaded: bool = false

static func _get_client_string(key: String) -> String:
	if not _client_strings_loaded:
		_client_strings_loaded = true
		var path: String = "res://Assets/fx/ClientData/ClientString/data.xml"
		if FileAccess.file_exists(path):
			var raw: String = FileAccess.get_file_as_string(path)
			var re := RegEx.new()
			re.compile("<key>([^<]+)</key>\\s*<string>([^<]*)</string>")
			for m: RegExMatch in re.search_all(raw):
				var k: String = m.get_string(1).strip_edges()
				if not _client_strings.has(k):
					_client_strings[k] = m.get_string(2).strip_edges()
	return str(_client_strings.get(key, key))


func _exec_say(attrs: Dictionary) -> bool:
	if not (owner is GONpcBasicMon):
		return true
	var cands: Array[String] = []
	for i: int in range(9):
		var v: String = _attr_ci(attrs, "say%02d" % i, "").strip_edges()
		if not v.is_empty():
			cands.append(v)
	if cands.is_empty():
		var direct: String = _attr_ci(attrs, "text", "").strip_edges()
		if not direct.is_empty():
			cands.append(direct)
	if not cands.is_empty():
		var chosen: String = cands[_rng.randi() % cands.size()]
		(owner as GONpcBasicMon).set_chat(_get_client_string(chosen), 90)
	return true


func _exec_attack(attrs: Dictionary) -> bool:
	if not (owner is GONpcObject):
		return true
	var npc: GONpcObject = owner as GONpcObject
	var atk_func: String = _attr_ci(attrs, "func", "rectangle").strip_edges().to_lower()
	var dir_raw: String = _attr_ci(attrs, "direction", "")
	var atk_dir: int = _parse_direction(dir_raw) if not dir_raw.is_empty() else npc.get_facing_dir()
	var pos_raw: String = _attr_ci(attrs, "pos", "")
	var atk_pos: Vector2i = _parse_vec2i(pos_raw) if not pos_raw.is_empty() else npc.get_grid_cell()
	pending_attacks.append({
		"cell": npc.get_grid_cell(),
		"pos": atk_pos,
		"dist": maxi(int(_attr_ci(attrs, "dist", "3")), 1),
		"power": maxi(int(_attr_ci(attrs, "power", "1")), 0 if atk_func == "directiondest" else 1),
		"func": atk_func,
		"dir": clampi(atk_dir, 0, 3),
	})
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
	if _has_attr_ci(attrs, "collisionflames"):
		npc.collision_flames = int(_attr_ci(attrs, "collisionflames", "0"))
	elif _has_attr_ci(attrs, "collisionflame"):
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
# @c_ref: ca_part1.c:sub_777C29 (L724786), sub_777C88 (L724810), sub_777CD3 (L724845), sub_777D54 (L724901 aTime)
func _exec_wait(attrs: Dictionary, current_tick: int) -> bool:
	if not _action_initialized:
		_action_initialized = true
		_action_start_tick = current_tick
		# L724901: CMapActionWait parses attribute "time" ("%u~%u"); fallback to "duration" if present
		var time_raw: String = _attr_ci(attrs, "time", _attr_ci(attrs, "duration", "0"))
		_action_duration_ms = _parse_duration_range_ms(time_raw)
		if owner is GONpcObject:
			var npc: GONpcObject = owner as GONpcObject
			var stop_st: int = 6 + clampi(npc.move_dir, 0, 3)
			if npc.state >= 2 and npc.state <= 5:
				npc.set_state_and_reset(stop_st)
	var elapsed_ms: int = 30 * (current_tick - _action_start_tick)
	if _action_duration_ms <= 0:
		return true
	return elapsed_ms > _action_duration_ms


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
# @c_ref: ca_part1.c:sub_772D7B (L720824), sub_772CAA (L720764), sub_772CF5 (L720786), sub_772D0D (L720793), sub_772B67 (L720649)
const ANI_TYPE_TO_NPC_EVENT: Dictionary = {
	"beforeattack": 15,
	"attack": 16,
	"beforeattack2": 17,
	"attack2": 19,
	"angry": 20,
	"damaged": 18,
	"beforeattack3": 25,
	"attack3": 26,
	"afterattack": 27,
	"bossappear": 37,
	"bossdisappear": 38,
}


func _estimate_anim_total_ticks(count: int) -> int:
	# Headless fallback when sprite frame metadata is not bound so PlayAndWait/WaitOnly never hang.
	return maxi(count, 1) * 10


func _exec_play_anim(attrs: Dictionary, current_tick: int) -> bool:
	var func_low: String = _attr_ci(attrs, "func", "playandwait").strip_edges().to_lower()
	var count: int = int(_attr_ci(attrs, "count", "1"))
	if func_low == "playandwait" and count == -1:
		return true
	var ani_type_low: String = _attr_ci(attrs, "anitype", "").strip_edges().to_lower()
	var duration_raw: String = _attr_ci(attrs, "duration", "0")
	if not _action_initialized:
		_action_initialized = true
		_action_start_tick = current_tick
		_action_duration_ms = _parse_duration_range_ms(duration_raw)
		_anim_wait_ticks = 0
		if owner is GONpcObject:
			var npc: GONpcObject = owner as GONpcObject
			var st_raw: String = _attr_ci(attrs, "state", _attr_ci(attrs, "anim", ""))
			if func_low != "waitonly":
				if not st_raw.is_empty() and st_raw.is_valid_int():
					npc.set_state_and_reset(int(st_raw))
				elif ANI_TYPE_TO_NPC_EVENT.has(ani_type_low) and npc.has_method("on_script_anim_event"):
					npc.call("on_script_anim_event", int(ANI_TYPE_TO_NPC_EVENT[ani_type_low]), count)
		if func_low == "playonly":
			return true
		if _action_duration_ms <= 0 and not ani_type_low.is_empty():
			_anim_wait_ticks = _estimate_anim_total_ticks(count)
	if func_low == "playonly":
		return true
	if _action_duration_ms > 0:
		return 30 * (current_tick - _action_start_tick) > _action_duration_ms
	if _anim_wait_ticks > 0:
		return (current_tick - _action_start_tick) >= _anim_wait_ticks
	return true


# @orig_class: CMapActionMove
# @c_ref: ca_part1.c:sub_77234D (L720331), sub_771F6A (L720104), sub_772026 (L720161), sub_7720B5 (L720192), sub_771D71 (L719976), sub_771DD8 (L720003)
func _exec_move(attrs: Dictionary, current_tick: int, grid: TileGrid, bomb_cells: Dictionary, passable_tiles: Dictionary) -> bool:
	if not (owner is GONpcObject):
		return true
	var npc: GONpcObject = owner as GONpcObject
	# L720216: CMapActionMove waits while NPC is not controllable (state < 2, e.g. Appear/Die)
	if not npc.is_script_controllable():
		return false
	var cur_cell: Vector2i = npc.get_grid_cell()
	var max_cols: int = grid.cols if grid != null else 15
	var max_rows: int = grid.rows if grid != null else 13
	if not _action_initialized:
		_action_initialized = true
		_action_start_tick = current_tick
		_move_start_cell = cur_cell
		_move_last_progress_tick = current_tick
		_move_visited_cells = {cur_cell: true}
		_action_duration_ms = _parse_duration_range_ms(_attr_ci(attrs, "duration", "0"))
		var timeout_ms: int = int(_attr_ci(attrs, "timeout", "0"))
		_move_timeout_ticks = timeout_ms / 30 if timeout_ms > 0 else 0
		var func_low: String = _attr_ci(attrs, "func", "").strip_edges().to_lower()
		match func_low:
			"absolute":
				_move_func_mode = 1
				_move_target_cell = _parse_vec2i(_attr_ci(attrs, "pos", "-1,-1"))
			"relative":
				_move_func_mode = 2
				var rdir: int = _parse_direction(_attr_ci(attrs, "direction", ""))
				var rlen: int = int(_attr_ci(attrs, "len", _attr_ci(attrs, "distance", "0")))
				_move_target_dir = rdir
				if rdir >= 0 and rdir < 4:
					var dd: Vector2i = GOBomb.BOMB_DIR_DELTAS[rdir]
					_move_target_cell = Vector2i(
						clampi(cur_cell.x + dd.x * rlen, 0, max_cols - 1),
						clampi(cur_cell.y + dd.y * rlen, 0, max_rows - 1)
					)
				else:
					_move_target_cell = Vector2i(-1, -1)
			"absolute2":
				_move_func_mode = 3
				_move_target_cell = _parse_vec2i(_attr_ci(attrs, "pos", "-1,-1"))
			"absolutex":
				_move_func_mode = 4
				var tx: int = int(_attr_ci(attrs, "posx", _attr_ci(attrs, "pos", str(cur_cell.x))))
				_move_target_cell = Vector2i(clampi(tx, 0, max_cols - 1), cur_cell.y)
			"absolutey":
				_move_func_mode = 5
				var ty: int = int(_attr_ci(attrs, "posy", _attr_ci(attrs, "pos", str(cur_cell.y))))
				_move_target_cell = Vector2i(cur_cell.x, clampi(ty, 0, max_rows - 1))
			_:
				_move_func_mode = 0
				var dir: int = _parse_direction(_attr_ci(attrs, "direction", ""))
				if dir < 0:
					dir = npc.get_facing_dir()
				_move_target_dir = dir
				var dist_tiles: int = int(_attr_ci(attrs, "distance", "0"))
				_move_remaining_px = float(dist_tiles * 40) if dist_tiles > 0 else 0.0
				npc.set_walk_direction(dir)

	# CMapActionMove modes 1..5 (ca_part1.c:sub_7720B5 L720218-720290)
	if _move_func_mode >= 1 and _move_func_mode <= 5:
		# sub_772026 L720172-720188: timeout fires failAction (trigger 11) if no new cell visited
		if not _move_visited_cells.has(cur_cell):
			_move_visited_cells[cur_cell] = true
			_move_last_progress_tick = current_tick
		elif _move_timeout_ticks > 0:
			if (current_tick - _move_last_progress_tick) >= _move_timeout_ticks:
				var stop_st_to: int = 6 + npc.get_facing_dir()
				npc.set_state_and_reset(stop_st_to)
				dispatch_trigger(11)
				return true
		var next_dir: int = -1
		var center_px: Vector2i = npc.get_center_pos()
		match _move_func_mode:
			1, 2:
				# sub_771D71 L719993-719999
				if _move_target_cell.x >= 0 and _move_target_cell.x < max_cols and _move_target_cell.y >= 0 and _move_target_cell.y < max_rows:
					if cur_cell != _move_target_cell:
						if cur_cell.y != _move_target_cell.y:
							next_dir = 3 if _move_target_cell.y > cur_cell.y else 1
						else:
							next_dir = 0 if _move_target_cell.x <= cur_cell.x else 2
			3:
				# sub_771DD8 L720020-720035: compares NPC center pixel (query 3 = GetCenterPos) vs (40*tx+20, 40*ty+20) within <= 5px
				if _move_target_cell.x >= 0 and _move_target_cell.x < max_cols and _move_target_cell.y >= 0 and _move_target_cell.y < max_rows:
					var tx_px: int = 40 * _move_target_cell.x + 20
					var ty_px: int = 40 * _move_target_cell.y + 20
					var adx: int = absi(tx_px - center_px.x)
					var ady: int = absi(ty_px - center_px.y)
					if adx <= 5 and ady <= 5:
						next_dir = -1
					elif ady > 5:
						next_dir = 3 if ty_px > center_px.y else 1
					else:
						next_dir = 0 if tx_px <= center_px.x else 2
			4:
				# sub_7720B5 L720245-720254: compares NPC center X (query 3) vs 40*tx+20
				var tx_px4: int = 40 * _move_target_cell.x + 20
				if _move_start_cell.x != _move_target_cell.x:
					if _move_start_cell.x >= _move_target_cell.x:
						next_dir = 0 if center_px.x > tx_px4 else -1
					else:
						next_dir = 2 if center_px.x < tx_px4 else -1
			5:
				# sub_7720B5 L720273-720282: compares NPC center Y (query 3) vs 40*ty+20
				var ty_px5: int = 40 * _move_target_cell.y + 20
				if _move_start_cell.y != _move_target_cell.y:
					if _move_start_cell.y >= _move_target_cell.y:
						next_dir = 1 if center_px.y > ty_px5 else -1
					else:
						next_dir = 3 if center_px.y < ty_px5 else -1
		if next_dir == -1:
			npc.set_state_and_reset(6 + npc.get_facing_dir())
			return true
		npc.set_walk_direction(next_dir)
		return false

	# Legacy fallback (mode 0)
	if _action_duration_ms > 0:
		if 30 * (current_tick - _action_start_tick) >= _action_duration_ms:
			return true
		return false
	if _move_remaining_px > 0.0:
		_move_remaining_px -= maxf(npc.move_speed, 1.0)
		return _move_remaining_px <= 0.0
	if grid != null and _move_target_dir >= 0:
		var d: Vector2i = GOBomb.BOMB_DIR_DELTAS[_move_target_dir]
		if not NpcCollideStrategy.can_npc_move_between_cells(
			npc, grid, cur_cell.x, cur_cell.y, cur_cell.x + d.x, cur_cell.y + d.y, _move_target_dir,
			bomb_cells.has(Vector2i(cur_cell.x + d.x, cur_cell.y + d.y)), passable_tiles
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
			npc.reset_cell_history()
	return true


func _exec_order_script(attrs: Dictionary) -> bool:
	var target_cls: int = int(_attr_ci(attrs, "class", "-1"))
	var trig_name: String = _attr_ci(attrs, "trigger", "")
	if target_cls >= 0 and not trig_name.is_empty() and game_context is MapScriptStageClear:
		var ms: MapScriptStageClear = game_context as MapScriptStageClear
		var trig_id: int = ms.parser.resolve_trigger_type_id(trig_name) if ms.parser != null else -1
		if trig_id >= 0:
			for other: GONpcObject in ms.script_objects:
				if other != null and other.is_valid and other.object_class == target_cls and other.script_obj != null:
					other.script_obj.dispatch_trigger(trig_id)
	return true


# @c_ref: ca_part1.c:sub_7744AC (L721867-722041) & sub_778A80 (L725746-725774)
# Parses defenseRange="Left=..;Top=..;BaseX=..;BaseY=.." (case-insensitive) and builds defense tile rect.
func _init_pattern_defense_rect(attrs: Dictionary, npc: GONpcObject) -> void:
	_pattern_defense_active = false
	_pattern_defense_rect = Rect2i()
	var raw: String = _attr_ci(attrs, "defenserange", "").strip_edges()
	if raw.is_empty():
		return
	var kv: Dictionary = {}
	var normalized: String = raw.replace(",", ";")
	for token: String in normalized.split(";", false):
		var pair: PackedStringArray = token.split("=", false, 1)
		if pair.size() == 2:
			var k: String = pair[0].strip_edges().to_lower()
			var v_str: String = pair[1].strip_edges()
			if v_str.is_valid_int():
				kv[k] = int(v_str)
	if not kv.has("left") or not kv.has("top"):
		return
	var half_x: int = int(kv["left"])
	var half_y: int = int(kv["top"])
	var init_cell: Vector2i = npc.get_grid_cell()
	var base_x: int = int(kv["basex"]) if kv.has("basex") else init_cell.x
	var base_y: int = int(kv["basey"]) if kv.has("basey") else init_cell.y
	# sub_778A80 L725768-725771: rect = (base_x - left, base_y - top, 2*left, 2*top)
	_pattern_defense_rect = Rect2i(base_x - half_x, base_y - half_y, 2 * half_x, 2 * half_y)
	_pattern_defense_active = true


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
		_action_duration_ms = _parse_duration_range_ms(_attr_ci(attrs, "duration", _attr_ci(attrs, "timeout", "0")))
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
		_pattern_wait_flag = StageClearScriptParser._parse_bool(_attr_ci(attrs, "wait", _attr_ci(attrs, "wiat", "0")))
		_pattern_think_flag = StageClearScriptParser._parse_bool(_attr_ci(attrs, "think", "1"))
		_pattern_first_tick = true
		_pattern_prev_open_neighbors = 0
		if _pattern_event_id == PATTERN_DEFENSE:
			_init_pattern_defense_rect(attrs, npc)

	# L721836-721838: query(18) = IsScriptControllable (state >= 2); if false -> finish when wait==0, else wait
	if not npc.is_script_controllable():
		return not _pattern_wait_flag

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
		PATTERN_DEFENSE:
			return _step_pattern_defense(npc, grid, bomb_cells, passable_tiles)
		_:
			return false


# @orig_method: 0x00777F2E CPatternHandler::GetLeadingCellForDir
# @c_ref: ca_part1.c:sub_777F2E (L725005-725072):
# Starts from center grid cell; for multi-tile bosses (rect w > 40 || h > 40), replaces the leading axis
# coordinate with the leading edge of the collision/centerBase rect divided by 40.
func _get_leading_cell_for_dir(npc: GONpcObject, dir: int) -> Vector2i:
	var cell: Vector2i = npc.get_grid_cell()
	var rect: Rect2i
	if npc.center_base != Vector2i.ZERO:
		rect = Rect2i(
			npc.pos_x,
			npc.pos_y - 2 * npc.center_base.y,
			2 * npc.center_base.x,
			2 * npc.center_base.y
		)
	else:
		rect = npc.get_collision_rect()
	if rect.size.x > 40 or rect.size.y > 40:
		match dir:
			0:
				cell.x = int(floor(float(rect.position.x) / 40.0))
			1:
				cell.y = int(floor(float(rect.position.y) / 40.0))
			2:
				cell.x = int(floor(float(rect.position.x + rect.size.x - 1) / 40.0))
			3:
				cell.y = int(floor(float(rect.position.y + rect.size.y - 1) / 40.0))
	return cell


# @orig_method: 0x00777E86 CPatternHandler::IsDirWithinMovableBounds
# @c_ref: ca_part1.c:sub_777E86 (L724964-724993) & sub_75DAAC case 32 (L703953):
# Checks CGONpcBasicMon::this[315..318] (movable_area_bounds) for dir (0: col>=L, 1: row>=T, 2: col<=R, 3: row<=B).
func _is_dir_within_movable_bounds(npc: GONpcObject, col: int, row: int, dir: int) -> bool:
	if not (npc is GONpcBasicMon):
		return true
	var bm: GONpcBasicMon = npc as GONpcBasicMon
	var b: Vector4i = bm.movable_area_bounds
	match dir:
		0:
			return col >= b.x
		1:
			return row >= b.y
		2:
			return col <= b.z
		3:
			return row <= b.w
		_:
			return true


# @c_ref: ca_part1.c:sub_778043 (L725081-725119) — returns true if target cell is BLOCKED for NPC entering along dir
func _is_tile_blocked_for_npc(
	npc: GONpcObject,
	grid: TileGrid,
	from_cell: Vector2i,
	to_cell: Vector2i,
	dir: int,
	bomb_cells: Dictionary,
	passable_tiles: Dictionary
) -> bool:
	return not NpcCollideStrategy.can_npc_move_between_cells(
		npc, grid, from_cell.x, from_cell.y, to_cell.x, to_cell.y, dir,
		bomb_cells.has(to_cell), passable_tiles
	)


# @orig_method: 0x0077818C CPatternHandler::ChooseRandomDirection
# @c_ref: ca_part1.c:sub_77818C (L725149-725222):
# Reads NPC prev_grid_cell (query 12 = CGONpcBasicMon::this[323..324], updated ONLY on cell transition by sub_75CF77),
# checks all 4 directions using sub_777F2E + sub_77814D + sub_777E86, avoiding immediate reverse unless dead-end.
func _choose_random_valid_dir(
	npc: GONpcObject,
	grid: TileGrid,
	bomb_cells: Dictionary,
	passable_tiles: Dictionary
) -> bool:
	var cur: Vector2i = npc.get_grid_cell()
	var prev: Vector2i = npc.prev_grid_cell
	var back_dir: int = -1
	if prev.x >= 0:
		if prev.x < cur.x:
			back_dir = 0
		elif prev.x > cur.x:
			back_dir = 2
		elif prev.y < cur.y:
			back_dir = 1
		elif prev.y > cur.y:
			back_dir = 3
	var candidates: Array[int] = []
	var fallback_back: int = -1
	for d: int in range(4):
		var lead: Vector2i = _get_leading_cell_for_dir(npc, d)
		var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[d]
		var nxt := Vector2i(lead.x + delta.x, lead.y + delta.y)
		if not _is_tile_blocked_for_npc(npc, grid, lead, nxt, d, bomb_cells, passable_tiles) and _is_dir_within_movable_bounds(npc, lead.x, lead.y, d):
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
# @c_ref: ca_part1.c:sub_778FB9 (L726036-726104):
# Walks straight until leading-edge cell ahead is blocked, then chooses a new valid direction via sub_77818C.
func _step_pattern_line(
	npc: GONpcObject,
	grid: TileGrid,
	bomb_cells: Dictionary,
	passable_tiles: Dictionary
) -> bool:
	if _pattern_first_tick:
		_pattern_first_tick = false
		if _pattern_think_flag:
			return _choose_random_valid_dir(npc, grid, bomb_cells, passable_tiles)
		npc.set_walk_direction(npc.get_facing_dir())
		return true
	var dir: int = npc.get_walk_direction()
	if dir < 0:
		return _choose_random_valid_dir(npc, grid, bomb_cells, passable_tiles)
	var lead: Vector2i = _get_leading_cell_for_dir(npc, dir)
	var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[dir]
	var nxt := Vector2i(lead.x + delta.x, lead.y + delta.y)
	if _is_tile_blocked_for_npc(npc, grid, lead, nxt, dir, bomb_cells, passable_tiles):
		return _choose_random_valid_dir(npc, grid, bomb_cells, passable_tiles)
	return false


# @orig_class: CPatternHandlerFree
# @c_ref: ca_part1.c:sub_778D84 (L725913-725995):
# Picks random direction on first tick, when blocked ahead, OR whenever open-neighbor count around
# leading cell changes (v8 >= 1 && v8 != this[13]); corner-slide in sub_75CD28 aligns 90-degree turns smoothly.
func _step_pattern_free(
	npc: GONpcObject,
	grid: TileGrid,
	bomb_cells: Dictionary,
	passable_tiles: Dictionary
) -> bool:
	if _pattern_first_tick:
		_pattern_first_tick = false
		return _choose_random_valid_dir(npc, grid, bomb_cells, passable_tiles)
	var dir: int = npc.get_walk_direction()
	if dir < 0:
		return _choose_random_valid_dir(npc, grid, bomb_cells, passable_tiles)
	var lead: Vector2i = _get_leading_cell_for_dir(npc, dir)
	var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[dir]
	var nxt := Vector2i(lead.x + delta.x, lead.y + delta.y)
	if _is_tile_blocked_for_npc(npc, grid, lead, nxt, dir, bomb_cells, passable_tiles):
		return _choose_random_valid_dir(npc, grid, bomb_cells, passable_tiles)
	# L725980-725994: count open neighbors around lead in all 4 directions
	var open_count: int = 0
	for d: int in range(4):
		var dd: Vector2i = GOBomb.BOMB_DIR_DELTAS[d]
		var nb := Vector2i(lead.x + dd.x, lead.y + dd.y)
		if not _is_tile_blocked_for_npc(npc, grid, lead, nb, d, bomb_cells, passable_tiles):
			open_count += 1
	if open_count >= 1 and open_count != _pattern_prev_open_neighbors:
		_pattern_prev_open_neighbors = open_count
		return _choose_random_valid_dir(npc, grid, bomb_cells, passable_tiles)
	_pattern_prev_open_neighbors = open_count
	return false


# @orig_class: CPatternHandlerChase
# @c_ref: ca_part1.c:sub_778849 (L725613-725692) & sub_77872C (L725534-725601):
# Same cell: compares NPC center pixel vs bomber center pixel if |dx| > 10 or |dy| > 10.
# Same row/col within userDist tiles with clear line of sight (sub_77872C): chases straight along that axis.
func _step_pattern_chase(
	npc: GONpcObject,
	grid: TileGrid,
	bombers: Array[GOBomber],
	bomb_cells: Dictionary,
	passable_tiles: Dictionary
) -> bool:
	var mcell: Vector2i = npc.get_grid_cell()
	var npc_center: Vector2i = npc.get_center_pos()
	for b: GOBomber in bombers:
		if b == null or not b.is_valid or b.is_dead:
			continue
		var bcell: Vector2i = b.get_grid_cell()
		# L725662-725692: same cell pixel-threshold chase (> 10px) using center pixels (query 3 vs bomber vtable+108)
		if bcell == mcell:
			var b_center := Vector2i(b.pos_x + 20, b.pos_y - 15)
			var dx: int = npc_center.x - b_center.x
			if absi(dx) > 10:
				npc.set_walk_direction(0 if dx >= 0 else 2)
				return true
			var dy: int = npc_center.y - b_center.y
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
# @c_ref: ca_part1.c:sub_778365 (L725280 scan), sub_7784A8 (L725350 select), sub_778592 (L725427 step)
func _step_pattern_avoid(
	npc: GONpcObject,
	grid: TileGrid,
	bombers: Array[GOBomber],
	bomb_cells: Dictionary,
	passable_tiles: Dictionary
) -> bool:
	var bomber_cells: Dictionary = {}
	for b: GOBomber in bombers:
		if b != null and b.is_valid and not b.is_dead:
			bomber_cells[b.get_grid_cell()] = true
	if bomber_cells.is_empty():
		return false
	var scores: Array[int] = [0, 0, 0, 0]
	for d: int in range(4):
		scores[d] = _avoid_scan_direction(npc, d, bomber_cells, grid, bomb_cells, passable_tiles)
	# sub_7784A8 (L725372-725420)
	var safe_dirs: Array[int] = []
	var threat_count: int = 0
	for d: int in range(4):
		if scores[d] == 0:
			safe_dirs.append(d)
		elif scores[d] >= 1:
			threat_count += 1
	if threat_count == 0:
		return false
	var best_dist: int = _pattern_user_dist
	var best_threat_dir: int = -1
	for d: int in range(4):
		var sc: int = scores[d]
		if sc >= 1 and scores[(d + 2) % 4] != -1 and sc <= best_dist:
			best_dist = sc
			best_threat_dir = d
	var chosen: int = -1
	if best_threat_dir != -1:
		chosen = (best_threat_dir + 2) % 4
	elif not safe_dirs.is_empty():
		chosen = safe_dirs[_rng.randi() % safe_dirs.size()]
	if chosen != -1:
		npc.set_walk_direction(chosen)
	return true


# @orig_method: 0x00778365 CPatternHandlerAvoid::ScanDirection
# @c_ref: ca_part1.c:sub_778365 (L725280-725347):
# Returns -1 if step 1 blocked, 0 if blocked at step > 1 or no threat within userDist,
# or step distance k (1..userDist) if a bomber occupies step k (or either perpendicular neighbor for k > 1).
func _avoid_scan_direction(
	npc: GONpcObject,
	dir: int,
	bomber_cells: Dictionary,
	grid: TileGrid,
	bomb_cells: Dictionary,
	passable_tiles: Dictionary
) -> int:
	if dir < 0 or dir > 3 or _pattern_user_dist < 1:
		return 0
	var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[dir]
	var cur: Vector2i = _get_leading_cell_for_dir(npc, dir)
	for step_k: int in range(1, _pattern_user_dist + 1):
		var nxt := Vector2i(cur.x + delta.x, cur.y + delta.y)
		if _is_tile_blocked_for_npc(npc, grid, cur, nxt, dir, bomb_cells, passable_tiles):
			return -1 if step_k == 1 else 0
		cur = nxt
		if bomber_cells.has(cur):
			return step_k
		if step_k > 1:
			if (dir % 2) != 0:
				if bomber_cells.has(Vector2i(cur.x - 1, cur.y)) or bomber_cells.has(Vector2i(cur.x + 1, cur.y)):
					return step_k
			else:
				if bomber_cells.has(Vector2i(cur.x, cur.y - 1)) or bomber_cells.has(Vector2i(cur.x, cur.y + 1)):
					return step_k
	return 0


# @orig_class: CPatternHandlerDefense
# @c_ref: ca_part1.c:sub_778AE4 (L725777-725802) & sub_778BB5 (L725805-725870)
func _is_defense_move_valid(
	npc: GONpcObject,
	from_cell: Vector2i,
	to_cell: Vector2i,
	dir: int,
	grid: TileGrid,
	bomb_cells: Dictionary,
	passable_tiles: Dictionary
) -> bool:
	if _is_tile_blocked_for_npc(npc, grid, from_cell, to_cell, dir, bomb_cells, passable_tiles):
		return false
	var rx0: int = _pattern_defense_rect.position.x
	var ry0: int = _pattern_defense_rect.position.y
	var rx1: int = rx0 + maxi(_pattern_defense_rect.size.x - 1, 0)
	var ry1: int = ry0 + maxi(_pattern_defense_rect.size.y - 1, 0)
	# sub_A21440 inclusive rect check (L725790)
	if to_cell.x >= rx0 and to_cell.x <= rx1 and to_cell.y >= ry0 and to_cell.y <= ry1:
		return true
	# sub_A21010 squared Euclidean distance to defense rect center (L725792-725801)
	var cx: int = int((rx0 + rx1) / 2)
	var cy: int = int((ry0 + ry1) / 2)
	var d_cur: int = (from_cell.x - cx) * (from_cell.x - cx) + (from_cell.y - cy) * (from_cell.y - cy)
	var d_nxt: int = (to_cell.x - cx) * (to_cell.x - cx) + (to_cell.y - cy) * (to_cell.y - cy)
	return d_nxt <= d_cur


func _step_pattern_defense(
	npc: GONpcObject,
	grid: TileGrid,
	bomb_cells: Dictionary,
	passable_tiles: Dictionary
) -> bool:
	if not _pattern_defense_active:
		return false
	var cur_dir: int = npc.get_walk_direction()
	if cur_dir < 0:
		cur_dir = npc.get_facing_dir()
	var lead: Vector2i = _get_leading_cell_for_dir(npc, cur_dir)
	var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[cur_dir]
	var nxt := Vector2i(lead.x + delta.x, lead.y + delta.y)
	if _is_defense_move_valid(npc, lead, nxt, cur_dir, grid, bomb_cells, passable_tiles):
		return false
	var valid_dirs: Array[int] = []
	for d: int in range(4):
		if d == cur_dir:
			continue
		var dd: Vector2i = GOBomb.BOMB_DIR_DELTAS[d]
		var alt := Vector2i(lead.x + dd.x, lead.y + dd.y)
		if _is_defense_move_valid(npc, lead, alt, d, grid, bomb_cells, passable_tiles):
			valid_dirs.append(d)
	if valid_dirs.is_empty():
		return false
	npc.set_walk_direction(valid_dirs[_rng.randi() % valid_dirs.size()])
	return true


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
		while true:
			var cur := Vector2i(from_cell.x, y)
			var prev := Vector2i(from_cell.x, y - step)
			if _is_tile_blocked_for_npc(npc, grid, prev, cur, dir, bomb_cells, passable_tiles):
				return -1
			if y == to_cell.y:
				break
			y += step
		return dir
	if from_cell.y == to_cell.y:
		var dist: int = absi(from_cell.x - to_cell.x)
		if dist == 0 or dist > _pattern_user_dist:
			return -1
		var dir: int = 0 if from_cell.x > to_cell.x else 2
		var step: int = -1 if dir == 0 else 1
		var x: int = from_cell.x
		while true:
			var cur := Vector2i(x, from_cell.y)
			var prev := Vector2i(x - step, from_cell.y)
			if _is_tile_blocked_for_npc(npc, grid, prev, cur, dir, bomb_cells, passable_tiles):
				return -1
			if x == to_cell.x:
				break
			x += step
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
	_call_stack.clear()
	_reset_action_runtime()
