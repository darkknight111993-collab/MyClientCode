# @orig_class: CGameItemMan
# @status: done
class_name GameItemMan
extends ItemMan

var drop_weights: Dictionary = {}


# @orig_method: 0x00889DA8 CGameItemMan::CGameItemMan
func _init() -> void:
	super._init()
	drop_weights = {}


# @orig_method: 0x00889DE0 CGameItemMan::~CGameItemMan
func dispose() -> void:
	drop_weights.clear()
	super.dispose()


func set_drop_weight(item_id: int, weight: int) -> void:
	drop_weights[item_id] = maxi(weight, 0)


func get_drop_weight(item_id: int) -> int:
	return int(drop_weights.get(item_id, 0))
