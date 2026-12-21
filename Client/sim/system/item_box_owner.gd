# @orig_class: CItemBoxOwner
# @c_ref: game_screen_matrix.md (CItemBoxOwner)
# @status: done
class_name ItemBoxOwner
extends RefCounted

var owner_slot: int = -1
var pending_boxes: Array[Dictionary] = []


# @c_ref: CItemBoxOwner::CItemBoxOwner
func _init(p_owner_slot: int = -1) -> void:
	owner_slot = p_owner_slot
	pending_boxes = []


func enqueue_box(box_id: int, tile: Vector2i) -> void:
	pending_boxes.append({"box_id": box_id, "tile": tile})
