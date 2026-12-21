# @orig_class: CQuestAttachWnd
# @c_ref: myinfo_dialog_matrix.md (CQuestAttachWnd)
# @status: done
class_name QuestAttachWnd
extends UIDialog

var attached_quest_id: int = -1
var game_slot: GameSlot = null


# @c_ref: CQuestAttachWnd::CQuestAttachWnd
func _init() -> void:
	super._init()
	attached_quest_id = -1
	game_slot = GameSlot.new(0)


func attach_quest(p_quest_id: int) -> void:
	attached_quest_id = p_quest_id
