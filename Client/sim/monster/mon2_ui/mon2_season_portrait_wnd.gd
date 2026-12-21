# @orig_class: CMon2SeasonPortraitWnd
# @c_ref: game_screen_matrix.md (CMon2SeasonPortraitWnd)
# @status: done
class_name Mon2SeasonPortraitWnd
extends UIDialog

var char_id: int = 0
var hp_ratio: float = 1.0


func bind_player(p_char_id: int, p_hp_ratio: float) -> void:
	char_id = p_char_id
	hp_ratio = clampf(p_hp_ratio, 0.0, 1.0)
