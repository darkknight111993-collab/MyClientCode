# @orig_class: CMarketSlotWnd
# @c_ref: game_slot_matrix.md, shop_charte_matrix.md (CMarketSlotWnd)
# @status: done
class_name MarketSlotWnd
extends UIDialog

var listings: Array[Dictionary] = []
var selected_listing_idx: int = -1
var game_slot: GameSlot = null


# @c_ref: CMarketSlotWnd::CMarketSlotWnd
func _init() -> void:
	super._init()
	listings = []
	selected_listing_idx = -1
	game_slot = GameSlot.new(0)


func set_listings(p_listings: Array[Dictionary]) -> void:
	listings = p_listings.duplicate(true)
	selected_listing_idx = 0 if not listings.is_empty() else -1


func select_listing(idx: int) -> Dictionary:
	if idx < 0 or idx >= listings.size():
		selected_listing_idx = -1
		return {}
	selected_listing_idx = idx
	return listings[idx]
