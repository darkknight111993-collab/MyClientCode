# @orig_class: CGOElecDisplay
# @c_ref: bomber_tree_matrix.md (CGOBomber+6868, sub_5A700B layer 9)
# @status: done
class_name GOElecDisplay
extends GameObject

var active: bool = false
var remaining_ms: int = 0
var blink_phase: int = 0


# @c_ref: CGOElecDisplay::CGOElecDisplay
func _init() -> void:
	super._init()
	active = false
	remaining_ms = 0
	blink_phase = 0


# @c_ref: CGOElecDisplay::Trigger
func trigger(duration_ms: int = 2000) -> void:
	active = true
	remaining_ms = maxi(0, duration_ms)
	blink_phase = 0
	set_valid(true)


# @c_ref: CGOElecDisplay::Update
func update(delta_ms: int) -> bool:
	if not active:
		return false
	remaining_ms -= maxi(0, delta_ms)
	blink_phase = (blink_phase + 1) % 4
	if remaining_ms <= 0:
		stop()
		return false
	return true


func stop() -> void:
	active = false
	remaining_ms = 0
	set_valid(false)
