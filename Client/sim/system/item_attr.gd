# @orig_class: CItemAttr
# @status: done
class_name ItemAttr
extends RefCounted

const PARAM_COUNT: int = 5

var item_id: int = AssetEnums.EItemCode.ITEM_BOMB
var item_type: int = GameplayEnums.EItemEffectType.ITEM_EFFECT_BOMB_COUNT
var duration_ms: int = -1
var stack_limit: int = 1
var equip_slot: int = -1
var metadata: Dictionary = {}

# Exact CItemAttr fields loaded by CItemResourceMan::Load (sub_89F3DE, ca_part2.c:70228-70266):
# - code (+20, 64 bytes): logical code string (e.g. "Item/ItemBubble", "Item/Shoe")
# - template_name (+84, 64 bytes): sprite/template key (e.g. "Item/Bomb", "Item/Shoe")
# - drop_rate (+148, values[0]): base drop weight in 32768-slot LUT
# - charges (+160, values[1]): stack/charge count or type flag
# - group (+172, values[2]): effect dispatch group (sub_89CAC8 / sub_89BDEA)
# - params (+184..+232, values[3..7]): 5 signed 32-bit parameters (including values[7] at +260 from base)
var code: String = ""
var template_name: String = ""
var drop_rate: int = 0
var charges: int = 0
var group: int = 0
var params: Array[int] = [0, 0, 0, 0, 0]


# @orig_method: 0x0089ED14 CItemAttr::CItemAttr
func _init(p_item_id: int = AssetEnums.EItemCode.ITEM_BOMB, p_type: int = GameplayEnums.EItemEffectType.ITEM_EFFECT_BOMB_COUNT) -> void:
	item_id = p_item_id
	item_type = p_type
	duration_ms = -1
	stack_limit = 1
	equip_slot = -1
	metadata = {}
	code = ""
	template_name = ""
	drop_rate = 0
	charges = 0
	group = 0
	params = [0, 0, 0, 0, 0]


# @orig_method: 0x0089EBDE CItemAttr::~CItemAttr
func dispose() -> void:
	metadata.clear()
	params = [0, 0, 0, 0, 0]


func set_values(vals: Array) -> void:
	drop_rate = int(vals[0]) if vals.size() > 0 else 0
	charges = int(vals[1]) if vals.size() > 1 else 0
	group = int(vals[2]) if vals.size() > 2 else 0
	params = [0, 0, 0, 0, 0]
	for i in range(PARAM_COUNT):
		var vi: int = i + 3
		params[i] = int(vals[vi]) if vi < vals.size() else 0
	stack_limit = maxi(charges, 1)


func get_param(param_idx: int) -> int:
	if param_idx < 0 or param_idx >= params.size():
		return 0
	return params[param_idx]


func get_values() -> Array[int]:
	return [
		drop_rate,
		charges,
		group,
		params[0],
		params[1],
		params[2],
		params[3],
		params[4],
	]


func to_dict() -> Dictionary:
	return {
		"id": item_id,
		"code": item_id,
		"code_str": code,
		"name": template_name,
		"template": template_name,
		"drop_rate": drop_rate,
		"charges": charges,
		"group": group,
		"p3": params[0],
		"p4": params[1],
		"p5": params[2],
		"p6": params[3],
		"p7": params[4],
		"params": params.duplicate(),
		"values": get_values(),
	}
