# @orig_class: CSlotViewerStrategyAccessory
# @c_ref: shop_myinfo_character_emote_matrix.md (CSlotViewerStrategyAccessory)
# @status: done
class_name SlotViewerStrategyAccessory
extends SlotViewerStrategyMaster


# @c_ref: CSlotViewerStrategyAccessory::EvaluateItem
func evaluate_item(item: Variant, current_char_id: int) -> Dictionary:
	var res: Dictionary = super.evaluate_item(item, current_char_id)
	res["category_tag"] = "accessory"
	return res
