# @orig_class: CQuestDialog
# @c_ref: myinfo_dialog_matrix.md §2.8 (sub_60135E, sub_6012B7)
# @status: done
class_name QuestDialog
extends UIDialog

const BTN_ID_CLOSE: int = 4500
const SPRITE_STAGE: String = "MyInfo/MP_Quest"
const SPRITE_BT_EXIT: String = "MyInfo/MP_BtExit"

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
