# @orig_class: CSnowBallBonusComponent
# @status: done
class_name SnowBallBonusComponent
extends GameComponent

var enabled: bool = false
var display: GOSnowballBonusDisplay = null
var big_snow_fx: GOSnowBallBigSnowEffect = null
var fast_cast_fx: GOSnowBallFastCastEffect = null
var lucci_earned: int = 0


# @orig_method: 0x007D0449 CSnowBallBonusComponent::CSnowBallBonusComponent
func _init() -> void:
	enabled = false
	display = GOSnowballBonusDisplay.new()
	big_snow_fx = GOSnowBallBigSnowEffect.new()
	fast_cast_fx = GOSnowBallFastCastEffect.new()
	lucci_earned = 0


# @orig_method: 0x007D05AA CSnowBallBonusComponent::CollectTarget
func collect_target(x: int, y: int, lucci: int = 50, is_big: bool = false) -> void:
	enabled = true
	lucci_earned += maxi(lucci, 0)
	display.add_bonus(lucci)
	if is_big:
		big_snow_fx.play_at(x, y, 20)
	else:
		fast_cast_fx.trigger_cast(x, y, 15)
