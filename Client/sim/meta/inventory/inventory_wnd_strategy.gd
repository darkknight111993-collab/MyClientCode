# @orig_class: CInventoryWndStrategy
# @status: done
class_name InventoryWndStrategy
extends RefCounted

var strategy_name: String = "Default"
var allowed_bags: Array[int] = [
	ItemBagMapper.BAG_EQUIP,
	ItemBagMapper.BAG_CONSUME,
	ItemBagMapper.BAG_AVATAR,
	ItemBagMapper.BAG_PET,
]


# @orig_method: 0x0088F626 CInventoryWndStrategy::CInventoryWndStrategy
func _init(p_name: String = "Default") -> void:
	strategy_name = p_name


# @orig_method: 0x01489A26 CInventoryWndStrategy::FilterItems
func filter_items(inventory: ItemInventoryNew, bag_id: int) -> Array[UserItem]:
	if inventory == null or not allowed_bags.has(bag_id):
		return []
	return inventory.get_items_in_bag(bag_id)


func on_item_clicked(inventory: ItemInventoryNew, item: UserItem) -> bool:
	if inventory == null or item == null:
		return false
	if item.equip_slot >= 0:
		return inventory.equip_by_sn(item.item_sn)
	return true
