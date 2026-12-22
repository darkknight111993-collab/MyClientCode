# @orig_class: CInventoryWndNew
# @status: done
class_name InventoryWndNew
extends UIDialog

const SPRITE_MP_IMG: String = "MyInfo/MP_Img"
const SPRITE_ICO_NEW: String = "MyInfo/MP_IcoNew"
const SPRITE_SCR_NUM_BACK: String = "MyInfo/MP_ScrNumBack"

var inventory: ItemInventoryNew = null
var strategy: InventoryWndStrategy = null
var active_bag: int = ItemBagMapper.BAG_AVATAR
var item_views: Array[InvenItemView] = []
var selected_sn: int = -1


# @orig_method: 0x0088E818 CInventoryWndNew::CInventoryWndNew
func _init(p_inventory: ItemInventoryNew = null, p_strategy: InventoryWndStrategy = null) -> void:
	super._init()
	inventory = p_inventory if p_inventory != null else ItemInventoryNew.new()
	strategy = p_strategy if p_strategy != null else InventoryWndStrategyMyInfo.new()
	active_bag = ItemBagMapper.BAG_AVATAR
	item_views = []
	selected_sn = -1


func set_strategy(p_strategy: InventoryWndStrategy) -> void:
	if p_strategy != null:
		strategy = p_strategy
		refresh_views()


func select_bag(bag_id: int) -> void:
	active_bag = bag_id
	refresh_views()


func refresh_views() -> void:
	item_views.clear()
	var filtered: Array[UserItem] = strategy.filter_items(inventory, active_bag)
	for it: UserItem in filtered:
		var v: InvenItemView = InvenItemView.new()
		v.bind_item(it)
		item_views.append(v)


func click_slot(index: int) -> bool:
	if index < 0 or index >= item_views.size():
		return false
	var target: UserItem = item_views[index].bound_item
	if target == null:
		return false
	selected_sn = target.item_sn
	var ok: bool = strategy.on_item_clicked(inventory, target)
	refresh_views()
	return ok
