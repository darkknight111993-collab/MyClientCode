# @orig_class: CTutorialComponent
# @c_ref: game_screen_matrix.md (CTutorialComponent)
# @status: done
class_name TutorialComponent
extends GameComponent

var current_step: int = 0


func _init() -> void:
	super._init(10, "CTutorialComponent")
	current_step = 0
