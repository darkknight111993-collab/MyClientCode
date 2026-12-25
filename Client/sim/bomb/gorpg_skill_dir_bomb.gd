# @orig_class: CGORPGSkillDirBomb
# @status: done
class_name GORPGSkillDirBomb
extends GOBomberEffect

# @c_ref: ca_part1.c:309410-309426 (sub_576AD5) / Drive fx/ObjectTable "RPG/SkillDirBomb"
const TEMPLATE_NAME: String = "RPG/SkillDirBomb"


# @orig_method: 0x00576AD5 CGORPGSkillDirBomb::CGORPGSkillDirBomb
# @orig_method: 0x00575C52 CGORPGSkillDirBomb::~CGORPGSkillDirBomb
func _init(p_owner: GameObject = null) -> void:
	super._init(p_owner, TEMPLATE_NAME, false)
