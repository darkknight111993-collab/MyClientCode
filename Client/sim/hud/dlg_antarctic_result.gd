# @orig_class: CDlgAntarcticResult
# @c_ref: game_screen_matrix.md (CDlgAntarcticResult)
# @status: done
class_name DlgAntarcticResult
extends UIDialog

var cleared: bool = false
var reward_lucci: int = 0


func set_result(p_cleared: bool, p_lucci: int) -> void:
	cleared = p_cleared
	reward_lucci = maxi(0, p_lucci)
