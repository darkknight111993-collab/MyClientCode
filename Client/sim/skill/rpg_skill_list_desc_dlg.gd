# @orig_class: CRPGSkillListDescDlg
# @c_ref: game_screen_matrix.md (CRPGSkillListDescDlg)
# @status: done
class_name RPGSkillListDescDlg
extends UIDialog

var skill_descriptions: Array[Dictionary] = []


func set_skill_descriptions(p_list: Array[Dictionary]) -> void:
	skill_descriptions = p_list.duplicate(true)
