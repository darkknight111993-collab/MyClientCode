# @orig_class: CHiddenCatchSingleComponent
# @c_ref: game_screen_matrix.md (CHiddenCatchSingleComponent)
# @status: done
class_name HiddenCatchSingleComponent
extends GameComponent

var remaining_targets: int = 0


func _init() -> void:
	super._init(14, "CHiddenCatchSingleComponent")
	remaining_targets = 0
