# @orig_class: CAIGoalBomb
# @status: done
class_name AIGoalBomb
extends RefCounted

const GOAL_TYPE_BOMB: int = 14
const STATUS_INACTIVE: int = 0
const STATUS_ACTIVE: int = 1
const STATUS_COMPLETED: int = 3
const ACTION_PLACE_BOMB: int = 0x10

var aux_1: int = 0
var aux_2: int = 0
var status: int = STATUS_INACTIVE
var goal_type: int = GOAL_TYPE_BOMB
var action_flags: int = 0
var last_agent_pos: Vector2i = Vector2i.ZERO

var _owner_agent_ref: WeakRef = null
var owner_agent: RefCounted:
	get:
		if _owner_agent_ref == null:
			return null
		return _owner_agent_ref.get_ref() as RefCounted
	set(v):
		_owner_agent_ref = weakref(v) if v != null else null

var _can_place_cb: Callable = Callable()


# @orig_method: 0x0078B323 CAIGoalBomb::CAIGoalBomb
func _init(p_agent: RefCounted = null) -> void:
	aux_1 = 0
	aux_2 = 0
	status = STATUS_INACTIVE
	goal_type = GOAL_TYPE_BOMB
	action_flags = 0
	last_agent_pos = Vector2i.ZERO
	owner_agent = p_agent


func set_can_place_callback(cb: Callable) -> void:
	_can_place_cb = cb


# @orig_method: 0x0078B399 CAIGoalBomb::Activate
func activate() -> void:
	status = STATUS_ACTIVE
	var agent: RefCounted = owner_agent
	if agent != null and agent.has_method("get_pos"):
		last_agent_pos = agent.call("get_pos") as Vector2i


# @orig_method: 0x00788A3C CAIGoal::ActivateIfInactive
func activate_if_inactive() -> void:
	if status == STATUS_INACTIVE:
		activate()


# @orig_method: 0x0078B3E6 CAIGoalBomb::CanPlaceBomb
func can_place_bomb(pos: Vector2i = last_agent_pos, p_map: TileGrid = null) -> bool:
	var agent: RefCounted = owner_agent
	if _can_place_cb.is_valid():
		return bool(_can_place_cb.call(pos, agent, p_map))
	if agent != null and agent.has_method("can_place_bomb_at"):
		return bool(agent.call("can_place_bomb_at", pos, p_map))
	if agent != null and agent.has_method("can_place_bomb"):
		var col: int = int(pos.x / TileGrid.TILE_SIZE)
		var row: int = int(pos.y / TileGrid.TILE_SIZE)
		return bool(agent.call("can_place_bomb", row, col))
	if p_map != null:
		var cell: Vector2i = TileGrid.pixel_to_grid(pos.x, pos.y)
		return p_map.is_in_bounds(cell.x, cell.y) and not p_map.is_blocked(cell.x, cell.y)
	return true


func _get_bomb_iface(agent: RefCounted) -> Variant:
	if agent == null:
		return null
	if agent.has_method("get_bomb_iface"):
		return agent.call("get_bomb_iface")
	if agent.get("bomb_owner") != null:
		return agent.get("bomb_owner")
	return agent


# @orig_method: 0x0078B43B CAIGoalBomb::Process
func process(p_action_flags: int = 0, p_map: TileGrid = null) -> Dictionary:
	activate_if_inactive()
	action_flags = p_action_flags
	if status == STATUS_ACTIVE:
		var agent: RefCounted = owner_agent
		var iface: Variant = _get_bomb_iface(agent)
		var active_bombs: int = 0
		var max_bombs: int = 0
		if iface != null:
			if iface.has_method("get_active_bombs"):
				active_bombs = int(iface.call("get_active_bombs"))
			if iface.has_method("get_max_bombs"):
				max_bombs = int(iface.call("get_max_bombs"))
		if active_bombs < max_bombs:
			var pos: Vector2i = last_agent_pos
			if agent != null and agent.has_method("get_pos"):
				pos = agent.call("get_pos") as Vector2i
			if can_place_bomb(pos, p_map):
				action_flags |= ACTION_PLACE_BOMB
			status = STATUS_COMPLETED
	return {
		"status": status,
		"action_flags": action_flags,
	}
