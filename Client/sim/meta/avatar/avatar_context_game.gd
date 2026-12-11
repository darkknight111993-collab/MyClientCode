# @orig_class: CAvatarContextGame
# @status: done
class_name AvatarContextGame
extends RefCounted

var player_slot: int = 0
var avatar_data: DataI16Avatar = null
var active_set_id: int = -1
var equipped_bomb_deco_id: int = 0
var equipped_frame_id: int = -1
var equipped_flag_id: int = -1
var active_loadout: Dictionary = {}


# @orig_method: 0x008D4A86 CAvatarContextGame::CAvatarContextGame
func _init(p_slot: int = 0, p_char_id: int = 0) -> void:
	player_slot = p_slot
	avatar_data = DataI16Avatar.new(p_char_id)
	active_set_id = -1
	equipped_bomb_deco_id = 0
	equipped_frame_id = -1
	equipped_flag_id = -1
	active_loadout = {}


# @orig_method: 0x014CEE86 CAvatarContextGame::ApplyFromInventory
func apply_from_inventory(inventory: ItemInventoryNew, p_char_id: int = -1) -> void:
	if inventory == null:
		return
	if p_char_id >= 0:
		avatar_data.char_id = p_char_id
	avatar_data.part_ids.fill(-1)
	equipped_bomb_deco_id = 0
	equipped_frame_id = -1
	equipped_flag_id = -1
	for slot_key in inventory.equipped_sn_by_slot.keys():
		var slot: int = int(slot_key)
		var it: UserItem = inventory.find_by_sn(int(inventory.equipped_sn_by_slot[slot_key]))
		if it == null or it.is_expired():
			continue
		if it.category == UserItem.CATEGORY_AVATAR or it.category == UserItem.CATEGORY_DECO:
			var compat: Dictionary = CosmeticRegistry.can_char_equip_item(it.item_id, avatar_data.char_id)
			if bool(compat.get("ok", true)):
				avatar_data.set_part(slot, it.item_id)
	active_loadout = CosmeticRegistry.build_bomber_loadout(inventory, avatar_data.char_id)
	equipped_bomb_deco_id = int(active_loadout.get("bomb_deco_id", 0))
	var frame_d: Dictionary = active_loadout.get("frame", {}) as Dictionary
	if not frame_d.is_empty():
		equipped_frame_id = int(frame_d.get("item_id", -1))
	var flag_d: Dictionary = active_loadout.get("flag", {}) as Dictionary
	if not flag_d.is_empty():
		equipped_flag_id = int(flag_d.get("item_id", -1))
	active_set_id = 1 if avatar_data.count_equipped_parts() >= 3 else -1
