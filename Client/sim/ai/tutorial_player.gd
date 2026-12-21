# @orig_class: CTutorialPlayer
# @c_ref: game_screen_matrix.md (CTutorialPlayer)
# @status: done
class_name TutorialPlayer
extends RefCounted

var step_index: int = 0
var completed: bool = false


func advance_step() -> int:
	step_index += 1
	return step_index
