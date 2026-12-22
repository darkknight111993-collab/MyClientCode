# @orig_class: CSlotViewerStrategyMaster
# @c_ref: shop_myinfo_character_emote_matrix.md (CSlotViewerStrategyMaster)
# @status: done
class_name SlotViewerStrategyMaster
extends RefCounted

const ALPHA_DEFAULT: int = 255
const SPRITE_MP_IMG: String = "MyInfo/MP_Img"


# @c_ref: CSlotViewerStrategyMaster::EvaluateItem
func evaluate_item(item: Variant, _current_char_id: int) -> Dictionary:
	var locked: bool = false
	if item is UserItem:
		locked = (item as UserItem).is_market_locked()
	elif item is ItemInfo:
		locked = (item as ItemInfo).item_state == ItemInfo.STATE_LOCKED_MARKET
	elif item is Dictionary:
		locked = int((item as Dictionary).get("item_state", 0)) == ItemInfo.STATE_LOCKED_MARKET
	return {
		"compatible": true,
		"alpha": ALPHA_DEFAULT,
		"locked": locked,
		"multi_slot_highlight": false,
	}
