# @orig_class: CMon2OtherExpComponentUI
# @c_ref: ca_part1.c:sub_524FA6 (L242213-242277, case 21)
# @status: partial
class_name Mon2OtherExpComponentUI
extends IMon2ResultUI

const MAX_LEVEL_SENTINEL: int = 1000 # L242267: v80[4] = 1000

var level: int = MAX_LEVEL_SENTINEL # this[4] (1000 at max level)
var exp_start_pct: int = 0          # this[5]
var exp_gain: float = 0.0           # this[6] (float in normal branch)
var reserved_zero: int = 0          # this[7]


# @orig_method: 0x00524FA6 CMonSeason2ResultDlg::BuildComponent (case 21: CMon2OtherExpComponentUI)
func _init(p_level: int = MAX_LEVEL_SENTINEL, p_exp_start: int = 0, p_exp_gain: float = 0.0) -> void:
	super._init("other_exp")
	level = p_level
	exp_start_pct = p_exp_start
	exp_gain = p_exp_gain
	reserved_zero = 0


func update_from_result(result_data: Dictionary) -> void:
	level = int(result_data.get("other_level", level))
	exp_start_pct = int(result_data.get("other_exp_start_pct", exp_start_pct))
	exp_gain = float(result_data.get("other_exp_gain", exp_gain))
	numeric_value = int(exp_gain)
