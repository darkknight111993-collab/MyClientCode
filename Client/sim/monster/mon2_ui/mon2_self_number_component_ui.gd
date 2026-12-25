# @orig_class: CMon2SelfNumberComponentUI
# @c_ref: ca_part1.c:sub_524FA6 (L241836-241880 case 6/7, L241947-241968 case 9)
# @status: partial
class_name Mon2SelfNumberComponentUI
extends IMon2ResultUI

const DIGITS_DEFAULT: int = 4 # case 6/7: this[5] = 4, this[6] = 0
const DIGITS_WIDE: int = 6    # case 9:   this[5] = 6, this[6] = 1

var value: int = 0                  # this[4] = *(player + 12 / 224 / 108)
var digit_count: int = DIGITS_DEFAULT # this[5]
var flag: int = 0                   # this[6]


# @orig_method: 0x00524FA6 CMonSeason2ResultDlg::BuildComponent (case 6/7/9: CMon2SelfNumberComponentUI)
func _init(p_value: int = 0, p_digit_count: int = DIGITS_DEFAULT, p_flag: int = 0) -> void:
	super._init("self_number")
	value = p_value
	digit_count = p_digit_count
	flag = p_flag


func update_from_result(result_data: Dictionary) -> void:
	value = int(result_data.get("self_number", result_data.get("score", value)))
	numeric_value = value
