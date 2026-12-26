# @orig_class: CItemEvent
# @status: done
class_name ItemEvent
extends RefCounted

const ACTION_ACQUIRED: int = 0
const ACTION_CONSUMED: int = 1
const ACTION_EQUIPPED: int = 2
const ACTION_UNEQUIPPED: int = 3

var action_type: int = ACTION_ACQUIRED
var item_sn: int = 0
var item_id: int = 0
var delta_qty: int = 1


# @orig_method: 0x009BA8AE CItemEvent::CItemEvent
# @c_ref: code_0597.c sub_9BA80C is ~CItemEvent (dtor)
func _init(p_action: int = ACTION_ACQUIRED, p_sn: int = 0, p_item_id: int = 0, p_delta: int = 1) -> void:
	action_type = p_action
	item_sn = p_sn
	item_id = p_item_id
	delta_qty = p_delta
