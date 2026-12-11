# @orig_class: CGORabbitCatchDisplay
# @status: done
class_name GORabbitCatchDisplay
extends GODisplay

var captured_total: int = 0


# @orig_method: 0x0077BD1C CGORabbitCatchDisplay::CGORabbitCatchDisplay
func _init() -> void:
	super._init("RABBIT CATCH", true)
	captured_total = 0


# @orig_method: 0x0077BD57 CGORabbitCatchDisplay::UpdateCaptured
func update_captured(p_captured: int, p_target: int) -> void:
	captured_total = maxi(p_captured, 0)
	set_value(captured_total, "RABBITS %d/%d" % [captured_total, maxi(p_target, 1)])
