# @orig_class: CGOBonusStageObject
# @c_ref: game_screen_matrix.md (CGOBonusStageObject)
# @status: done
class_name GOBonusStageObject
extends GameObject

var collected: bool = false
var reward_value: int = 0


func collect() -> int:
	if collected:
		return 0
	collected = true
	set_valid(false)
	return reward_value
