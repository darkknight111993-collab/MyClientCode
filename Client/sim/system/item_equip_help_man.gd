# @orig_class: CItemEquipHelpMan
# @status: done
class_name ItemEquipHelpMan
extends RefCounted

var help_entries: Dictionary = {}


# @orig_method: 0x00893F0D CItemEquipHelpMan::CItemEquipHelpMan
func _init() -> void:
	help_entries = {}


func set_help_text(slot_id: int, help_text: String) -> void:
	help_entries[slot_id] = help_text


func get_help_text(slot_id: int) -> String:
	return String(help_entries.get(slot_id, ""))
