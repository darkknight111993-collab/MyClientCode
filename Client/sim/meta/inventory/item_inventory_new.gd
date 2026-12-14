# @orig_class: CItemInventoryNew
# @status: done
class_name ItemInventoryNew
extends RefCounted

var items: Array[UserItem] = []
var equipped_sn_by_slot: Dictionary = {}
var bag_mapper: ItemBagMapper = null
var lucci_balance: int = 5000
var cash_balance: int = 0
var point_balance: int = 0
var _next_sn: int = 1001


# @orig_method: 0x00898ACD CItemInventoryNew::CItemInventoryNew
func _init() -> void:
	items = []
	equipped_sn_by_slot = {}
	bag_mapper = ItemBagMapper.new()
	lucci_balance = 5000
	cash_balance = 0
	point_balance = 0
	_next_sn = 1001


# @orig_method: 0x01492F87 CItemInventoryNew::AddItem
func add_user_item(
	item_id: int,
	item_name: String,
	category: int = UserItem.CATEGORY_CONSUME,
	qty: int = 1,
	equip_slot: int = UserItem.SLOT_NONE,
	days: int = -1
) -> UserItem:
	if qty <= 0:
		return null
	if category == UserItem.CATEGORY_CONSUME:
		for existing: UserItem in items:
			if existing.item_id == item_id and existing.remaining_days == days:
				existing.quantity += qty
				return existing
	var sn: int = _next_sn
	_next_sn += 1
	var created: UserItem = UserItem.new(sn, item_id, item_name, category, qty, equip_slot, days)
	items.append(created)
	return created


func find_by_sn(sn: int) -> UserItem:
	return SearchByItemSN.find_in_list(items, sn)


func get_items_in_bag(bag_id: int) -> Array[UserItem]:
	var out: Array[UserItem] = []
	for it: UserItem in items:
		if bag_mapper.map_category_to_bag(it.category) == bag_id:
			out.append(it)
	return out


func remove_item_by_sn(sn: int, amount: int = 1) -> bool:
	for i in range(items.size()):
		var it: UserItem = items[i]
		if it.item_sn == sn:
			if not it.consume(amount):
				return false
			if it.quantity <= 0:
				if it.equipped and equipped_sn_by_slot.get(it.equip_slot, -1) == sn:
					equipped_sn_by_slot.erase(it.equip_slot)
				items.remove_at(i)
			return true
	return false


func equip_by_sn(sn: int) -> bool:
	var target: UserItem = find_by_sn(sn)
	if target == null or target.equip_slot < 0 or target.is_expired():
		return false
	var prev_sn: int = int(equipped_sn_by_slot.get(target.equip_slot, -1))
	if prev_sn >= 0 and prev_sn != sn:
		var prev_item: UserItem = find_by_sn(prev_sn)
		if prev_item != null:
			prev_item.equipped = false
	target.equipped = true
	equipped_sn_by_slot[target.equip_slot] = sn
	return true


func equip_by_sn_for_char(sn: int, char_id: int) -> Dictionary:
	var target: UserItem = find_by_sn(sn)
	if target == null:
		return {"ok": false, "code": "not_found", "error": "Không tìm thấy vật phẩm."}
	if target.equip_slot < 0:
		return {"ok": false, "code": "consumable", "error": "%s là vật phẩm tiêu hao, không thể trang bị." % target.item_name}
	if target.is_expired():
		return {"ok": false, "code": "expired", "error": "Không thể trang bị %s vì vật phẩm đã hết hạn!" % target.item_name}
	var compat: Dictionary = CosmeticRegistry.can_char_equip_item(target.item_id, char_id)
	if not bool(compat.get("ok", true)):
		return {"ok": false, "code": "group_mismatch", "error": "Không thể mặc %s: %s" % [target.item_name, str(compat.get("reason", ""))]}
	if equip_by_sn(sn):
		return {"ok": true, "code": "", "error": ""}
	return {"ok": false, "code": "failed", "error": "Trang bị thất bại."}


func unequip_slot(slot_id: int) -> bool:
	if not equipped_sn_by_slot.has(slot_id):
		return false
	var sn: int = int(equipped_sn_by_slot[slot_id])
	var it: UserItem = find_by_sn(sn)
	if it != null:
		it.equipped = false
	equipped_sn_by_slot.erase(slot_id)
	return true


func purchase_shop_item(shop_item: ShopItem) -> UserItem:
	if shop_item == null:
		return null
	var cost: int = shop_item.get_final_price()
	if shop_item.currency_type == ShopItem.CURRENCY_LUCCI:
		if lucci_balance < cost:
			return null
		lucci_balance -= cost
	else:
		if cash_balance < cost:
			return null
		cash_balance -= cost
	return add_user_item(
		shop_item.item_id,
		shop_item.item_name,
		shop_item.category,
		shop_item.stack_count,
		shop_item.equip_slot,
		shop_item.duration_days
	)


func sync_to_legacy_manager(legacy_man: UserInventoryMan) -> void:
	if legacy_man == null:
		return
	legacy_man.dispose()
	for it: UserItem in items:
		legacy_man.add_item(it.item_id, it.quantity)
		if it.equipped and it.equip_slot >= 0:
			legacy_man.equip(it.equip_slot, it.item_id)
