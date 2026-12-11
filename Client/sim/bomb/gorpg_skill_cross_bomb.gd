# @orig_class: CGORPGSkillCrossBomb
# @status: done
class_name GORPGSkillCrossBomb
extends GOBomberEffect

const TEMPLATE_NAME: String = "RPG/SkillCrossBomb"


# @orig_method: 0x00576A1B CGORPGSkillCrossBomb::CGORPGSkillCrossBomb
func _init(p_owner: GameObject = null) -> void:
	super._init(p_owner, TEMPLATE_NAME, false)
