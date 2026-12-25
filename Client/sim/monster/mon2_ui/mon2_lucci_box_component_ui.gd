# @orig_class: CMon2LucciBoxComponentUI
# @c_ref: ca_part1.c:sub_524FA6 (L242291-242311, case 22)
# @status: partial
class_name Mon2LucciBoxComponentUI
extends IMon2ResultUI

var lucci_amount: int = 0 # this[4] = v91


# @orig_method: 0x00524FA6 CMonSeason2ResultDlg::BuildComponent (case 22: CMon2LucciBoxComponentUI)
func _init(p_lucci_amount: int = 0) -> void:
	super._init("lucci")
	lucci_amount = p_lucci_amount


func update_from_result(result_data: Dictionary) -> void:
	lucci_amount = int(result_data.get("lucci", lucci_amount))
	numeric_value = lucci_amount
