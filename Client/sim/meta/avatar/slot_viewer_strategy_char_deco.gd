# @orig_class: CSlotViewerStrategyCharDeco
# @c_ref: shop_myinfo_character_emote_matrix.md (CSlotViewerStrategyCharDeco)
# @status: done
class_name SlotViewerStrategyCharDeco
extends SlotViewerStrategyMaster


# @c_ref: CSlotViewerStrategyCharDeco::EvaluateItem
func evaluate_item(item: Variant, current_char_id: int) -> Dictionary:
	var res: Dictionary = super.evaluate_item(item, current_char_id)
	res["category_tag"] = "char_deco"
	return res
