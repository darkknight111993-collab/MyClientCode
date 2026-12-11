# @orig_class: CIDSlot
# @status: done
class_name IDSlot
extends UIDialog

var slot_index: int = 0
var occupant_name: String = ""
var team_color: int = GameplayEnums.ETeamColor.TEAM_RED
var char_id: int = GameplayEnums.ECharacterId.CHAR_C00
var is_host: bool = false
var is_ready: bool = false
var is_closed: bool = false
var is_ai: bool = false


# @orig_method: 0x00651BA7 CIDSlot::CIDSlot
func _init(p_slot: int = 0) -> void:
	super._init()
	slot_index = p_slot
	occupant_name = ""
	team_color = GameplayEnums.ETeamColor.TEAM_RED if p_slot % 2 == 0 else GameplayEnums.ETeamColor.TEAM_BLUE
	char_id = GameplayEnums.ECharacterId.CHAR_C00
	is_host = false
	is_ready = false
	is_closed = false
	is_ai = false


func assign_player(p_name: String, p_char_id: int = 0, p_host: bool = false, p_ai: bool = false) -> void:
	occupant_name = p_name
	char_id = p_char_id
	is_host = p_host
	is_ai = p_ai
	is_ready = p_host or p_ai
	is_closed = false


func clear_slot() -> void:
	occupant_name = ""
	is_host = false
	is_ready = false
	is_ai = false


func is_occupied() -> bool:
	return not occupant_name.is_empty()
