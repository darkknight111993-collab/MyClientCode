# @orig_class: CGOSlotDecorator
# @status: done
class_name GOSlotDecorator
extends GameObject

var slot_index: int = 0
var frame_deco_id: int = -1
var emblem_id: int = -1


# @orig_method: 0x005BCC4C CGOSlotDecorator::CGOSlotDecorator
func _init(p_slot: int = 0) -> void:
	slot_index = p_slot
	frame_deco_id = -1
	emblem_id = -1
	set_valid(true)


func apply_slot_cosmetics(p_frame_id: int, p_emblem_id: int) -> void:
	frame_deco_id = p_frame_id
	emblem_id = p_emblem_id
