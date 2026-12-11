# @orig_class: CHiddenCatchBomb
# @status: done
class_name HiddenCatchBomb
extends GOGameBomb

var active_in_slot: bool = false
var side_index: int = 0


# @orig_method: 0x0043E876 CHiddenCatchBomb::CHiddenCatchBomb
func _init() -> void:
	super._init()
	active_in_slot = false
	side_index = 0


func set_active_slot(active: bool) -> void:
	active_in_slot = active


# @orig_method: 0x0043E845 CHiddenCatchBomb::IsActiveSlot
func is_active_slot() -> bool:
	return active_in_slot


# @orig_method: 0x0043E85C CHiddenCatchBomb::GetSideIndex
func get_side_index() -> int:
	return side_index


# @orig_method: 0x0043E829 CHiddenCatchBomb::StepAnim
func step_anim() -> int:
	return super.step_anim()
