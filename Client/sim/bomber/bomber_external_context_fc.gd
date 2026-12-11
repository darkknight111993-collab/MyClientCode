# @orig_class: CBomberExternalContextFC
# @status: done
class_name BomberExternalContextFC
extends IBomberExternalContext

var game_info: Variant = null


# @orig_method: 0x004B81DB CBomberExternalContextFC::CBomberExternalContextFC
func _init(p_game_info: Variant = null) -> void:
	game_info = p_game_info


func _get_slot(player_idx: int) -> Dictionary:
	if player_idx < 0 or game_info == null:
		return {}
	if game_info is Array:
		var arr: Array = game_info as Array
		if player_idx < arr.size() and arr[player_idx] is Dictionary:
			return arr[player_idx] as Dictionary
		return {}
	if game_info is Dictionary:
		var d: Dictionary = game_info as Dictionary
		var slots: Variant = d.get("slots", null)
		if slots is Array and player_idx < (slots as Array).size():
			var item: Variant = (slots as Array)[player_idx]
			if item is Dictionary:
				return item as Dictionary
		if d.has(player_idx) and d[player_idx] is Dictionary:
			return d[player_idx] as Dictionary
		return {}
	if game_info is Object and (game_info as Object).has_method("get_player_slot"):
		var res: Variant = (game_info as Object).call("get_player_slot", player_idx)
		if res is Dictionary:
			return res as Dictionary
	return {}


# @orig_method: 0x004B822D CBomberExternalContextFC::GetEquipSlotA
func get_equip_slot_a(player_idx: int, slot_idx: int) -> int:
	var slot: Dictionary = _get_slot(player_idx)
	var eq: Variant = slot.get("equip_a", null)
	if eq is Array and slot_idx >= 0 and slot_idx < (eq as Array).size():
		return int((eq as Array)[slot_idx])
	return 0


# @orig_method: 0x004B8239 CBomberExternalContextFC::GetEquipSlotB
func get_equip_slot_b(player_idx: int, slot_idx: int) -> int:
	var slot: Dictionary = _get_slot(player_idx)
	var eq: Variant = slot.get("equip_b", null)
	if eq is Array and slot_idx >= 0 and slot_idx < (eq as Array).size():
		return int((eq as Array)[slot_idx])
	return 0


# @orig_method: 0x004B8245 CBomberExternalContextFC::GetCharCode
func get_char_code(player_idx: int) -> int:
	return int(_get_slot(player_idx).get("char_code", 0))


# @orig_method: 0x004B8251 CBomberExternalContextFC::GetUserPtr
func get_user_ptr(player_idx: int) -> int:
	return int(_get_slot(player_idx).get("user_ptr", 0))


# @orig_method: 0x004B825D CBomberExternalContextFC::GetSlotField112
func get_slot_field_112(player_idx: int) -> int:
	return int(_get_slot(player_idx).get("slot_112", 0))


# @orig_method: 0x004B8269 CBomberExternalContextFC::GetSlotField496
func get_slot_field_496(player_idx: int) -> int:
	return int(_get_slot(player_idx).get("slot_496", 0))


# @orig_method: 0x004B8275 CBomberExternalContextFC::GetSlotField508
func get_slot_field_508(player_idx: int) -> int:
	return int(_get_slot(player_idx).get("slot_508", 0))


# @orig_method: 0x004B8281 CBomberExternalContextFC::GetSlotField520
func get_slot_field_520(player_idx: int) -> int:
	return int(_get_slot(player_idx).get("slot_520", 0))


# @orig_method: 0x004B828D CBomberExternalContextFC::GetPlayerName
func get_player_name(player_idx: int) -> String:
	var slot: Dictionary = _get_slot(player_idx)
	return str(slot.get("name", slot.get("player_name", "")))
