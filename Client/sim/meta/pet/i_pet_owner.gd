# @orig_class: IPetOwner
# @status: done
class_name IPetOwner
extends RefCounted


# @orig_method: 0x004C6CBD IPetOwner::GetOwnerCell
func get_owner_cell() -> Vector2i:
	return Vector2i.ZERO


func get_owner_pos() -> Vector2i:
	return Vector2i.ZERO


func is_owner_alive() -> bool:
	return false


func is_owner_trapped() -> bool:
	return false


func get_owner_slot() -> int:
	return -1
