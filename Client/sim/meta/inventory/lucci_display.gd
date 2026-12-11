# @orig_class: CLucciDisplay
# @status: done
class_name LucciDisplay
extends GODisplay

var displayed_lucci: int = 0
var target_lucci: int = 0


# @orig_method: 0x00905F79 CLucciDisplay::CLucciDisplay
func _init() -> void:
	super._init("LUCCI", true)
	displayed_lucci = 0
	target_lucci = 0


# @orig_method: 0x01500379 CLucciDisplay::SetLucci
func set_lucci(amount: int, instant: bool = false) -> void:
	target_lucci = maxi(amount, 0)
	if instant:
		displayed_lucci = target_lucci
	set_value(displayed_lucci, "%d LUCCI" % displayed_lucci)


func step_roll(step_rate: int = 50) -> void:
	if displayed_lucci == target_lucci:
		return
	var diff: int = target_lucci - displayed_lucci
	var delta: int = clampi(diff, -maxi(step_rate, 1), maxi(step_rate, 1))
	displayed_lucci += delta
	set_value(displayed_lucci, "%d LUCCI" % displayed_lucci)
