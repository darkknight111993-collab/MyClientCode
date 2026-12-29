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


# Note: 0x00786095 in ca.exe.c:737891 is ~CAIBattlePlayer (dtor), not ctor.
func _init(p_slot: int = -1, p_bomber: GOBomber = null, p_grid: TileGrid = null, p_level: int = 2) -> void:
	super._init(p_slot, p_bomber, p_grid, p_level)
	ai_season = 2
	ai_tier = clampi(p_level, 1, 5)
	npc_id = 0
	kills = 0
	deaths = 0
	win_streak = 0
	provocation_cooldown = 0
	set_difficulty_tier(ai_tier)


func set_difficulty_tier(p_tier: int) -> void:
	ai_tier = clampi(p_tier, 1, 5)
	smart_tier = ai_tier
	ability.configure_for_ui_tier(ai_tier)
	_apply_event_npc_abilities()
	if brain != null:
		brain._rebuild_evaluators()
		brain.move_aside_wait_limit = AIGoalThink.calc_move_aside_wait_limit(ability.ai_level)


func set_ai_level_c(cpp_level: int) -> void:
	var clamped_c: int = clampi(cpp_level, 0, 6)
	ai_tier = clampi(clamped_c + 1, 1, 5)
	smart_tier = ai_tier
	ability.configure_for_level(clamped_c)
	_apply_event_npc_abilities()
	if brain != null:
		brain._rebuild_evaluators()
		brain.move_aside_wait_limit = AIGoalThink.calc_move_aside_wait_limit(ability.ai_level)


func bind_npc_profile(p_npc_id: int, p_season: int = 2) -> void:
	npc_id = p_npc_id
	ai_season = maxi(p_season, 1)
	_apply_event_npc_abilities()


func _apply_event_npc_abilities() -> void:
	if ability != null and (
		AIBattleUtil.is_special_entrance_event_npc(npc_id)
		or AIBattleUtil.is_season2_stalker_or_santa(npc_id)
	):
		ability.add_event_npc_provocation()


# @orig_method: 0x00786401 CAIBattlePlayer::OnKillEnemy
func on_kill_enemy() -> void:
	kills += 1
	if provocation_cooldown <= 0 and brain != null and not is_bomber_in_danger():
		brain.add_goal_if_not_present(AIGoalProvocation.new(self, 1))
		provocation_cooldown = 90


func on_died() -> void:
	deaths += 1
	win_streak = 0


func step_battle_timers() -> void:
	if provocation_cooldown > 0:
		provocation_cooldown -= 1
