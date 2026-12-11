# @orig_class: CGODailyQuestButton
# @status: done
class_name GODailyQuestButton
extends GameObject

var alert_active: bool = false
var pulse_tick: int = 0


# @orig_method: 0x0044EC18 CGODailyQuestButton::CGODailyQuestButton
func _init() -> void:
	alert_active = false
	pulse_tick = 0
	set_valid(true)


func set_alert(enabled: bool) -> void:
	alert_active = enabled
	if enabled:
		pulse_tick += 1
