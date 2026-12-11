# @orig_class: CMapActionItem
# @status: done
class_name MapActionItem
extends MapAction

var item_type: int = AssetEnums.EItemCode.ITEM_BOMB
var tile_pos: Vector2i = Vector2i.ZERO
var spawned: bool = false


# @orig_method: 0x00752D9D CMapActionItem::CMapActionItem
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	item_type = AssetEnums.EItemCode.ITEM_BOMB
	tile_pos = Vector2i.ZERO
	spawned = false


# @orig_method: 0x00752D46 CMapActionItem::~CMapActionItem
func dispose() -> void:
	is_bound_state = 0


func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	spawned = true
	is_bound_state = 2
	return true
