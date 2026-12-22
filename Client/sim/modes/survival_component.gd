# @orig_class: CSurvivalComponent
# @status: done
class_name SurvivalComponent
extends GameComponent

var enabled: bool = false
var display: GOSurvivalDisplay = null
var headcount: GOSurvivalHeadcount = null
var elimination_order: Array[int] = []


# @orig_method: 0x0074BAEC CSurvivalComponent::CSurvivalComponent
func _init() -> void:
	enabled = false
	display = GOSurvivalDisplay.new()
	headcount = GOSurvivalHeadcount.new()
	elimination_order = []


# @orig_method: 0x0074C35C CSurvivalComponent::UpdateSurvival
func update_survival(bombers: Array[GOBomber]) -> int:
	enabled = true
	var alive: int = 0
	var last_alive_slot: int = -1
	for b: GOBomber in bombers:
		if b == null:
			continue
		if b.is_dead:
			if not elimination_order.has(b.player_slot):
				elimination_order.append(b.player_slot)
		else:
			alive += 1
			last_alive_slot = b.player_slot
	headcount.set_headcount(alive, bombers.size())
	display.update_rank(maxi(alive, 1))
	if alive <= 1:
		if last_alive_slot == 0:
			return GameplayEnums.EGameResult.RESULT_WIN
		return GameplayEnums.EGameResult.RESULT_DRAW if alive == 0 else GameplayEnums.EGameResult.RESULT_LOSE
	return -1
