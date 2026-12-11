# @orig_class: CGOLobbySquareQuestNpc
# @status: done
class_name GOLobbySquareQuestNpc
extends GOSquareObject

var npc_quest_ids: Array[int] = []
var has_available_quest: bool = true


# @orig_method: 0x004BE46B CGOLobbySquareQuestNpc::CGOLobbySquareQuestNpc
func _init(p_id: int = 200, p_title: String = "Quest Guide") -> void:
	super._init(p_id, p_title)
	npc_quest_ids = []
	has_available_quest = true


func register_quest(quest_id: int) -> void:
	if not npc_quest_ids.has(quest_id):
		npc_quest_ids.append(quest_id)
		has_available_quest = true
