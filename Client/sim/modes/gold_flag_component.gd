# @orig_class: CGoldFlagComponent
# @status: done
class_name GoldFlagComponent
extends GameComponent

var enabled: bool = false
var flag_cell: Vector2i = Vector2i(7, 6)
var holder_slot: int = -1
var hold_ticks_by_slot: Dictionary = {}
var target_hold_ticks: int = 300
var display: GOGoldFlagDisplay = null


# @orig_method: 0x007AC40B CGoldFlagComponent::CGoldFlagComponent
func _init(p_target_ticks: int = 300) -> void:
	enabled = false
	flag_cell = Vector2i(7, 6)
	holder_slot = -1
	hold_ticks_by_slot = {}
	target_hold_ticks = maxi(p_target_ticks, 10)
	display = GOGoldFlagDisplay.new()


# @orig_method: 0x007AC92F CGoldFlagComponent::InitFlag
func init_flag(p_cell: Vector2i) -> void:
	enabled = true
	flag_cell = p_cell
	holder_slot = -1
	hold_ticks_by_slot.clear()
	display.update_flag(-1, 0)


func step_flag(bombers: Array[GOBomber]) -> int:
	if not enabled:
		return -1
	if holder_slot >= 0:
		if holder_slot >= bombers.size() or bombers[holder_slot].is_dead or bombers[holder_slot].is_trapped:
			if holder_slot < bombers.size():
				flag_cell = bombers[holder_slot].get_grid_cell()
			holder_slot = -1
	if holder_slot < 0:
		for b: GOBomber in bombers:
			if b != null and not b.is_dead and not b.is_trapped and b.get_grid_cell() == flag_cell:
				holder_slot = b.player_slot
				break
	if holder_slot >= 0:
		var ticks: int = int(hold_ticks_by_slot.get(holder_slot, 0)) + 1
		hold_ticks_by_slot[holder_slot] = ticks
		display.update_flag(holder_slot, ticks)
		if ticks >= target_hold_ticks:
			return GameplayEnums.EGameResult.RESULT_WIN if holder_slot == 0 else GameplayEnums.EGameResult.RESULT_LOSE
	else:
		display.update_flag(-1, 0)
	return -1
