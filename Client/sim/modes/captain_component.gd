# @orig_class: CCaptainComponent
# @status: done
class_name CaptainComponent
extends GameComponent

var enabled: bool = false
var red_captain_slot: int = 0
var blue_captain_slot: int = 1
var display: GOCaptainDisplay = null


# @orig_method: 0x00748885 CCaptainComponent::CCaptainComponent
func _init() -> void:
	enabled = false
	red_captain_slot = 0
	blue_captain_slot = 1
	display = GOCaptainDisplay.new()


# @orig_method: 0x007488BD CCaptainComponent::AssignCaptains
func assign_captains(p_red: int, p_blue: int) -> void:
	enabled = true
	red_captain_slot = p_red
	blue_captain_slot = p_blue
	display.set_captains(red_captain_slot, blue_captain_slot)


func evaluate_captains(bombers: Array[GOBomber]) -> int:
	if not enabled:
		return -1
	var red_alive: bool = red_captain_slot >= 0 and red_captain_slot < bombers.size() and not bombers[red_captain_slot].is_dead
	var blue_alive: bool = blue_captain_slot >= 0 and blue_captain_slot < bombers.size() and not bombers[blue_captain_slot].is_dead
	if not red_alive and not blue_alive:
		return GameplayEnums.EGameResult.RESULT_DRAW
	if not red_alive:
		return GameplayEnums.EGameResult.RESULT_LOSE
	if not blue_alive:
		return GameplayEnums.EGameResult.RESULT_WIN
	return -1
