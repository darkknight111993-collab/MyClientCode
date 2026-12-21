# @orig_class: CWinningResultDlg
# @c_ref: game_screen_matrix.md (CWinningResultDlg)
# @status: done
class_name WinningResultDlg
extends UIDialog

var streak_count: int = 0
var bonus_exp: int = 0


func set_streak(p_streak: int, p_bonus_exp: int) -> void:
	streak_count = maxi(0, p_streak)
	bonus_exp = maxi(0, p_bonus_exp)
