# @orig_class: CGOSnowballFightDisplay
# @status: done
class_name GOSnowballFightDisplay
extends GODisplay

var red_score: int = 0
var blue_score: int = 0


# @orig_method: 0x007D0840 CGOSnowballFightDisplay::CGOSnowballFightDisplay
func _init() -> void:
	super._init("SNOWBALL FIGHT", true)
	red_score = 0
	blue_score = 0


# @orig_method: 0x007D087B CGOSnowballFightDisplay::UpdateScores
func update_scores(p_red: int, p_blue: int) -> void:
	red_score = maxi(p_red, 0)
	blue_score = maxi(p_blue, 0)
	set_value(red_score, "SNOW RED:%d BLUE:%d" % [red_score, blue_score])
