# @orig_class: CSlotViewerStrategyAvatar
# @c_ref: shop_myinfo_character_emote_matrix.md (sub_827F2E, alpha=107 dim incompatible, market lock, multi-slot highlight)
# @status: done
class_name SlotViewerStrategyAvatar
extends RefCounted

const ALPHA_COMPATIBLE: int = 255
const ALPHA_INCOMPATIBLE: int = 107 # Dimmed incompatible AvatarDeco (e.g. Luxury item on Base char)
# Resolved UNK_04 (shop_myinfo_character_emote_matrix.md):
const ICON_USERMARKET_SALE: String = "UserMarket/UM_IconSale" # aUsermarketUmIc_0 @ 0x00C6DFCC
const ICON_USERMARKET_HOT: String = "UserMarket/UM_IconHOT"   # 0x00C73A10
const SPRITE_MP_IMG: String = "MyInfo/MP_Img"

var show_pet: bool = true
var show_set_aura: bool = true


# @orig_method: 0x00827F2E CSlotViewerStrategyAvatar::CSlotViewerStrategyAvatar
func _init() -> void:
	show_pet = true
	show_set_aura = true


# @c_ref: CSlotViewerStrategyAvatar::EvaluateItem (sub_970BBC compatibility, alpha=107, market lock, set multi-slot highlight)
func evaluate_item(item: Variant, current_char_id: int) -> Dictionary:
	var item_char_id: int = -1
	var slot: int = -1
	var locked: bool = false
	if item is UserItem:
		var ui: UserItem = item as UserItem
		item_char_id = ui.item_char_id
		slot = ui.equip_slot
		locked = ui.is_market_locked()
	elif item is ItemInfo:
		var ii: ItemInfo = item as ItemInfo
		item_char_id = ii.item_char_id
		slot = ii.item_slot_or_cat
		locked = ii.item_state == ItemInfo.STATE_LOCKED_MARKET
	elif item is Dictionary:
		var d: Dictionary = item as Dictionary
		item_char_id = int(d.get("item_char_id", -1))
		slot = int(d.get("equip_slot", -1))
		locked = int(d.get("item_state", 0)) == ItemInfo.STATE_LOCKED_MARKET

	var compat: bool = GOAvatar.is_avatar_group_compatible(item_char_id, current_char_id)
	var is_multi_slot: bool = slot in [GOAvatar.SLOT_SET_HEAD, GOAvatar.SLOT_SET_BODY, GOAvatar.SLOT_SET_FULL]
	return {
		"compatible": compat,
		"alpha": ALPHA_COMPATIBLE if compat else ALPHA_INCOMPATIBLE,
		"locked": locked,
		"multi_slot_highlight": is_multi_slot,
	}


func build_slot_preview(ctx: AvatarContextGame) -> Dictionary:
	if ctx == null or ctx.avatar_data == null:
		return {"char_id": 0, "parts": 0, "set_aura": false}
	return {
		"char_id": ctx.avatar_data.char_id,
		"parts": ctx.avatar_data.count_equipped_parts(),
		"set_aura": show_set_aura and ctx.active_set_id >= 0,
		"show_pet": show_pet,
	}
