# @orig_class: CHiddenCatchNormalComponent
# @c_ref: game_screen_matrix.md (CHiddenCatchNormalComponent)
# @status: done
class_name HiddenCatchNormalComponent
extends GameComponent

var found_count: int = 0


func _init() -> void:
	super._init(13, "CHiddenCatchNormalComponent")
	found_count = 0
