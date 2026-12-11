# @orig_class: CExchangeStage
# @status: done
class_name ExchangeStage
extends SlotStage

var offered_items_a: Array[int] = []
var offered_items_b: Array[int] = []
var confirmed_a: bool = false
var confirmed_b: bool = false
var exchange_completed: bool = false


# @orig_method: 0x00846220 CExchangeStage::CExchangeStage
func _init() -> void:
	super._init(StageEnums.EStageId.STAGE_EXCHANGE, 2)
	offered_items_a = []
	offered_items_b = []
	confirmed_a = false
	confirmed_b = false
	exchange_completed = false


# @orig_method: 0x00845EC3 CExchangeStage::~CExchangeStage
func on_leave() -> void:
	offered_items_a.clear()
	offered_items_b.clear()
	confirmed_a = false
	confirmed_b = false
	super.on_leave()


func add_offer(side: int, item_id: int) -> void:
	if side == 0:
		offered_items_a.append(item_id)
		confirmed_a = false
	else:
		offered_items_b.append(item_id)
		confirmed_b = false


func confirm_exchange(side: int) -> bool:
	if side == 0:
		confirmed_a = true
	else:
		confirmed_b = true
	if confirmed_a and confirmed_b:
		exchange_completed = true
		return true
	return false
