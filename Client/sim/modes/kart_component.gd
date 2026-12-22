# @orig_class: CKartComponent
# @status: done
class_name KartComponent
extends GameComponent

var enabled: bool = false
var total_laps: int = 3
var laps_by_slot: Dictionary = {}
var display: GOKartDisplay = null


# @orig_method: 0x0074ABEF CKartComponent::CKartComponent
func _init(p_total_laps: int = 3) -> void:
	enabled = false
	total_laps = maxi(p_total_laps, 1)
	laps_by_slot = {}
	display = GOKartDisplay.new()


# @orig_method: 0x0074B358 CKartComponent::CompleteLap
func complete_lap(slot: int) -> int:
	enabled = true
	var lap: int = int(laps_by_slot.get(slot, 0)) + 1
	laps_by_slot[slot] = lap
	if slot == 0:
		display.update_lap(mini(lap + 1, total_laps), total_laps)
	if lap >= total_laps:
		return GameplayEnums.EGameResult.RESULT_WIN if slot == 0 else GameplayEnums.EGameResult.RESULT_LOSE
	return -1
