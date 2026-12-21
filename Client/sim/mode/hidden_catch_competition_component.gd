# @orig_class: CHiddenCatchCompetitionComponent
# @c_ref: game_screen_matrix.md (CHiddenCatchCompetitionComponent)
# @status: done
class_name HiddenCatchCompetitionComponent
extends GameComponent

var score_by_slot: Dictionary = {}


func _init() -> void:
	super._init(12, "CHiddenCatchCompetitionComponent")
	score_by_slot = {}
