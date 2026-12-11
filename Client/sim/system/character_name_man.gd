# @orig_class: CCharacterNameMan
# @status: done
class_name CharacterNameMan
extends RefCounted

var names_by_id: Dictionary = {}


# @orig_method: 0x00652B84 CCharacterNameMan::CCharacterNameMan
func _init() -> void:
	names_by_id = {}


# @orig_method: 0x00652CD6 CCharacterNameMan::~CCharacterNameMan
func dispose() -> void:
	names_by_id.clear()


func set_character_name(char_id: int, char_name: String) -> void:
	names_by_id[char_id] = char_name


func get_character_name(char_id: int = GameplayEnums.ECharacterId.CHAR_C00) -> String:
	return String(names_by_id.get(char_id, ""))
