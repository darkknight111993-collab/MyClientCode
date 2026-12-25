# @orig_class: CUserItemMan
# @c_ref: code_0499.c sub_8C07AC (TSingleton<CUserItemMan> dword_E60814; strings 0xC78B18 "fxstovi.ini", 0xC78B0C "fxstovs.ini")
# TODO_VERIFY: fxstovi.ini / fxstovs.ini are MISSING_ASSET in assets_compact.txt; stub keeps Dictionary records
# @status: done
class_name UserItemMan
extends RefCounted

const INI_STOVI: String = "fxstovi.ini"
const INI_STOVS: String = "fxstovs.ini"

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
