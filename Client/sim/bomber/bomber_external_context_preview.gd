# @orig_class: CBomberExternalContextPreview
# @status: done
class_name BomberExternalContextPreview
extends IBomberExternalContext

var preview_user: Dictionary = {}


# @orig_method: 0x004B85B8 CBomberExternalContextPreview::CBomberExternalContextPreview
func _init(p_preview_user: Dictionary = {}) -> void:
	preview_user = p_preview_user.duplicate(true)


# @orig_method: 0x004B836E CBomberExternalContextPreview::GetEquipSlotA
func get_equip_slot_a(_player_idx: int, _slot_idx: int) -> int:
	return 0


# @orig_method: 0x004B8373 CBomberExternalContextPreview::GetEquipSlotB
func get_equip_slot_b(_player_idx: int, _slot_idx: int) -> int:
	return 0


# @orig_method: 0x004B8378 CBomberExternalContextPreview::GetCharCode
func get_char_code(_player_idx: int) -> int:
	return 0


# @orig_method: 0x004B837D CBomberExternalContextPreview::GetUserPtr
func get_user_ptr(_player_idx: int) -> int:
	return 255


# @orig_method: 0x004B8385 CBomberExternalContextPreview::GetSlotField112
func get_slot_field_112(_player_idx: int) -> int:
	return 0


# @orig_method: 0x004B838A CBomberExternalContextPreview::GetSlotField496
func get_slot_field_496(_player_idx: int) -> int:
	return 0


# @orig_method: 0x004B838F CBomberExternalContextPreview::GetSlotField508
func get_slot_field_508(_player_idx: int) -> int:
	return 0


# @orig_method: 0x004B8394 CBomberExternalContextPreview::GetSlotField520
func get_slot_field_520(_player_idx: int) -> int:
	return 0


# @orig_method: 0x004B8399 CBomberExternalContextPreview::GetPlayerName
func get_player_name(_player_idx: int) -> String:
	return ""
