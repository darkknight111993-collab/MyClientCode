# @orig_class: CTitleWordView
# @c_ref: myinfo_dialog_matrix.md (CTitleWordView)
# @status: done
class_name TitleWordView
extends UIDialog

var title_id: int = -1
var title_word: String = ""
var unlocked: bool = false


# @c_ref: CTitleWordView::CTitleWordView
func _init(p_title_id: int = -1, p_word: String = "", p_unlocked: bool = false) -> void:
	super._init()
	title_id = p_title_id
	title_word = p_word
	unlocked = p_unlocked
