# @orig_class: CGOKartDisplay
# @status: done
class_name GOKartDisplay
extends GODisplay

var current_lap: int = 1
var total_laps: int = 3


# @orig_method: 0x0074B504 CGOKartDisplay::CGOKartDisplay
func _init() -> void:
	super._init("KART", true)
	current_lap = 1
	total_laps = 3


# @orig_method: 0x0074B53F CGOKartDisplay::UpdateLap
func update_lap(lap: int, total: int = 3) -> void:
	total_laps = maxi(total, 1)
	current_lap = clampi(lap, 1, total_laps)
	set_value(current_lap, "LAP %d/%d" % [current_lap, total_laps])
