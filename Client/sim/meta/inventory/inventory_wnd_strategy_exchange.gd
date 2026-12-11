# @orig_class: CInventoryWndStrategyExchange
# @status: done
class_name InventoryWndStrategyExchange
extends InventoryWndStrategy

var selected_trade_sns: Array[int] = []


# @orig_method: 0x0088F744 CInventoryWndStrategyExchange::CInventoryWndStrategyExchange
func _init() -> void:
	super._init("Exchange")
	allowed_bags = [ItemBagMapper.BAG_EQUIP, ItemBagMapper.BAG_CONSUME, ItemBagMapper.BAG_AVATAR]
	selected_trade_sns = []


# @orig_method: 0x01489B44 CInventoryWndStrategyExchange::OnItemClicked
func on_item_clicked(inventory: ItemInventoryNew, item: UserItem) -> bool:
	if inventory == null or item == null or item.locked or item.equipped:
		return false
	if selected_trade_sns.has(item.item_sn):
		selected_trade_sns.erase(item.item_sn)
	else:
		selected_trade_sns.append(item.item_sn)
	return true
