# @orig_class: CRPGDecoItem
# @c_ref: sub_8C5BD2, ca_part1.c:538584-538620
# @status: done
class_name RPGDecoItem
extends RPGItem

var deco_type: int = 0
var removed_notified: bool = false


func _init(p_item_id: int = 0, p_char_id: int = 0, p_slot: int = -1, p_deco_type: int = 0) -> void:
	super._init(p_item_id, p_char_id, p_slot, 1)
	deco_type = p_deco_type
	removed_notified = false


# @c_ref: sub_8C5BD2
func on_depleted() -> void:
	item_count = 0
	removed_notified = true
