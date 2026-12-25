# @orig_class: CRPGGameStrategy
# @c_ref: ca_part1.c:830312-830324 (code_0408.c: sub_7EBA6D ctor)
# @status: partial
class_name RPGGameStrategy
extends GameStrategy

var strategy_name: String = "RPG"
var c_field_357: int = 0 # this[357] = 0 in sub_7EBA6D
var avatar: GOAvatar = null # this+358 embedded CGOAvatar (sub_58EC45)
var c_field_680: int = 0 # this[680] = 0 in sub_7EBA6D

# TODO_VERIFY: local stage-progression helper fields (not initialized in sub_7EBA6D).
var current_stage_no: int = 1
var max_stage_no: int = 1


# @orig_method: 0x007EBA6D CRPGGameStrategy::CRPGGameStrategy
# @c_ref: ca_part1.c:830312-830324 (sub_7EBA6D)
func _init() -> void:
	super._init()
	strategy_name = "RPG"
	c_field_357 = 0
	avatar = GOAvatar.new()
	c_field_680 = 0
	current_stage_no = 1
	max_stage_no = 1


func dispose() -> void:
	avatar = null
	super.dispose()


# @orig_method: 0x007EBB75 CRPGGameStrategy::StepStrategy
# @c_ref: ca_part1.c:830346-830356 (sub_7EBB75 -> avatar+84)
func step_strategy() -> void:
	if avatar != null and avatar.has_method("step"):
		avatar.call("step")


# TODO_VERIFY: server-authoritative stage advance check (local helper only).
func should_advance_stage(boss_defeated: bool) -> bool:
	return boss_defeated and current_stage_no < max_stage_no
