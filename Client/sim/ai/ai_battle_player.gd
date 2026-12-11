# @orig_class: CAIBattlePlayer
# @status: done
class_name AIBattlePlayer
extends AIPlayer

var ai_season: int = 2
var ai_tier: int = 1
var npc_id: int = 0
var kills: int = 0
var deaths: int = 0
var win_streak: int = 0
var provocation_cooldown: int = 0


# @orig_method: 0x00786095 CAIBattlePlayer::CAIBattlePlayer
func _init(p_slot: int = -1, p_bomber: GOBomber = null, p_grid: TileGrid = null, p_level: int = 2) -> void:
	super._init(p_slot, p_bomber, p_grid, p_level)
	ai_season = 2
	ai_tier = clampi(p_level, 1, 5)
	npc_id = 0
	kills = 0
	deaths = 0
	win_streak = 0
	provocation_cooldown = 0


func set_difficulty_tier(p_tier: int) -> void:
	ai_tier = clampi(p_tier, 1, 5)
	ability.configure_for_level(ai_tier)
	if brain != null:
		brain._rebuild_evaluators()


# @orig_method: 0x00786401 CAIBattlePlayer::OnKillEnemy
func on_kill_enemy() -> void:
	kills += 1
	if provocation_cooldown <= 0 and brain != null and not is_cell_threatened(get_cell()):
		brain.add_goal_if_not_present(AIGoalProvocation.new(self, 1))
		provocation_cooldown = 90


func on_died() -> void:
	deaths += 1
	win_streak = 0


func step_battle_timers() -> void:
	if provocation_cooldown > 0:
		provocation_cooldown -= 1
