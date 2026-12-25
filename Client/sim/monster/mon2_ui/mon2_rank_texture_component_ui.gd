# @orig_class: CMon2RankTextureComponentUI
# @c_ref: ca_part1.c:sub_524FA6 (L241775-241796 case 3, L242127-242148 case 17)
# @status: partial
class_name Mon2RankTextureComponentUI
extends IMon2ResultUI

const SELF_LAYOUT_WIDTH: int = 12   # case 3: v37[5] = 12
const OTHER_LAYOUT_WIDTH: int = 170 # case 17: v72[5] = 170

var rank_value: int = 0               # this[4] = *(player + 220)
var layout_param: int = SELF_LAYOUT_WIDTH # this[5]


# @orig_method: 0x00524FA6 CMonSeason2ResultDlg::BuildComponent (case 3/17: CMon2RankTextureComponentUI)
func _init(p_rank_value: int = 0, p_layout_param: int = SELF_LAYOUT_WIDTH) -> void:
	super._init("rank")
	rank_value = p_rank_value
	layout_param = p_layout_param


func update_from_result(result_data: Dictionary) -> void:
	var raw: Variant = result_data.get("rank_value", result_data.get("rank", rank_value))
	if raw is int or raw is float:
		rank_value = int(raw)
	numeric_value = rank_value
