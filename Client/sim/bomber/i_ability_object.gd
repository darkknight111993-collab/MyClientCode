# @orig_class: IAbilityObject
# @c_ref: bomber_tree_matrix.md §4.2 (CGOBomber MI vtables resolved via MSVC RTTI)
# @status: done
class_name IAbilityObject
extends RefCounted

# Resolved CGOBomber / CGOGameBomber MI vtable offsets from ca_unpacked.exe (bomber_tree_matrix.md §4.2)
const MI_VTABLE_CGOBOMBER_ADDR: int = 0x00C349EC              # CGOBomber @ +0
const MI_VTABLE_IEFFECT_REGISTER_ADDR: int = 0x00C349E0       # IEffectRegister @ +8
const MI_VTABLE_CBOMB_OWNER_ADDR: int = 0x00C349C4            # CBombOwner @ +1288
const MI_VTABLE_IAI_ABLE_OBJECT_ADDR: int = 0x00C33AEC        # IAIAbleObject @ +1524
const MI_VTABLE_IEAT_OBJECT_ADDR: int = 0x00C33BA0            # IEatObject @ +1528
const MI_VTABLE_IABILITY_OBJECT_ADDR: int = 0x00C347AC        # IAbilityObject @ +1532
const MI_VTABLE_IUSE_ABLE_SPECIAL_ITEM_ADDR: int = 0x00C33C2C # IUseAbleSpecialItem @ +1536
const MI_VTABLE_IEVENT_LISTENER_ADDR: int = 0x00C356D4        # CGOGameBomber IEventListener @ +12412

const MI_OFFSET_IEFFECT_REGISTER: int = 8
const MI_OFFSET_CBOMB_OWNER: int = 1288
const MI_OFFSET_IAI_ABLE_OBJECT: int = 1524
const MI_OFFSET_IEAT_OBJECT: int = 1528
const MI_OFFSET_IABILITY_OBJECT: int = 1532
const MI_OFFSET_IUSE_ABLE_SPECIAL_ITEM: int = 1536
const MI_OFFSET_IEVENT_LISTENER: int = 12412


# @c_ref: IAbilityObject::GetBombCount
func get_ability_bomb_count() -> int:
	return 1


# @c_ref: IAbilityObject::GetWaterLength
func get_ability_water_length() -> int:
	return 1


# @c_ref: IAbilityObject::GetSpeed
func get_ability_speed() -> int:
	return 1
