# @orig_class: CGOLobbySquareQuestNpc
# @c_ref: sub_4BE46B / sub_4BE4E6 (bomber_tree_matrix.md case 7 extends CGOLobbySquareBomber)
# @status: done
class_name GOLobbySquareQuestNpc
extends GOLobbySquareBomber

var object_id: int = 200
var title: String = "Quest Guide"
var npc_quest_ids: Array[int] = []
var has_available_quest: bool = true


# @orig_method: 0x004BE46B CGOLobbySquareQuestNpc::CGOLobbySquareQuestNpc
func _init(p_id: int = 200, p_title: String = "Quest Guide") -> void:
	super._init()
	object_id = p_id
	title = p_title
	npc_quest_ids = []
	has_available_quest = true


# @orig_method: 0x004BE4E6 CGOLobbySquareQuestNpc::~CGOLobbySquareQuestNpc
func dispose() -> void:
	npc_quest_ids.clear()
	has_available_quest = false
	super.dispose()


func register_quest(quest_id: int) -> void:
	if not npc_quest_ids.has(quest_id):
		npc_quest_ids.append(quest_id)
		has_available_quest = true
