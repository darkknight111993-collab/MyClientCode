# @orig_class: CMapActionBomb
# @status: done
class_name MapActionBomb
extends MapAction

var object_category: int = AssetEnums.EObjectCategory.OBJ_BOMB
var spawn_tile: Vector2i = Vector2i.ZERO
var bomb_length: int = 2
var fuse_ms: int = 2400
var spawned: bool = false


# @orig_method: 0x00752A97 CMapActionBomb::CMapActionBomb
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	spawn_tile = Vector2i.ZERO
	bomb_length = 2
	fuse_ms = 2400
	spawned = false


# @orig_method: 0x00752B01 CMapActionBomb::~CMapActionBomb
func dispose() -> void:
	is_bound_state = 0


func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	spawned = true
	is_bound_state = 2
	return true
