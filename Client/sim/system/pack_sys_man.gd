# @orig_class: CPackSysMan
# @status: done
class_name PackSysMan
extends RefCounted

var mounted_packs: Dictionary = {}


# @orig_method: 0x00A375C0 CPackSysMan::CPackSysMan
func _init() -> void:
	mounted_packs = {}


# @orig_method: 0x00A38730 CPackSysMan::~CPackSysMan
func dispose() -> void:
	mounted_packs.clear()


func mount_pack(pack_id: String, entries: Array[String]) -> void:
	mounted_packs[pack_id] = entries.duplicate()


func has_entry(entry_path: String) -> bool:
	for pack_id: String in mounted_packs.keys():
		var list: Array = mounted_packs[pack_id]
		if list.has(entry_path):
			return true
	return false
