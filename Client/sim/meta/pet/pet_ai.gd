# @orig_class: CPetAI
# @status: done
class_name PetAI
extends RefCounted

const CMD_IDLE: int = 0
const CMD_MOVE: int = 1
const CMD_JUMP: int = 2

var owner_proxy: IPetOwner = null
var move_speed_px: int = 4
var desired_cmd: int = CMD_IDLE
var desired_dir: int = 3
var jump_target_cell: Vector2i = Vector2i.ZERO


# @orig_method: 0x0095C229 CPetAI::CPetAI
func _init(p_owner: IPetOwner = null, p_speed_px: int = 4) -> void:
	owner_proxy = p_owner
	move_speed_px = maxi(p_speed_px, 1)
	desired_cmd = CMD_IDLE
	desired_dir = 3
	jump_target_cell = Vector2i.ZERO


# @orig_method: 0x01556629 CPetAI::Think
func think(_pet: GOPet) -> int:
	desired_cmd = CMD_IDLE
	return desired_cmd


# Plugs directly into GOPet.behavior_proxy callbacks
func get_pet_command(pet: GOPet = null) -> int:
	return think(pet)


func get_pet_move_step(_pet: GOPet = null) -> Dictionary:
	if desired_cmd != CMD_MOVE:
		return {"ok": false}
	return {"ok": true, "dir": desired_dir, "dist": move_speed_px}


func get_pet_jump_target(_pet: GOPet = null) -> Dictionary:
	if desired_cmd != CMD_JUMP:
		return {"ok": false}
	return {"ok": true, "col": jump_target_cell.x, "row": jump_target_cell.y}
