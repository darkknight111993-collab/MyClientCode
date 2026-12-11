# @orig_class: CTakeCareOfEventWidgetForPrepareStage
# @status: done
class_name TakeCareOfEventWidgetForPrepareStage
extends RefCounted

var event_id: int = 0
var care_points: int = 0
var reward_claimed: bool = false
var is_valid_event: bool = true
var button_enabled: bool = true


# @orig_method: 0x00677B13 CTakeCareOfEventWidgetForPrepareStage::CTakeCareOfEventWidgetForPrepareStage
func _init() -> void:
	event_id = 0
	care_points = 0
	reward_claimed = false
	is_valid_event = true
	button_enabled = true


# @orig_method: 0x00677B83 CTakeCareOfEventWidgetForPrepareStage::~CTakeCareOfEventWidgetForPrepareStage
func dispose() -> void:
	is_valid_event = false
	button_enabled = false


func claim_reward(required_points: int = 100) -> bool:
	if not is_valid_event or reward_claimed or care_points < required_points:
		return false
	reward_claimed = true
	return true
