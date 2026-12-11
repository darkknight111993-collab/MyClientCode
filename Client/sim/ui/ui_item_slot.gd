# @orig_class: CUIItemSlot
# @status: done
class_name UIItemSlot
extends UIDialog

var control_type: int = StageEnums.EUIControlType.UI_ITEMSLOT
var item_id: int = -1
var stack_count: int = 0
var locked: bool = false
var selected: bool = false


func _init() -> void:
	super._init()
	control_type = StageEnums.EUIControlType.UI_ITEMSLOT
	item_id = -1
	stack_count = 0


func set_item(p_item_id: int, p_count: int = 1) -> void:
	item_id = p_item_id
	stack_count = maxi(p_count, 0)


func clear_item() -> void:
	item_id = -1
	stack_count = 0
	selected = false


func is_empty() -> bool:
	return item_id < 0 or stack_count <= 0
