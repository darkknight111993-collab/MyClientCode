# @orig_class: CMon2SimpleNumberComponentUI
# @c_ref: ca_part1.c:sub_524FA6 (L242189-242212, case 19)
# @status: partial
class_name Mon2SimpleNumberComponentUI
extends IMon2ResultUI

const DEFAULT_DIGITS: int = 4  # L242202: v78[5] = 4
const DEFAULT_OFFSET_X: int = 32 # L242203: v78[6] = 32
const DEFAULT_STEP_X: int = 10 # L242204: v78[7] = 10

var value: int = 0                    # this[4]
var digit_count: int = DEFAULT_DIGITS # this[5]
var layout_a: int = DEFAULT_OFFSET_X  # this[6]
var layout_b: int = DEFAULT_STEP_X    # this[7]


# @orig_method: 0x00524FA6 CMonSeason2ResultDlg::BuildComponent (case 19: CMon2SimpleNumberComponentUI)
func _init(p_value: int = 0, p_digits: int = DEFAULT_DIGITS, p_a: int = DEFAULT_OFFSET_X, p_b: int = DEFAULT_STEP_X) -> void:
	super._init("simple_number")
	value = p_value
	digit_count = p_digits
	layout_a = p_a
	layout_b = p_b


func update_from_result(result_data: Dictionary) -> void:
	value = int(result_data.get("simple_number", value))
	numeric_value = value
