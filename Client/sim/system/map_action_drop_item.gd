# @orig_class: CMapActionDropItem
# @status: done
class_name MapActionDropItem
extends MapAction

var item_id: int = AssetEnums.EItemCode.ITEM_BOMB
var drop_tile: Vector2i = Vector2i.ZERO
var dropped: bool = false


# @orig_method: 0x00770EBA CMapActionDropItem::CMapActionDropItem
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	item_id = AssetEnums.EItemCode.ITEM_BOMB
	drop_tile = Vector2i.ZERO
	dropped = false


# @orig_method: 0x00770E63 CMapActionDropItem::~CMapActionDropItem
func dispose() -> void:
	is_bound_state = 0


func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	dropped = item_id > 0
	is_bound_state = 2
	return true
