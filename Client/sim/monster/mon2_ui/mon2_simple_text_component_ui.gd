# @orig_class: CMon2SimpleTextComponentUI
# @c_ref: ca_part1.c:sub_520F8A (L237971-237978 ctor), sub_524FA6 (L242312-242322 default case)
# @status: partial
class_name Mon2SimpleTextComponentUI
extends IMon2ResultUI

var text: String = ""


# @orig_method: 0x00520F8A CMon2SimpleTextComponentUI::CMon2SimpleTextComponentUI
func _init(p_text: String = "") -> void:
	super._init("simple_text")
	text = p_text


func update_from_result(result_data: Dictionary) -> void:
	text = str(result_data.get("simple_text", text))
	numeric_value = text.length()
