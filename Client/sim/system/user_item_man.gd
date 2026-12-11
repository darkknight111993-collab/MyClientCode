# @orig_class: CUserItemMan
# @status: done
class_name UserItemMan
extends RefCounted

var owned_items: Dictionary = {}


# @orig_method: 0x008C07AC CUserItemMan::CUserItemMan
func _init() -> void:
	owned_items = {}


# @orig_method: 0x008C0623 CUserItemMan::~CUserItemMan
func dispose() -> void:
	owned_items.clear()


func set_item_record(serial_id: int, item_id: int, quantity: int = 1) -> void:
	owned_items[serial_id] = {"item_id": item_id, "quantity": maxi(quantity, 0)}


func get_item_record(serial_id: int) -> Dictionary:
	return owned_items.get(serial_id, {})
