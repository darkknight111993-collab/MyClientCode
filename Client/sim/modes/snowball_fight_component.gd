# @orig_class: CSnowBallFightComponent
# @status: done
class_name SnowBallFightComponent
extends GameComponent

var enabled: bool = false
var target_score: int = 10
var red_score: int = 0
var blue_score: int = 0
var display: GOSnowballFightDisplay = null
var snow_effects: Array[GOSnowBallCollisionEffect] = []


# @orig_method: 0x007D1994 CSnowBallFightComponent::CSnowBallFightComponent
func _init(p_target_score: int = 10) -> void:
	enabled = false
	target_score = maxi(p_target_score, 1)
	red_score = 0
	blue_score = 0
	display = GOSnowballFightDisplay.new()
	snow_effects = []


# @orig_method: 0x007D1217 CSnowBallFightComponent::RecordHit
func record_hit(team_color: int, hit_x: int = 0, hit_y: int = 0, points: int = 1) -> int:
	if team_color == GameplayEnums.ETeamColor.TEAM_RED:
		red_score += maxi(points, 1)
	else:
		blue_score += maxi(points, 1)
	display.update_scores(red_score, blue_score)
	var fx: GOSnowBallCollisionEffect = GOSnowBallCollisionEffect.new()
	fx.burst_at(hit_x, hit_y, 12)
	snow_effects.append(fx)
	if red_score >= target_score:
		return GameplayEnums.EGameResult.RESULT_WIN
	if blue_score >= target_score:
		return GameplayEnums.EGameResult.RESULT_LOSE
	return -1


func step_effects() -> void:
	var kept: Array[GOSnowBallCollisionEffect] = []
	for fx: GOSnowBallCollisionEffect in snow_effects:
		if fx.step_effect():
			kept.append(fx)
	snow_effects = kept
