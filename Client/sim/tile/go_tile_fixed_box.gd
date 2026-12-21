# @orig_class: CGOTileFixedBox
# @c_ref: game_screen_matrix.md (CGOTileFixedBox)
# @status: done
class_name GOTileFixedBox
extends GameObject

var tile_x: int = 0
var tile_y: int = 0
var box_item_id: int = -1
var destroyed: bool = false


# @c_ref: CGOTileFixedBox::CGOTileFixedBox
func _init(p_tx: int = 0, p_ty: int = 0, p_item_id: int = -1) -> void:
	super._init()
	tile_x = p_tx
	tile_y = p_ty
	box_item_id = p_item_id
	destroyed = false
	set_valid(true)


func destroy_box() -> int:
	if destroyed:
		return -1
	destroyed = true
	set_valid(false)
	return box_item_id
