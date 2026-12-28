# @orig_class: CItemInventoryNew
# @status: done
class_name ItemInventoryNew
extends RefCounted

var items: Array[UserItem] = []
var equipped_sn_by_slot: Dictionary = {}
var equipped_slot_deco_sn_by_layer: Dictionary = {} # slot_deco layer (0..8) -> item_sn
var max_bag_slots: int = 40
var bag_mapper: ItemBagMapper = null
var lucci_balance: int = 5000
var cash_balance: int = 0
var point_balance: int = 0
var _next_sn: int = 1001


# @orig_method: 0x00898ACD CItemInventoryNew::CItemInventoryNew
func _init() -> void:
	items = []
	equipped_sn_by_slot = {}
	equipped_slot_deco_sn_by_layer = {}
	max_bag_slots = 40
	bag_mapper = ItemBagMapper.new()
	lucci_balance = 5000
	cash_balance = 0
	point_balance = 0
	_next_sn = 1001


# TODO_VERIFY: 0x01492F87 (code_0723.c) is ~CItemInventoryNew (dtor), not AddItem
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
	if not (item_id >= 5001 and item_id <= 5003 and category == UserItem.CATEGORY_CONSUME and equip_slot < 0):
		var spec: Dictionary = CosmeticRegistry.get_spec(item_id)
		if not spec.is_empty():
			created.item_char_id = int(spec.get("item_char_id", -1))
			created.item_num = int(spec.get("item_num", 0))
			if category == UserItem.CATEGORY_AVATAR:
				created.item_type = UserInventoryMan.ITEM_TYPE_AVATAR_DECO
			elif equip_slot == CosmeticRegistry.SLOT_EMOTE:
				created.item_type = UserInventoryMan.ITEM_TYPE_EMOTION
			elif equip_slot in [CosmeticRegistry.SLOT_ACCESSORY, CosmeticRegistry.SLOT_EFFECT]:
				created.item_type = UserInventoryMan.ITEM_TYPE_CHAR_DECO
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
				if it.equipped:
					unequip_by_sn(sn)
				items.remove_at(i)
			return true
	return false


func equip_by_sn(sn: int) -> bool:
	var target: UserItem = find_by_sn(sn)
	if target == null or target.equip_slot < 0 or target.is_expired():
		return false
	if target.equip_slot == CosmeticRegistry.SLOT_SLOT_BG:
		var layer_idx: int = CosmeticRegistry.get_slot_deco_layer_index(target.item_id, target.item_name)
		var prev_layer_sn: int = int(equipped_slot_deco_sn_by_layer.get(layer_idx, -1))
		if prev_layer_sn >= 0 and prev_layer_sn != sn:
			var prev_layer_item: UserItem = find_by_sn(prev_layer_sn)
			if prev_layer_item != null:
				prev_layer_item.equipped = false
		target.equipped = true
		equipped_slot_deco_sn_by_layer[layer_idx] = sn
		equipped_sn_by_slot[CosmeticRegistry.SLOT_SLOT_BG] = sn
		return true

	if target.equip_slot == CosmeticRegistry.SLOT_CARD_PRIVILEGE:
		# Multiple privilege cards can be equipped concurrently in the 12 Card slots.
		target.equipped = true
		return true
	var prev_sn: int = int(equipped_sn_by_slot.get(target.equip_slot, -1))
	if prev_sn >= 0 and prev_sn != sn:
		var prev_item: UserItem = find_by_sn(prev_sn)
		if prev_item != null:
			prev_item.equipped = false
	# IDA sub_895F05 (0x895F05): unequip mutually exclusive AvatarDeco/CharDeco slots.
	var new_gs: Vector2i = CosmeticRegistry.resolve_item_group_and_slot(target)
	if new_gs.x > 0 and new_gs.y >= 0:
		for other: UserItem in items:
			if other == null or not other.equipped or other.item_sn == sn:
				continue
			var cur_gs: Vector2i = CosmeticRegistry.resolve_item_group_and_slot(other)
			if CosmeticRegistry.is_equip_mutually_excluded(new_gs.x, new_gs.y, cur_gs.x, cur_gs.y):
				other.equipped = false
				if int(equipped_sn_by_slot.get(other.equip_slot, -1)) == other.item_sn:
					equipped_sn_by_slot.erase(other.equip_slot)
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


func unequip_by_sn(sn: int) -> bool:
	var target: UserItem = find_by_sn(sn)
	if target == null or not target.equipped:
		return false
	if target.equip_slot == CosmeticRegistry.SLOT_CARD_PRIVILEGE:
		target.equipped = false
		return true
	if target.equip_slot == CosmeticRegistry.SLOT_SLOT_BG:
		var erased_any: bool = false
		for layer_k in equipped_slot_deco_sn_by_layer.keys():
			if int(equipped_slot_deco_sn_by_layer[layer_k]) == sn:
				equipped_slot_deco_sn_by_layer.erase(layer_k)
				erased_any = true
		target.equipped = false
		if int(equipped_sn_by_slot.get(CosmeticRegistry.SLOT_SLOT_BG, -1)) == sn or not erased_any:
			if equipped_slot_deco_sn_by_layer.is_empty():
				equipped_sn_by_slot.erase(CosmeticRegistry.SLOT_SLOT_BG)
			else:
				var fallback_sn: int = -1
				for rem_sn in equipped_slot_deco_sn_by_layer.values():
					fallback_sn = int(rem_sn)
				if fallback_sn >= 0:
					equipped_sn_by_slot[CosmeticRegistry.SLOT_SLOT_BG] = fallback_sn
				else:
					equipped_sn_by_slot.erase(CosmeticRegistry.SLOT_SLOT_BG)
		return true
	return unequip_slot(target.equip_slot)


func unequip_slot(slot_id: int) -> bool:
	if slot_id == CosmeticRegistry.SLOT_SLOT_BG:
		var removed_any: bool = false
		for layer_k in equipped_slot_deco_sn_by_layer.keys():
			var lsn: int = int(equipped_slot_deco_sn_by_layer[layer_k])
			var lit: UserItem = find_by_sn(lsn)
			if lit != null:
				lit.equipped = false
			removed_any = true
		equipped_slot_deco_sn_by_layer.clear()
		if equipped_sn_by_slot.has(slot_id):
			var sn0: int = int(equipped_sn_by_slot[slot_id])
			var it0: UserItem = find_by_sn(sn0)
			if it0 != null:
				it0.equipped = false
			equipped_sn_by_slot.erase(slot_id)
			removed_any = true
		return removed_any

	if not equipped_sn_by_slot.has(slot_id):
		return false
	var sn: int = int(equipped_sn_by_slot[slot_id])
	var it: UserItem = find_by_sn(sn)
	if it != null:
		it.equipped = false
	equipped_sn_by_slot.erase(slot_id)
	return true


func get_equipped_item_for_slot_deco_layer(layer_idx: int) -> UserItem:
	if not equipped_slot_deco_sn_by_layer.has(layer_idx):
		return null
	return find_by_sn(int(equipped_slot_deco_sn_by_layer[layer_idx]))


func get_equipped_slot_deco_items() -> Array[UserItem]:
	var out: Array[UserItem] = []
	var keys: Array = equipped_slot_deco_sn_by_layer.keys()
	keys.sort()
	for k in keys:
		var it: UserItem = find_by_sn(int(equipped_slot_deco_sn_by_layer[k]))
		if it != null and not it.is_expired():
			out.append(it)
	return out


func toggle_lock_by_sn(sn: int) -> Dictionary:
	var target: UserItem = find_by_sn(sn)
	if target == null:
		return {"ok": false, "locked": false, "error": "Không tìm thấy vật phẩm."}
	target.locked = not target.locked
	return {"ok": true, "locked": target.locked, "item": target, "error": ""}


func expand_bag_slots(cost_lucci: int = 1000, add_slots: int = 8, max_cap: int = 120) -> Dictionary:
	if max_bag_slots >= max_cap:
		return {"ok": false, "error": "Túi đồ đã đạt giới hạn tối đa (%d ô)." % max_cap, "max_bag_slots": max_bag_slots, "lucci_balance": lucci_balance}
	if lucci_balance < cost_lucci:
		return {"ok": false, "error": "Cần %d Lucci để mở rộng thêm %d ô túi." % [cost_lucci, add_slots], "max_bag_slots": max_bag_slots, "lucci_balance": lucci_balance}
	lucci_balance -= cost_lucci
	max_bag_slots = mini(max_bag_slots + add_slots, max_cap)
	return {"ok": true, "error": "", "max_bag_slots": max_bag_slots, "lucci_balance": lucci_balance}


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


func sync_to_legacy_manager(
	legacy_man: UserInventoryMan,
	dynamic_info: UserDynamicInfo = null,
	emote_slots: Array = []
) -> void:
	if legacy_man == null:
		return
	legacy_man.dispose()
	for hk in legacy_man.emotion_hotkeys:
		if hk is Array:
			for hi: int in range((hk as Array).size()):
				(hk as Array)[hi] = null
	var info_by_item_id: Dictionary = {}
	for it: UserItem in items:
		if it == null:
			continue
		var info: ItemInfo = it.to_item_info()
		legacy_man.add_item_record(info)
		if not info_by_item_id.has(it.item_id):
			info_by_item_id[it.item_id] = info
		if it.equipped and it.equip_slot >= 0:
			legacy_man.equip(it.equip_slot, it.item_id)
			if info.item_type == UserInventoryMan.ITEM_TYPE_AVATAR_DECO and it.equip_slot < legacy_man.avatar_deco_table.size():
				legacy_man.avatar_deco_table[it.equip_slot] = info
			elif info.item_type == UserInventoryMan.ITEM_TYPE_CHAR_DECO and it.equip_slot < legacy_man.char_deco_table.size():
				legacy_man.char_deco_table[it.equip_slot] = info
	for ei: int in range(mini(8, emote_slots.size())):
		var raw_s: Variant = emote_slots[ei]
		if raw_s is Dictionary:
			var em_iid: int = int((raw_s as Dictionary).get("item_id", 0))
			if em_iid > 0 and info_by_item_id.has(em_iid):
				legacy_man.set_emotion_hotkey(0, ei, info_by_item_id[em_iid] as ItemInfo)
	legacy_man.rebuild_effective_chars(0, dynamic_info)

