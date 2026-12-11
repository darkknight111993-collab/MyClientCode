# @orig_class: CInventoryWndStrategyPetWnd
# @status: done
class_name InventoryWndStrategyPetWnd
extends InventoryWndStrategy


# @orig_method: 0x0088F860 CInventoryWndStrategyPetWnd::CInventoryWndStrategyPetWnd
func _init() -> void:
	super._init("PetWnd")
	allowed_bags = [ItemBagMapper.BAG_PET, ItemBagMapper.BAG_CONSUME]


# @orig_method: 0x01489C60 CInventoryWndStrategyPetWnd::FilterItems
func filter_items(inventory: ItemInventoryNew, bag_id: int) -> Array[UserItem]:
	if bag_id != ItemBagMapper.BAG_PET:
		return super.filter_items(inventory, ItemBagMapper.BAG_PET)
	return super.filter_items(inventory, bag_id)
