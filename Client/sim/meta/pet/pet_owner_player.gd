# @orig_class: CPetOwnerPlayer
# @status: done
class_name PetOwnerPlayer
extends IPetOwner

var bomber: GOBomber = null


# @orig_method: 0x004C6E8C CPetOwnerPlayer::CPetOwnerPlayer
func _init(p_bomber: GOBomber = null) -> void:
	bomber = p_bomber


func get_owner_cell() -> Vector2i:
	if bomber == null:
		return Vector2i.ZERO
	return bomber.get_grid_cell()


func get_owner_pos() -> Vector2i:
	if bomber == null:
		return Vector2i.ZERO
	return Vector2i(bomber.pos_x, bomber.pos_y)


func is_owner_alive() -> bool:
	return bomber != null and bomber.is_valid and not bomber.is_dead


func is_owner_trapped() -> bool:
	return bomber != null and bomber.is_trapped and not bomber.is_dead


func get_owner_slot() -> int:
	return bomber.player_slot if bomber != null else -1
