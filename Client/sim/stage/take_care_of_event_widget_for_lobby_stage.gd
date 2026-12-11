# @orig_class: CTakeCareOfEventWidgetForLobbyStage
# @status: done
class_name TakeCareOfEventWidgetForLobbyStage
extends RefCounted

var event_id: int = 0
var gauge_value: int = 0
var is_valid_event: bool = true
var reward_ready: bool = false


# @orig_method: 0x006777E7 CTakeCareOfEventWidgetForLobbyStage::CTakeCareOfEventWidgetForLobbyStage
func _init() -> void:
	event_id = 0
	gauge_value = 0
	is_valid_event = true
	reward_ready = false


# @orig_method: 0x00677837 CTakeCareOfEventWidgetForLobbyStage::~CTakeCareOfEventWidgetForLobbyStage
func dispose() -> void:
	is_valid_event = false
	reward_ready = false


func on_valid_changed(valid: bool) -> void:
	is_valid_event = valid


func add_care_progress(amount: int, threshold: int = 100) -> bool:
	if not is_valid_event or amount <= 0:
		return false
	gauge_value = mini(gauge_value + amount, threshold)
	reward_ready = gauge_value >= threshold
	return reward_ready
