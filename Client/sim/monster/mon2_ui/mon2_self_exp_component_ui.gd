# @orig_class: CMon2SelfExpComponentUI
# @c_ref: ca_part1.c:sub_524FA6 (L241882-241946, case 8)
# @status: partial
class_name Mon2SelfExpComponentUI
extends IMon2ResultUI

const MAX_LEVEL_SENTINEL: int = 1000 # L241896: v23[4] = 1000

var level_or_value: float = float(MAX_LEVEL_SENTINEL) # this[4] (int 1000 at max level, float otherwise)
var exp_start_pct: int = 0                            # this[5]
var reserved_zero: int = 0                            # this[6]
var exp_gain_pct: int = 0                             # this[7]


# @orig_method: 0x00524FA6 CMonSeason2ResultDlg::BuildComponent (case 8: CMon2SelfExpComponentUI)
func _init(p_level_val: float = float(MAX_LEVEL_SENTINEL), p_exp_start: int = 0, p_exp_gain: int = 0) -> void:
	super._init("self_exp")
	level_or_value = p_level_val
	exp_start_pct = p_exp_start
	reserved_zero = 0
	exp_gain_pct = p_exp_gain


func update_from_result(result_data: Dictionary) -> void:
	level_or_value = float(result_data.get("level", level_or_value))
	exp_start_pct = int(result_data.get("exp_start_pct", exp_start_pct))
	exp_gain_pct = int(result_data.get("exp_gain_pct", result_data.get("exp", exp_gain_pct)))
	numeric_value = exp_gain_pct
