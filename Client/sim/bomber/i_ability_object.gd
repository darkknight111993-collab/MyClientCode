# @orig_class: IAbilityObject
# @c_ref: bomber_tree_matrix.md (CGOBomber MI +IAbilityObject @ +1532)
# @status: done
class_name IAbilityObject
extends RefCounted

# Interface representing bomber stat & ability providers (bomb count, flame power, speed).
const UNKNOWN_VTABLE_MI_OFF_C349EC: String = "UNKNOWN_MI_VTABLE_OFF_C349EC"


# @c_ref: IAbilityObject::GetBombCount
func get_ability_bomb_count() -> int:
	return 1


# @c_ref: IAbilityObject::GetWaterLength
func get_ability_water_length() -> int:
	return 1


# @c_ref: IAbilityObject::GetSpeed
func get_ability_speed() -> int:
	return 1
