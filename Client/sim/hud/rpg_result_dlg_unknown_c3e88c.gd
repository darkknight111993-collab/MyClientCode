# @orig_class: RPGResultDlgUnknownC3E88C
# @c_ref: off_C3E88C (game_screen_matrix.md: 3.616 B RPG result dialog singleton, Unknown RTTI)
# @status: done
class_name RPGResultDlgUnknownC3E88C
extends UIDialog

const UNKNOWN_RTTI_OFF_C3E88C: String = "UNKNOWN_RTTI_OFF_C3E88C_3616B"

var stage_cleared: bool = false
var reward_exp: int = 0
var reward_items: Array[RPGItem] = []


func set_rpg_result(p_cleared: bool, p_exp: int, p_items: Array[RPGItem] = []) -> void:
	stage_cleared = p_cleared
	reward_exp = maxi(0, p_exp)
	reward_items = p_items.duplicate()
	open()
