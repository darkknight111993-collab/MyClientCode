# @orig_class: CInvenItemView
# @status: done
class_name InvenItemView
extends UIDialog

var bound_item: UserItem = null
var highlighted: bool = false
var badge_text: String = ""


# @orig_method: 0x008D3DAC CInvenItemView::CInvenItemView
func _init() -> void:
	super._init()
	bound_item = null
	highlighted = false
	badge_text = ""


# TODO_VERIFY: 0x014CE1AC (code_0736.c) is rebased CInvenItemView ctor, not BindItem
func bind_item(item: UserItem) -> void:
	bound_item = item
	if item == null:
		badge_text = ""
		highlighted = false
		return
	highlighted = item.equipped
	badge_text = "E" if item.equipped else ("x%d" % item.quantity if item.quantity > 1 else "")
