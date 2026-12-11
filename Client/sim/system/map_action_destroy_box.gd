# @orig_class: CMapActionDestroyBox
# @status: done
class_name MapActionDestroyBox
extends MapAction

var target_tile: Vector2i = Vector2i.ZERO
var box_movability: int = MapEnums.EBoxMovability.BOX_FIXED
var destroyed: bool = false


# @orig_method: 0x00770BF8 CMapActionDestroyBox::CMapActionDestroyBox
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	target_tile = Vector2i.ZERO
	destroyed = false


# @orig_method: 0x00770C2F CMapActionDestroyBox::~CMapActionDestroyBox
func dispose() -> void:
	is_bound_state = 0


func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	if tile_grid != null and tile_grid.in_bounds(target_tile.x, target_tile.y):
		destroyed = true
	is_bound_state = 2
	return true
