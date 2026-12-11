# @orig_class: CPetAIRoaming
# @status: done
class_name PetAIRoaming
extends PetAI

var roam_ticks_left: int = 0
var rng_state: int = 4242


# @orig_method: 0x0095C3E5 CPetAIRoaming::CPetAIRoaming
func _init(p_owner: IPetOwner = null, p_speed_px: int = 3) -> void:
	super._init(p_owner, p_speed_px)
	roam_ticks_left = 0
	rng_state = 4242


func _next_dir() -> int:
	rng_state = (rng_state * 1103515245 + 12345) & 0x7FFFFFFF
	return rng_state % 4


# @orig_method: 0x015567E5 CPetAIRoaming::Think
func think(pet: GOPet) -> int:
	if pet == null:
		desired_cmd = CMD_IDLE
		return desired_cmd
	if roam_ticks_left <= 0:
		desired_dir = _next_dir()
		roam_ticks_left = 20
	else:
		roam_ticks_left -= 1
	desired_cmd = CMD_MOVE
	return desired_cmd
