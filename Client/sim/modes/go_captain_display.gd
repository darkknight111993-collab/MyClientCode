# @orig_class: CGOCaptainDisplay
# @status: done
class_name GOCaptainDisplay
extends GODisplay

var red_captain_slot: int = 0
var blue_captain_slot: int = 1


# @orig_method: 0x00748E8F CGOCaptainDisplay::CGOCaptainDisplay
func _init() -> void:
	super._init("CAPTAIN", true)
	red_captain_slot = 0
	blue_captain_slot = 1


# @orig_method: 0x00748ECA CGOCaptainDisplay::SetCaptains
func set_captains(p_red_slot: int, p_blue_slot: int) -> void:
	red_captain_slot = p_red_slot
	blue_captain_slot = p_blue_slot
	set_value(red_captain_slot, "CAPTAINS R:P%d B:P%d" % [red_captain_slot + 1, blue_captain_slot + 1])
