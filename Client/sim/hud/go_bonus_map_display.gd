# @orig_class: CGOBonusMapDisplay
# @c_ref: game_screen_matrix.md (CGOBonusMapDisplay)
# @status: done
class_name GOBonusMapDisplay
extends GameObject

var bonus_score: int = 0


func set_bonus_score(score: int) -> void:
	bonus_score = maxi(0, score)
	set_valid(true)
