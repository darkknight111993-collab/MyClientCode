# @orig_class: CItemBagMapper
# @status: done
class_name ItemBagMapper
extends RefCounted

const BAG_EQUIP: int = 0
const BAG_CONSUME: int = 1
const BAG_AVATAR: int = 2
const BAG_PET: int = 3
const BAG_MISC: int = 4

var bag_capacity: Dictionary = {}


# @orig_method: 0x006315CE CItemBagMapper::CItemBagMapper
func _init() -> void:
	bag_capacity = {
		BAG_EQUIP: 48,
		BAG_CONSUME: 48,
		BAG_AVATAR: 64,
		BAG_PET: 24,
		BAG_MISC: 32,
	}


# TODO_VERIFY: 0x0147E2D6 (code_0716.c) is rebased ctor (CRegisterMagicBookDlg/CItemBagMapper), not MapCategoryToBag
func map_category_to_bag(category: int) -> int:
	match category:
		UserItem.CATEGORY_EQUIP:
			return BAG_EQUIP
		UserItem.CATEGORY_CONSUME:
			return BAG_CONSUME
		UserItem.CATEGORY_AVATAR, UserItem.CATEGORY_DECO:
			return BAG_AVATAR
		UserItem.CATEGORY_PET:
			return BAG_PET
		_:
			return BAG_MISC


func get_bag_capacity(bag_id: int) -> int:
	return int(bag_capacity.get(bag_id, 32))
