# @orig_class: CQuestStringMan
# @status: done
class_name QuestStringMan
extends RefCounted

var strings: Dictionary = {}


# @orig_method: 0x009D3857 CQuestStringMan::CQuestStringMan
func _init() -> void:
	strings = {}


# @orig_method: 0x009D376D CQuestStringMan::~CQuestStringMan
func dispose() -> void:
	strings.clear()


func set_string(string_id: int, text: String) -> void:
	strings[string_id] = text


func get_string(string_id: int) -> String:
	return String(strings.get(string_id, ""))
