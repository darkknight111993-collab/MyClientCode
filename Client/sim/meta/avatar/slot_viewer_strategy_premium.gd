# @orig_class: CSlotViewerStrategyPremium
# @c_ref: shop_myinfo_character_emote_matrix.md (CSlotViewerStrategyPremium)
# @status: done
class_name SlotViewerStrategyPremium
extends SlotViewerStrategyMaster


# @c_ref: CSlotViewerStrategyPremium::EvaluateItem
func evaluate_item(item: Variant, current_char_id: int) -> Dictionary:
	var res: Dictionary = super.evaluate_item(item, current_char_id)
	res["category_tag"] = "premium"
	return res
