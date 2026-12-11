# @orig_class: CGOSquareObject
# @status: done
class_name GOSquareObject
extends GameObject

var square_obj_id: int = 0
var interact_radius_px: int = 48
var display_title: String = ""


# @orig_method: 0x00876218 CGOSquareObject::CGOSquareObject
func _init(p_id: int = 0, p_title: String = "") -> void:
	square_obj_id = p_id
	interact_radius_px = 48
	display_title = p_title
	set_valid(true)


# @orig_method: 0x00876269 CGOSquareObject::IsInInteractRange
func is_in_interact_range(px: int, py: int) -> bool:
	var dx: int = px - pos_x
	var dy: int = py - pos_y
	return (dx * dx + dy * dy) <= (interact_radius_px * interact_radius_px)
