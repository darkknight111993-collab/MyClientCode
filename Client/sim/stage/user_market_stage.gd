# @orig_class: CUserMarketStage
# @status: done
class_name UserMarketStage
extends Stage

var market_slots: Array[Dictionary] = []
var dragged_item_id: int = -1
var search_keyword: String = ""
var current_page: int = 0


# @orig_method: 0x0085E898 CUserMarketStage::CUserMarketStage
func _init() -> void:
	super._init(StageEnums.EStageId.STAGE_USER_MARKET)
	market_slots = []
	dragged_item_id = -1
	search_keyword = ""
	current_page = 0


# @orig_method: 0x0085E53D CUserMarketStage::~CUserMarketStage
func on_leave() -> void:
	market_slots.clear()
	dragged_item_id = -1
	super.on_leave()


func register_market_item(item_id: int, price: int, title: String) -> void:
	market_slots.append({
		"item_id": item_id,
		"price": maxi(price, 0),
		"title": title,
	})


func filter_by_keyword(keyword: String) -> Array[Dictionary]:
	search_keyword = keyword
	if keyword.is_empty():
		return market_slots.duplicate(true)
	var out: Array[Dictionary] = []
	var lower_kw: String = keyword.to_lower()
	for entry: Dictionary in market_slots:
		if String(entry.get("title", "")).to_lower().contains(lower_kw):
			out.append(entry)
	return out
