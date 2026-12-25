# @orig_class: CMon2SelfPlayerNameComponentUI
# @c_ref: ca_part1.c:sub_523EE7 (L240670-240677 ctor), sub_524FA6 (L241745-241771, case 2)
# @status: partial
class_name Mon2SelfPlayerNameComponentUI
extends IMon2ResultUI

var slot_flag: int = 0       # this[4] = a2
var player_name: String = "" # this[5..] copied via sub_4027AD


# @orig_method: 0x00523EE7 CMon2SelfPlayerNameComponentUI::CMon2SelfPlayerNameComponentUI
func _init(p_slot_flag: int = 0, p_name: String = "") -> void:
	super._init("self_player_name")
	slot_flag = p_slot_flag
	player_name = p_name


func update_from_result(result_data: Dictionary) -> void:
	player_name = str(result_data.get("self_player_name", player_name))
	slot_flag = int(result_data.get("slot_flag", slot_flag))
	numeric_value = slot_flag
