# @orig_class: CShopTextDialog
# @c_ref: shop_charte_matrix.md (CShopTextDialog)
# @status: done
class_name ShopTextDialog
extends UIDialog

const SPRITE_DLG: String = "MyInfo/Dlg_MI-Dialog"

var message_text: String = ""
var accepted: bool = false


# @c_ref: CShopTextDialog::CShopTextDialog
func _init(p_message: String = "") -> void:
	super._init()
	message_text = p_message
	accepted = false


func set_message(p_message: String) -> void:
	message_text = p_message


func accept() -> void:
	accepted = true
	close()
