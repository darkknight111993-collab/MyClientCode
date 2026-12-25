# @orig_class: CGORPGSkillBombMissile
# @status: done
class_name GORPGSkillBombMissile
extends GOBomberEffect

# @c_ref: ca_part1.c:309315-309331 (sub_576904) / Drive fx/ObjectTable "RPG/SkillBombMissile"
const TEMPLATE_NAME: String = "RPG/SkillBombMissile"


# @orig_method: 0x00576904 CGORPGSkillBombMissile::CGORPGSkillBombMissile
# @orig_method: 0x00575B53 CGORPGSkillBombMissile::~CGORPGSkillBombMissile
func _init(p_owner: GameObject = null) -> void:
	super._init(p_owner, TEMPLATE_NAME, false)
