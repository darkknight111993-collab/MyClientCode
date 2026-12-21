# @orig_class: CUserInventoryMan
# @c_ref: sub_8BA9DF, sub_8B4637, sub_8B4E5D, sub_896BF7, sub_896C46, sub_6962B8, sub_8BE9E1
# @status: done
class_name UserInventoryMan
extends RefCounted

const TABLE_AVATAR_DECO: int = 5  # 13 slots (0..12), item_type = 19
const TABLE_AVATAR: int = TABLE_AVATAR_DECO
const TABLE_CHAR_DECO: int = 10   # 9 slots (0..8), item_type = 12
const TABLE_EMOTION: int = 11     # 8 hotkey slots (0..7), item_type = 3
const ITEM_TYPE_EMOTION: int = 3
const ITEM_TYPE_CHAR_DECO: int = 12
const ITEM_TYPE_UPGRADE_CARD: int = 16
const ITEM_TYPE_AVATAR_DECO: int = 19
const ITEM_TYPE_PERMANENT_OVERWRITE: int = 39
const SLOT_UNEQUIPPED: int = 255

# Canonical binary character table (ca_part1.c:483431-483502, .rdata 0x00C48FF0 = "Mos"):
# 0=Dao, 1=Dizni, 2=Mos (&off_C48FF0), 3=Ethi, 4=Marid, 5=Bazzi, 6=Uni, 7=Kephi,
# 8=Sue, 9=HooU, 10=LuxuryMarid, 11=LuxuryKephi, 12=SuperUni, 13=LuxuryDao,
# 14=SuperBazzi, 15=SuperSue, 16=Lodumani, 17=Santa, 41=Z01, 42=B01, 99=Random
const CHAR_ID_BAZZI_FALLBACK: int = 5
const CHAR_ID_2_NAME: String = "Mos" # resolved from 0x00C48FF0 (BomberAttr[2] = "Character/C03")
const UNKNOWN_VN_FXLANG_CHAR_DISPLAY_NAMES: String = "unknown_fxlang_vn_localized_names"

var items: Dictionary = {}
var equipped_by_slot: Dictionary = {}
var item_records: Array[ItemInfo] = []
var avatar_deco_table: Array[ItemInfo] = [] # table 5: 13 slots
var char_deco_table: Array[ItemInfo] = []   # table 10: 9 slots
var emotion_hotkeys: Array[Array] = []      # 2 players (0=1P, 1=2P) x 8 slots
var effective_chars: Array[Array] = []      # 2 players x 9 base_ids (0..8)


# @orig_method: 0x008BA9DF CUserInventoryMan::CUserInventoryMan
func _init() -> void:
	items = {}
	equipped_by_slot = {}
	item_records = []
	avatar_deco_table = []
	avatar_deco_table.resize(GOAvatar.AVATAR_SLOT_COUNT)
	char_deco_table = []
	char_deco_table.resize(GOCharDecoratorSet.MAX_SLOTS)
	emotion_hotkeys = []
	effective_chars = []
	for p in range(2):
		var hk: Array = []
		hk.resize(8)
		emotion_hotkeys.append(hk)
		var eff: Array = []
		for b in range(9):
			eff.append(b)
		effective_chars.append(eff)


# @orig_method: 0x008BABC9 CUserInventoryMan::~CUserInventoryMan
func dispose() -> void:
	items.clear()
	equipped_by_slot.clear()
	item_records.clear()
	for i in range(avatar_deco_table.size()):
		avatar_deco_table[i] = null
	for i in range(char_deco_table.size()):
		char_deco_table[i] = null


func add_item(item_id: int, count: int = 1) -> void:
	if count <= 0:
		return
	items[item_id] = int(items.get(item_id, 0)) + count


func consume_item(item_id: int, count: int = 1) -> bool:
	var cur: int = int(items.get(item_id, 0))
	if count <= 0 or cur < count:
		return false
	var rem: int = cur - count
	if rem == 0:
		items.erase(item_id)
	else:
		items[item_id] = rem
	return true


func equip(slot_id: int, item_id: int) -> bool:
	if not items.has(item_id):
		return false
	equipped_by_slot[slot_id] = item_id
	return true


func add_item_record(info: ItemInfo) -> void:
	if info == null:
		return
	item_records.append(info)
	add_item(info.item_id, maxi(1, info.item_count))


# @c_ref: sub_898D9B
func remove_item_record(info: ItemInfo) -> bool:
	if info == null or info.item_state == ItemInfo.STATE_IMMUTABLE:
		return false
	var idx: int = item_records.find(info)
	if idx == -1:
		return false
	item_records.remove_at(idx)
	for i in range(avatar_deco_table.size()):
		if avatar_deco_table[i] == info:
			avatar_deco_table[i] = null
	for i in range(char_deco_table.size()):
		if char_deco_table[i] == info:
			char_deco_table[i] = null
	return true


# @c_ref: ca_part2.c:84023-84500, sub_8B3070, sub_898D9B
func deliver_purchased_item(incoming: ItemInfo, period_days: int = 0) -> void:
	if incoming == null:
		return
	var existing: ItemInfo = null
	for rec in item_records:
		if rec != null and rec.item_id == incoming.item_id:
			existing = rec
			break
	if existing != null:
		if existing.item_state == ItemInfo.STATE_IMMUTABLE:
			add_item_record(incoming)
			return
		if existing.item_state == ItemInfo.STATE_REPLACE_ON_BUY:
			remove_item_record(existing)
			add_item_record(incoming)
			return
		if incoming.item_type == ITEM_TYPE_PERMANENT_OVERWRITE and period_days == 0:
			remove_item_record(existing)
			incoming.extend_duration_days(0)
			add_item_record(incoming)
			return
		existing.extend_duration_days(period_days)
		existing.item_count += maxi(0, incoming.item_count)
		return
	if period_days == 0 and incoming.expire_year < ItemInfo.PERMANENT_YEAR_THRESHOLD:
		incoming.extend_duration_days(0)
	elif period_days > 0:
		incoming.remain_duration_hours = 24 * period_days
	add_item_record(incoming)


# @c_ref: sub_896BF7
func find_upgrade_char_id(base_char_id: int) -> int:
	if base_char_id < 0 or base_char_id > 8:
		return base_char_id
	for rec in item_records:
		if rec != null and rec.item_type == ITEM_TYPE_UPGRADE_CARD and rec.item_char_id == base_char_id and rec.is_usable():
			if rec.upgrade_target_char >= 0:
				return rec.upgrade_target_char
			var mapped: int = GOAvatar.get_upgrade_target_char_id(base_char_id)
			if mapped >= 0:
				return mapped
	return base_char_id


# @c_ref: sub_896C46
func has_special_char_unlock(char_id: int) -> bool:
	if not ((char_id >= 0 and char_id <= 8) or char_id == 9):
		return false
	for rec in item_records:
		if rec != null and rec.item_type == ITEM_TYPE_UPGRADE_CARD and rec.item_char_id == char_id and rec.unlock_flag == 3 and rec.is_usable():
			return true
	return false


# @c_ref: sub_8B4637
func rebuild_effective_chars(player_idx: int = 0, dynamic_info: UserDynamicInfo = null) -> void:
	if player_idx < 0 or player_idx >= effective_chars.size():
		return
	for base_id in range(9):
		effective_chars[player_idx][base_id] = find_upgrade_char_id(base_id)
	if dynamic_info != null:
		if dynamic_info.has_privilege(UserDynamicInfo.PRIV_LUXURY_MARID):
			effective_chars[player_idx][4] = 10
		if dynamic_info.has_privilege(UserDynamicInfo.PRIV_LUXURY_KEPHI):
			effective_chars[player_idx][7] = 11
		if dynamic_info.has_privilege(UserDynamicInfo.PRIV_LUXURY_DAO):
			effective_chars[player_idx][0] = 13


# @c_ref: sub_8B4E5D
func get_effective_char_id(player_idx: int, base_char_id: int) -> int:
	if player_idx >= 0 and player_idx < effective_chars.size() and base_char_id >= 0 and base_char_id <= 8:
		return int(effective_chars[player_idx][base_char_id])
	return base_char_id


func get_effective_char(base_char_id: int, player_idx: int = 0) -> int:
	return get_effective_char_id(player_idx, base_char_id)


func get_table(table_id: int) -> Array:
	match table_id:
		TABLE_AVATAR_DECO:
			return avatar_deco_table
		TABLE_CHAR_DECO:
			return char_deco_table
		TABLE_EMOTION:
			return emotion_hotkeys[0] if not emotion_hotkeys.is_empty() else []
		_:
			return []


# @c_ref: sub_6962B8
func resolve_demoted_char_id(player_idx: int, requested_char_id: int) -> int:
	var is_upgraded: bool = requested_char_id >= 10 and requested_char_id <= 15
	var is_special: bool = requested_char_id == 8 or requested_char_id == 9
	if not is_upgraded and not is_special:
		return requested_char_id
	var base_id: int = GOAvatar.get_base_char_id(requested_char_id)
	if is_upgraded:
		if get_effective_char_id(player_idx, base_id) == base_id and not has_special_char_unlock(base_id):
			return base_id
		return requested_char_id
	if not has_special_char_unlock(requested_char_id):
		return CHAR_ID_BAZZI_FALLBACK
	return requested_char_id


# @c_ref: sub_8BE9E1, sub_897B3D
func equip_cosmetic_with_exclusion(info: ItemInfo) -> int:
	if info == null:
		return -1
	if info.item_state == ItemInfo.STATE_LOCKED_MARKET:
		return 8 # C++ sub_897B3D error code 8
	var excl: Dictionary = GOAvatar.get_mutual_exclusion_targets(info.item_type, info.item_slot_or_cat)
	for av_slot in excl.get("avatar_slots", []):
		if av_slot >= 0 and av_slot < avatar_deco_table.size() and avatar_deco_table[av_slot] != null:
			avatar_deco_table[av_slot].slot_index = SLOT_UNEQUIPPED
			avatar_deco_table[av_slot] = null
	for cd_slot in excl.get("char_deco_slots", []):
		if cd_slot >= 0 and cd_slot < char_deco_table.size() and char_deco_table[cd_slot] != null:
			char_deco_table[cd_slot].slot_index = SLOT_UNEQUIPPED
			char_deco_table[cd_slot] = null
	if info.item_type == ITEM_TYPE_AVATAR_DECO and info.item_slot_or_cat >= 0 and info.item_slot_or_cat < avatar_deco_table.size():
		if avatar_deco_table[info.item_slot_or_cat] != null:
			avatar_deco_table[info.item_slot_or_cat].slot_index = SLOT_UNEQUIPPED
		avatar_deco_table[info.item_slot_or_cat] = info
		info.slot_index = info.item_slot_or_cat
		return 0
	if info.item_type == ITEM_TYPE_CHAR_DECO and info.item_slot_or_cat >= 0 and info.item_slot_or_cat < char_deco_table.size():
		if char_deco_table[info.item_slot_or_cat] != null:
			char_deco_table[info.item_slot_or_cat].slot_index = SLOT_UNEQUIPPED
		char_deco_table[info.item_slot_or_cat] = info
		info.slot_index = info.item_slot_or_cat
		return 0
	return -1


# @c_ref: sub_8B4CE6
func get_emotion_hotkey(player_idx: int, slot: int) -> ItemInfo:
	if player_idx < 0 or player_idx >= emotion_hotkeys.size() or slot < 0 or slot >= 8:
		return null
	return emotion_hotkeys[player_idx][slot]


func set_emotion_hotkey(player_idx: int, slot: int, info: ItemInfo) -> void:
	if player_idx < 0 or player_idx >= emotion_hotkeys.size() or slot < 0 or slot >= 8:
		return
	emotion_hotkeys[player_idx][slot] = info


# @c_ref: sub_8B4D05
func get_owned_emotions() -> Array[ItemInfo]:
	var out: Array[ItemInfo] = []
	for rec in item_records:
		if rec != null and rec.item_type == ITEM_TYPE_EMOTION:
			out.append(rec)
	return out

