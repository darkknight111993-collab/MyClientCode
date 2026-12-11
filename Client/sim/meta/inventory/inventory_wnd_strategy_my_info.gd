# @orig_class: CInventoryWndStrategyMyInfo
# @status: done
class_name InventoryWndStrategyMyInfo
extends InventoryWndStrategy


# @orig_method: 0x0088F689 CInventoryWndStrategyMyInfo::CInventoryWndStrategyMyInfo
func _init() -> void:
	super._init("MyInfo")
	allowed_bags = [ItemBagMapper.BAG_AVATAR, ItemBagMapper.BAG_EQUIP, ItemBagMapper.BAG_CONSUME]


# @orig_method: 0x01489A89 CInventoryWndStrategyMyInfo::OnItemClicked
func on_item_clicked(inventory: ItemInventoryNew, item: UserItem) -> bool:
	if inventory == null or item == null:
		return false
	if item.equipped:
		return inventory.unequip_slot(item.equip_slot)
	return super.on_item_clicked(inventory, item)
