# @orig_class: CMapActionGround
# @status: done
class_name MapActionGround
extends MapAction

var ground_tile: Vector2i = Vector2i.ZERO
var ground_type: int = MapEnums.ETileType.TILE_GROUND
var applied: bool = false


# @orig_method: 0x00752CC6 CMapActionGround::CMapActionGround
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	ground_tile = Vector2i.ZERO
	ground_type = MapEnums.ETileType.TILE_GROUND
	applied = false


# @orig_method: 0x00752B86 CMapActionGround::~CMapActionGround
func dispose() -> void:
	is_bound_state = 0


func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	applied = true
	is_bound_state = 2
	return true
