# @orig_class: CGOSnowballBonusDisplay
# @status: done
class_name GOSnowballBonusDisplay
extends GODisplay

var bonus_collected: int = 0


# @orig_method: 0x007D0655 CGOSnowballBonusDisplay::CGOSnowballBonusDisplay
func _init() -> void:
	super._init("SNOW BONUS", true)
	bonus_collected = 0


# @orig_method: 0x007D0690 CGOSnowballBonusDisplay::AddBonus
func add_bonus(points: int) -> void:
	bonus_collected += maxi(points, 0)
	set_value(bonus_collected, "BONUS:%d" % bonus_collected)
