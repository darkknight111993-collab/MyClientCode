# @orig_class: CMon2AvartarComponentUI
# @c_ref: ca_part1.c:sub_524FA6 (L241698-241725, case 0)
# @status: partial
class_name Mon2AvartarComponentUI
extends IMon2ResultUI

var avatar_param: int = 0   # this[7]
var is_single_slot: bool = false # this[8] = (v104[2] <= 1u)


# @orig_method: 0x00524FA6 CMonSeason2ResultDlg::BuildComponent (case 0: CMon2AvartarComponentUI)
func _init(p_avatar_param: int = 0, p_is_single_slot: bool = false) -> void:
	super._init("avatar")
	avatar_param = p_avatar_param
	is_single_slot = p_is_single_slot


func update_from_result(result_data: Dictionary) -> void:
	avatar_param = int(result_data.get("avatar_param", result_data.get("char_id", avatar_param)))
	is_single_slot = bool(result_data.get("is_single_slot", is_single_slot))
	numeric_value = avatar_param
