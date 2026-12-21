# @orig_class: CRPGGameStrategy
# @c_ref: game_screen_matrix.md (CRPGGameStrategy)
# @status: done
class_name RPGGameStrategy
extends GameStrategy

var current_stage_no: int = 1
var max_stage_no: int = 1


# @c_ref: CRPGGameStrategy::CRPGGameStrategy
func _init() -> void:
	super._init()
	strategy_name = "RPG"
	current_stage_no = 1
	max_stage_no = 1


func should_advance_stage(boss_defeated: bool) -> bool:
	return boss_defeated and current_stage_no < max_stage_no
