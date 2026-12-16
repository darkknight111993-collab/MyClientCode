# @orig_class: CHiddenCatchPrepareStage
# @status: done
class_name HiddenCatchPrepareStage
extends SlotStage

var selected_theme_id: int = MapEnums.EMapTheme.THEME_RANDOM
var game_mode: int = GameplayEnums.EGameMode.MODE_HIDDEN_CATCH
var difficulty_level: int = 1
var event_counter_value: int = 0
var ready_to_launch: bool = false


# @orig_method: 0x004784F3 CHiddenCatchPrepareStage::CHiddenCatchPrepareStage
func _init(p_stage_id: int = StageEnums.EStageId.STAGE_HIDDEN_CATCH_PREPARE) -> void:
	super._init(p_stage_id, DEFAULT_SLOT_COUNT)
	selected_theme_id = MapEnums.EMapTheme.THEME_RANDOM
	game_mode = GameplayEnums.EGameMode.MODE_HIDDEN_CATCH
	difficulty_level = 1
	event_counter_value = 0
	ready_to_launch = false


func get_bgm_name() -> String:
	return "Mp3/hiddencatch_prepare"


# @orig_method: 0x00477BCA CHiddenCatchPrepareStage::~CHiddenCatchPrepareStage
func on_leave() -> void:
	ready_to_launch = false
	super.on_leave()


func launch_hidden_catch() -> void:
	ready_to_launch = true
	request_transition(StageEnums.EStageId.STAGE_HIDDEN_CATCH_GAME)
