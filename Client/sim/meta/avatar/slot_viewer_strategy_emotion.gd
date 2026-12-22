# @orig_class: CSlotViewerStrategyEmotion
# @c_ref: shop_myinfo_character_emote_matrix.md (CSlotViewerStrategyEmotion, sub_970B60 UI remap, Luxury emotes stay alpha=255)
# @status: done
class_name SlotViewerStrategyEmotion
extends SlotViewerStrategyMaster

const ALPHA_COMPATIBLE: int = 255
const ALPHA_INCOMPATIBLE: int = 107


# @c_ref: CSlotViewerStrategyEmotion::EvaluateItem (uses sub_970B60 base-char equivalence so Luxury emotes remain bright)
func evaluate_item(item: Variant, current_char_id: int) -> Dictionary:
	var res: Dictionary = super.evaluate_item(item, current_char_id)
	var item_char_id: int = -1
	if item is UserItem:
		item_char_id = (item as UserItem).item_char_id
	elif item is ItemInfo:
		item_char_id = (item as ItemInfo).item_char_id
	elif item is Dictionary:
		item_char_id = int((item as Dictionary).get("item_char_id", -1))

	var compat: bool = true
	if item_char_id >= 0:
		compat = EmotionMan.remap_char_id_for_ui(item_char_id) == EmotionMan.remap_char_id_for_ui(current_char_id)
	res["compatible"] = compat
	res["alpha"] = ALPHA_COMPATIBLE if compat else ALPHA_INCOMPATIBLE
	res["category_tag"] = "emotion"
	return res
