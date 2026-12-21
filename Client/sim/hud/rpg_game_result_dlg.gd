# @orig_class: CRPGGameResultDlg
# @c_ref: off_C3E88C, TD 0x00E31900 (game_screen_matrix.md: 3.616 B RPG result dialog singleton)
# @status: done
class_name RPGGameResultDlg
extends UIDialog

const ORIG_VTABLE_ADDR: int = 0x00C3E88C
const ORIG_RTTI_TD_ADDR: int = 0x00E31900
const ORIG_SIZE_BYTES: int = 3616

var stage_cleared: bool = false
var reward_exp: int = 0
var reward_items: Array[RPGItem] = []


# @c_ref: CRPGGameResultDlg::CRPGGameResultDlg
func _init() -> void:
	super._init()
	stage_cleared = false
	reward_exp = 0
	reward_items = []


func set_rpg_result(p_cleared: bool, p_exp: int, p_items: Array[RPGItem] = []) -> void:
	stage_cleared = p_cleared
	reward_exp = maxi(0, p_exp)
	reward_items = p_items.duplicate()
	open()
