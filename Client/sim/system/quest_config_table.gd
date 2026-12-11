# @orig_class: CQuestConfigTable
# @status: done
class_name QuestConfigTable
extends RefCounted

var quests: Dictionary = {}


# @orig_method: 0x00923D8C CQuestConfigTable::CQuestConfigTable
func _init() -> void:
	quests = {}


# @orig_method: 0x00923EC2 CQuestConfigTable::~CQuestConfigTable
func dispose() -> void:
	quests.clear()


func register_quest(quest_id: int, config: Dictionary) -> void:
	quests[quest_id] = config.duplicate(true)


func get_quest(quest_id: int) -> Dictionary:
	return quests.get(quest_id, {})
