# @orig_class: CGOMissionGlyph
# @status: done
class_name GOMissionGlyph
extends GODisplay

var mission_cleared: bool = false


# @orig_method: 0x005800FE CGOMissionGlyph::CGOMissionGlyph
func _init() -> void:
	super._init("MISSION", false)
	mission_cleared = false


func show_mission_result(cleared: bool, ttl_ticks: int = 45) -> void:
	mission_cleared = cleared
	display_ttl = maxi(ttl_ticks, 1)
	set_value(1 if cleared else 0, "MISSION CLEAR" if cleared else "MISSION FAIL")
	set_valid(true)
