# @orig_class: CGOCloverDisplay
# @status: done
class_name GOCloverDisplay
extends GODisplay

var red_clovers: int = 0
var blue_clovers: int = 0


# @orig_method: 0x007AF734 CGOCloverDisplay::CGOCloverDisplay
func _init() -> void:
	super._init("CLOVER", true)
	red_clovers = 0
	blue_clovers = 0


# @orig_method: 0x007AF76F CGOCloverDisplay::UpdateClovers
func update_clovers(p_red: int, p_blue: int) -> void:
	red_clovers = maxi(p_red, 0)
	blue_clovers = maxi(p_blue, 0)
	set_value(red_clovers, "CLOVER R:%d B:%d" % [red_clovers, blue_clovers])
