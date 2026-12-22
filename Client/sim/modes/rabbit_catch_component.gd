# @orig_class: CRabbitCatchComponent
# @status: done
class_name RabbitCatchComponent
extends GameComponent

var enabled: bool = false
var target_catches: int = 5
var rabbits: Array[GORabbit] = []
var counter: RabbitCatchCounter = null
var display: GORabbitCatchDisplay = null
var headcount: GORabbitCatchHeadcount = null


# @orig_method: 0x0077C3DA CRabbitCatchComponent::CRabbitCatchComponent
func _init(p_target: int = 5) -> void:
	enabled = false
	target_catches = maxi(p_target, 1)
	rabbits = []
	counter = RabbitCatchCounter.new()
	display = GORabbitCatchDisplay.new()
	headcount = GORabbitCatchHeadcount.new()


# @orig_method: 0x0077CE74 CRabbitCatchComponent::SpawnRabbits
func spawn_rabbits(cells: Array[Vector2i]) -> void:
	enabled = true
	rabbits.clear()
	counter = RabbitCatchCounter.new()
	for i in range(cells.size()):
		var rab: GORabbit = GORabbit.new(80 + i)
		rab.spawn_at_cell(cells[i].x, cells[i].y)
		rabbits.append(rab)
	headcount.set_remaining(rabbits.size())
	display.update_captured(0, target_catches)


func step_rabbits(bombers: Array[GOBomber]) -> int:
	if not enabled:
		return -1
	var rem: int = 0
	for rab: GORabbit in rabbits:
		if not rab.is_valid or rab.captured:
			continue
		var rc: Vector2i = rab.get_grid_cell()
		var caught_now: bool = false
		for b: GOBomber in bombers:
			if b != null and not b.is_dead and b.get_grid_cell() == rc:
				if rab.capture(b.player_slot):
					counter.increment(b.player_slot)
					caught_now = true
					break
		if not caught_now:
			rem += 1
	headcount.set_remaining(rem)
	display.update_captured(counter.total_caught, target_catches)
	if counter.get_slot_count(0) >= target_catches or rem == 0:
		return GameplayEnums.EGameResult.RESULT_WIN if counter.get_slot_count(0) > 0 else GameplayEnums.EGameResult.RESULT_DRAW
	return -1
