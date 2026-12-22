# @orig_class: CCloverComponent
# @status: done
class_name CloverComponent
extends GameComponent

var enabled: bool = false
var target_clovers: int = 15
var clovers_by_team: Dictionary = {}
var display: GOCloverDisplay = null


# @orig_method: 0x007AD120 CCloverComponent::CCloverComponent
func _init(p_target: int = 15) -> void:
	enabled = false
	target_clovers = maxi(p_target, 1)
	clovers_by_team = {
		GameplayEnums.ETeamColor.TEAM_RED: 0,
		GameplayEnums.ETeamColor.TEAM_BLUE: 0,
	}
	display = GOCloverDisplay.new()


# @orig_method: 0x007AD98D CCloverComponent::CollectClover
func collect_clover(team_color: int, delta: int = 1) -> int:
	enabled = true
	var cur: int = maxi(int(clovers_by_team.get(team_color, 0)) + delta, 0)
	clovers_by_team[team_color] = cur
	var r: int = int(clovers_by_team.get(GameplayEnums.ETeamColor.TEAM_RED, 0))
	var b: int = int(clovers_by_team.get(GameplayEnums.ETeamColor.TEAM_BLUE, 0))
	display.update_clovers(r, b)
	if r >= target_clovers:
		return GameplayEnums.EGameResult.RESULT_WIN
	if b >= target_clovers:
		return GameplayEnums.EGameResult.RESULT_LOSE
	return -1
