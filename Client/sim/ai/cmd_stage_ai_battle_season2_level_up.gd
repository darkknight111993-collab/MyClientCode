# @orig_class: CCmdStageAIBattleSeason2LevelUp
# @status: done
class_name CmdStageAIBattleSeason2LevelUp
extends RefCounted

var prev_level: int = 1
var next_level: int = 2
var bonus_lucci: int = 0
var executed: bool = false


# @orig_method: 0x00931CB8 CCmdStageAIBattleSeason2LevelUp::CCmdStageAIBattleSeason2LevelUp
func _init(p_prev_level: int = 1, p_next_level: int = 2) -> void:
	prev_level = clampi(p_prev_level, 1, 5)
	next_level = clampi(p_next_level, 1, 5)
	bonus_lucci = 0
	executed = false


# @orig_method: 0x00936038 CCmdStageAIBattleSeason2LevelUp::Execute
func execute(component: AIBattleComponent, display: GOAIBattleDisplay = null) -> bool:
	if component == null:
		return false
	if next_level <= prev_level:
		return false
	component.stage_level = next_level
	if component.balancer != null:
		component.balancer.current_level = next_level
		for ai_p: AIBattlePlayer in component.ai_players:
			component.balancer.apply_to_player(ai_p)
	bonus_lucci = next_level * 100
	if display != null:
		display.show_stage_banner(next_level, 75)
	executed = true
	return true
