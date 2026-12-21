# @orig_class: COlympicLifeUI
# @c_ref: game_screen_matrix.md (COlympicLifeUI)
# @status: done
class_name OlympicLifeUI
extends RefCounted

var lives: int = 3
var max_lives: int = 3


func set_lives(p_lives: int, p_max: int = 3) -> void:
	max_lives = maxi(1, p_max)
	lives = clampi(p_lives, 0, max_lives)
