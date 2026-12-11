# @orig_class: CItemAttr
# @status: done
class_name ItemAttr
extends RefCounted

var item_id: int = AssetEnums.EItemCode.ITEM_BOMB
var item_type: int = GameplayEnums.EItemEffectType.ITEM_EFFECT_BOMB_COUNT
var duration_ms: int = -1
var stack_limit: int = 1
var equip_slot: int = -1
var metadata: Dictionary = {}


# @orig_method: 0x0089ED14 CItemAttr::CItemAttr
func _init(p_item_id: int = AssetEnums.EItemCode.ITEM_BOMB, p_type: int = GameplayEnums.EItemEffectType.ITEM_EFFECT_BOMB_COUNT) -> void:
	item_id = p_item_id
	item_type = p_type
	duration_ms = -1
	stack_limit = 1
	equip_slot = -1
	metadata = {}


# @orig_method: 0x0089EBDE CItemAttr::~CItemAttr
func dispose() -> void:
	metadata.clear()
