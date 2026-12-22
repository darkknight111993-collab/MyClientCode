# @orig_class: CHiddenCatchGameStage
# @status: done
class_name HiddenCatchGameStage
extends GameStage

var hidden_target_count: int = 0
var found_target_count: int = 0
var hint_remaining: int = 3
var team_scores: Dictionary = {}
var loading_complete: bool = false


# @orig_method: 0x0047C726 CHiddenCatchGameStage::CHiddenCatchGameStage
func _init(clock_source: Callable = Callable()) -> void:
	super._init(clock_source)
	stage_id = StageEnums.EStageId.STAGE_HIDDEN_CATCH_GAME
	game_mode = GameplayEnums.EGameMode.MODE_HIDDEN_CATCH
	hidden_target_count = 0
	found_target_count = 0
	hint_remaining = 3
	team_scores = {}
	loading_complete = false


# @orig_method: 0x00576D62 CHiddenCatchGameStage::ResolveBomberType (vtable+632)
func resolve_bomber_type(
	_map_theme_id: int = -1,
	_map_sub_type: int = 0,
	_is_ai_flag: bool = false,
	_ai_sub_mode: int = 0
) -> int:
	return BomberFactory.resolve_hidden_catch_bomber_type()


# @orig_method: 0x0047C93A CHiddenCatchGameStage::~CHiddenCatchGameStage
func on_leave() -> void:
	team_scores.clear()
	loading_complete = false
	super.on_leave()


func configure_round(p_targets: int, p_hints: int = 3) -> void:
	hidden_target_count = maxi(p_targets, 0)
	found_target_count = 0
	hint_remaining = maxi(p_hints, 0)


func record_find(player_id: int, points: int = 100) -> bool:
	if found_target_count >= hidden_target_count:
		return false
	found_target_count += 1
	team_scores[player_id] = int(team_scores.get(player_id, 0)) + points
	if found_target_count >= hidden_target_count:
		finish_match(GameplayEnums.EGameResult.RESULT_WIN)
	return true
