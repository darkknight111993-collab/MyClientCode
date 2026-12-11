# @orig_class: CSkillTable
# @status: done
class_name SkillTable
extends RefCounted

var skills: Dictionary = {}


# @orig_method: 0x009C6043 CSkillTable::CSkillTable
func _init() -> void:
	skills = {}


# @orig_method: 0x009C624C CSkillTable::~CSkillTable
func dispose() -> void:
	skills.clear()


func register_skill(skill_id: int, spec: Dictionary) -> void:
	skills[skill_id] = spec.duplicate(true)


func get_skill(skill_id: int) -> Dictionary:
	return skills.get(skill_id, {})
