# @orig_class: CElecDisplayDlg
# @c_ref: sub_427D4F (ctor)
# @status: partial
class_name ElecDisplayDlg
extends UIDialog

const DIALOG_TEMPLATE: String = "Dialog/Dlg_ElecDisplay"       # 0x00C12C1C
const DIALOG_TITLE: String = "ElecDisplay Dialog"              # 0x00C12C08
const ICON_TEMPLATE_FORMAT: String = "Icon/ItemElecDisplay%03d" # 0x00C12C34
const EXPLAIN_KEY: String = "ExplainElecDisplay"               # 0x00C12C50
const EDIT_BOX_MSG_KEY: String = "ElecDisplayEditBoxMsg"       # 0x00C12C64

var item_flag_837: int = 0          # this[837] = 0
var display_id: int = 1             # this[838] = 1
var state_839: int = 0              # this[839] = 0
var owner_ref: Variant = null       # this[841] = a2
var message_text: String = ""
var template_name: String = DIALOG_TEMPLATE
var title_text: String = DIALOG_TITLE


# @orig_method: 0x00427D4F CElecDisplayDlg::CElecDisplayDlg
func _init(p_owner: Variant = null) -> void:
	super._init()
	item_flag_837 = 0
	display_id = 1
	state_839 = 0
	owner_ref = p_owner
	message_text = ""
	template_name = DIALOG_TEMPLATE
	title_text = DIALOG_TITLE


static func format_icon_template(p_display_id: int) -> String:
	return ICON_TEMPLATE_FORMAT % p_display_id


func set_display_id(p_display_id: int) -> void:
	display_id = maxi(p_display_id, 1)


func set_message_text(p_text: String) -> void:
	message_text = p_text


func close() -> void:
	item_flag_837 = 0
	state_839 = 0
	message_text = ""
	super.close()
