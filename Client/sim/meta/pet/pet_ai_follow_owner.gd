# @orig_class: CPetAIFollowOwner
# @status: done
class_name PetAIFollowOwner
extends PetAI

var max_follow_dist_tiles: int = 4


# @orig_method: 0x0095C89E CPetAIFollowOwner::Think
func _init(p_owner: IPetOwner = null, p_speed_px: int = 4) -> void:
	super._init(p_owner, p_speed_px)
	max_follow_dist_tiles = 4


func think(pet: GOPet) -> int:
	if pet == null or owner_proxy == null or not owner_proxy.is_owner_alive():
		desired_cmd = CMD_IDLE
		return desired_cmd
	var owner_cell: Vector2i = owner_proxy.get_owner_cell()
	var pet_cell: Vector2i = TileGrid.pixel_to_grid(pet.pos_x, pet.pos_y)
	var dx: int = owner_cell.x - pet_cell.x
	var dy: int = owner_cell.y - pet_cell.y
	var manhattan: int = absi(dx) + absi(dy)
	if manhattan <= 1:
		desired_cmd = CMD_IDLE
		return desired_cmd
	if manhattan > max_follow_dist_tiles:
		desired_cmd = CMD_JUMP
		jump_target_cell = owner_cell
		return desired_cmd
	desired_cmd = CMD_MOVE
	if absi(dx) >= absi(dy):
		desired_dir = 2 if dx > 0 else 0
	else:
		desired_dir = 3 if dy > 0 else 1
	return desired_cmd
