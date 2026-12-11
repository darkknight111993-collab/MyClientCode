# @orig_class: CUserInventoryMan
# @status: done
class_name UserInventoryMan
extends RefCounted

var items: Dictionary = {}
var equipped_by_slot: Dictionary = {}


# @orig_method: 0x008BA9DF CUserInventoryMan::CUserInventoryMan
func _init() -> void:
	items = {}
	equipped_by_slot = {}


# @orig_method: 0x008BABC9 CUserInventoryMan::~CUserInventoryMan
func dispose() -> void:
	items.clear()
	equipped_by_slot.clear()


func add_item(item_id: int, count: int = 1) -> void:
	if count <= 0:
		return
	items[item_id] = int(items.get(item_id, 0)) + count


func consume_item(item_id: int, count: int = 1) -> bool:
	var cur: int = int(items.get(item_id, 0))
	if count <= 0 or cur < count:
		return false
	var rem: int = cur - count
	if rem == 0:
		items.erase(item_id)
	else:
		items[item_id] = rem
	return true


func equip(slot_id: int, item_id: int) -> bool:
	if not items.has(item_id):
		return false
	equipped_by_slot[slot_id] = item_id
	return true
