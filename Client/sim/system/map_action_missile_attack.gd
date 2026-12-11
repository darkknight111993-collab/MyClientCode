# @orig_class: CMapActionMissileAttack
# @status: done
class_name MapActionMissileAttack
extends MapAction

var origin_tile: Vector2i = Vector2i.ZERO
var target_tile: Vector2i = Vector2i.ZERO
var missile_speed: int = 240
var launched: bool = false


# @orig_method: 0x0076F478 CMapActionMissileAttack::CMapActionMissileAttack
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	origin_tile = Vector2i.ZERO
	target_tile = Vector2i.ZERO
	missile_speed = 240
	launched = false


# @orig_method: 0x0076F4D5 CMapActionMissileAttack::~CMapActionMissileAttack
func dispose() -> void:
	is_bound_state = 0


func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	launched = true
	is_bound_state = 2
	return true
