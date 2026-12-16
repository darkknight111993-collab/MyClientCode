# @orig_class: CAIBattleComponent
# @status: done
class_name AIBattleComponent
extends RefCounted

var enabled: bool = false
var season: int = 2
var stage_level: int = 1
var balancer: AIBattleBalancer = null
var ai_players: Array[AIBattlePlayer] = []
var total_rounds_played: int = 0
var player_wins: int = 0


# @orig_method: 0x00785845 CAIBattleComponent::CAIBattleComponent
func _init() -> void:
	enabled = false
	season = 2
	stage_level = 1
	balancer = AIBattleBalancer.new(2)
	ai_players = []
	total_rounds_played = 0
	player_wins = 0


# @orig_method: 0x00785988 CAIBattleComponent::InitBattle
func init_battle(p_stage_level: int = 1, p_season: int = 2) -> void:
	enabled = true
	season = maxi(p_season, 1)
	stage_level = clampi(p_stage_level, 1, 5)
	balancer.current_level = stage_level
	ai_players.clear()


func register_ai_player(ai_p: AIBattlePlayer, preserve_level: bool = false) -> void:
	if ai_p != null and not ai_players.has(ai_p):
		if not preserve_level:
			balancer.apply_to_player(ai_p)
		ai_players.append(ai_p)


func clear_ai_players() -> void:
	ai_players.clear()


func on_round_finished(player_won: bool) -> int:
	total_rounds_played += 1
	if player_won:
		player_wins += 1
	stage_level = balancer.adjust_after_match(player_won)
	for ai_p: AIBattlePlayer in ai_players:
		balancer.apply_to_player(ai_p)
	return stage_level
