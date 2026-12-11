# @orig_class: CPrepareStrategyAIBattle
# @status: done
class_name PrepareStrategyAIBattle
extends RefCounted

var bot_count: int = 3
var stage_level: int = 2
var npc_selector: AIBattleNpcSelector = null
var map_strategy: MapSelectAIBattleStrategy = null


# @orig_method: 0x006D2AF4 CPrepareStrategyAIBattle::CPrepareStrategyAIBattle
func _init(p_seed: int = 42) -> void:
	bot_count = 3
	stage_level = 2
	npc_selector = AIBattleNpcSelector.new(p_seed)
	map_strategy = MapSelectAIBattleStrategy.new()


# @orig_method: 0x006D2C1D CPrepareStrategyAIBattle::Prepare
func prepare(player_char_id: int, requested_map: String = "", requested_tier: int = 2, requested_bots: int = 3) -> Dictionary:
	stage_level = clampi(requested_tier, 1, 5)
	bot_count = clampi(requested_bots, 1, 7)
	var chosen_map: String = map_strategy.select_map(requested_map, stage_level)
	var npcs: Array[Dictionary] = npc_selector.select_npcs(bot_count, stage_level, player_char_id)
	return {
		"game_mode": GameplayEnums.EGameMode.MODE_AI_BATTLE,
		"map_name": chosen_map,
		"tier": stage_level,
		"bot_count": npcs.size(),
		"npcs": npcs,
	}
