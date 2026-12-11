# @orig_class: CHiddenCatchSinglePrepareStage
# @status: done
class_name HiddenCatchSinglePrepareStage
extends HiddenCatchPrepareStage

var single_stage_index: int = 0
var unlocked_stages: Array[int] = [0]
var map_view_zoom: float = 1.0


# @orig_method: 0x004B320A CHiddenCatchSinglePrepareStage::CHiddenCatchSinglePrepareStage
func _init() -> void:
	super._init(StageEnums.EStageId.STAGE_HIDDEN_CATCH_SINGLE_PREPARE)
	game_mode = GameplayEnums.EGameMode.MODE_HIDDEN_CATCH_SINGLE
	single_stage_index = 0
	unlocked_stages = [0]
	map_view_zoom = 1.0


# @orig_method: 0x004B33BB CHiddenCatchSinglePrepareStage::~CHiddenCatchSinglePrepareStage
func on_leave() -> void:
	super.on_leave()


func select_single_stage(stage_idx: int) -> bool:
	if not unlocked_stages.has(stage_idx):
		return false
	single_stage_index = stage_idx
	return true


func unlock_stage(stage_idx: int) -> void:
	if stage_idx >= 0 and not unlocked_stages.has(stage_idx):
		unlocked_stages.append(stage_idx)
