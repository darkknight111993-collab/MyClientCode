# @orig_class: CMagicBookMarketStage
# @status: done
class_name MagicBookMarketStage
extends Stage

var listings: Array[Dictionary] = []
var selected_slot_index: int = -1
var current_page: int = 0
var buyer_balance: int = 0


# @orig_method: 0x0087F942 CMagicBookMarketStage::CMagicBookMarketStage
func _init() -> void:
	super._init(StageEnums.EStageId.STAGE_MAGIC_BOOK_MARKET)
	listings = []
	selected_slot_index = -1
	current_page = 0


# @orig_method: 0x0087F9CE CMagicBookMarketStage::~CMagicBookMarketStage
func on_leave() -> void:
	listings.clear()
	selected_slot_index = -1
	super.on_leave()


func add_listing(item_id: int, price: int, seller_id: int) -> void:
	listings.append({
		"item_id": item_id,
		"price": maxi(price, 0),
		"seller_id": seller_id,
	})


func purchase_listing(index: int) -> bool:
	if index < 0 or index >= listings.size():
		return false
	var price: int = int(listings[index].get("price", 0))
	if buyer_balance < price:
		return false
	buyer_balance -= price
	listings.remove_at(index)
	return true
