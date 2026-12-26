# @orig_class: CRPGItemStrengthenDlg
# @c_ref: sub_81B6CA (refresh/tooltip), RTTI 0xE457E8
# @status: partial
class_name RPGItemStrengthenDlg
extends UIDialog

const KEY_CURRENT_LUCCI: String = "RPGStrengthenDlgCurrentLucci" # 0x00C6EA74
const KEY_SELECT_ITEM: String = "RPGItemUpgradeSelectItem"       # 0x00C6E8B8
const TOOLTIP_TEMPLATE: String = "GlobalUI/Glob_ToolTip"         # 0x00C160F0
const TEXT_COLOR: Color = Color8(0, 55, 119)                     # sub_81B6CA: sub_A2A5E0(0, 55, 119)

var target_item_ref: Variant = null # this + 16432 (a2 in sub_81B6CA)
var status_text: String = ""
var lucci_tooltip_text: String = ""
var field_18156: int = 0            # this + 18156 = 0
var field_18160: int = 0            # this + 18160 = 0


# @orig_method: 0x0081B6CA CRPGItemStrengthenDlg::Refresh
func refresh(p_target_item: Variant = null) -> void:
	field_18156 = 0
	field_18160 = 0
	target_item_ref = p_target_item
	if p_target_item == null:
		status_text = KEY_SELECT_ITEM
	else:
		status_text = ""
