# @orig_class: CMon2BonusTextureComponentUI
# @c_ref: ca_part1.c:sub_524622 (L241097-241104 ctor), sub_524FA6 (L241970-242045 case 12/13)
# @status: partial
class_name Mon2BonusTextureComponentUI
extends IMon2ResultUI

const DEFAULT_FLAG: int = 0x11 # L241998/242034: a4 = 0x11

var bonus_items: Array = []    # this[4..7] copied via sub_524442
var param_a: int = 0           # this[8] = a3 (0 in case 12/13)
var param_b: int = DEFAULT_FLAG # this[9] = a4 (0x11 in case 12/13)


# @orig_method: 0x00524622 CMon2BonusTextureComponentUI::CMon2BonusTextureComponentUI
func _init(p_items: Array = [], p_param_a: int = 0, p_param_b: int = DEFAULT_FLAG) -> void:
	super._init("bonus_texture")
	bonus_items = p_items.duplicate()
	param_a = p_param_a
	param_b = p_param_b


func update_from_result(result_data: Dictionary) -> void:
	var raw: Variant = result_data.get("bonus_items", null)
	if raw is Array:
		bonus_items = (raw as Array).duplicate()
	numeric_value = bonus_items.size()
