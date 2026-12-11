# @orig_class: CQuestDialog
# @status: done
class_name QuestDialog
extends UIDialog

var quest_id: int = -1
var quest_title: String = ""
var accepted: bool = false


# @orig_method: 0x0060135E CQuestDialog::CQuestDialog
func _init() -> void:
	super._init()
	quest_id = -1
	quest_title = ""
	accepted = false


func offer_quest(p_id: int, p_title: String) -> void:
	quest_id = p_id
	quest_title = p_title
	accepted = false
	create({"modal": true}, true)


func confirm_accept(log: UserQuestLog, goal_count: int = 3, reward_lucci: int = 300) -> bool:
	if log == null or quest_id < 0:
		return false
	log.accept_quest(quest_id, quest_title, goal_count, reward_lucci, false)
	accepted = true
	close()
	return true
