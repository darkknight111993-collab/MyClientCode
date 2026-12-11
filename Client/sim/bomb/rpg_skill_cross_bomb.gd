# @orig_class: CRpgSkillCrossBomb
# @status: done
class_name RpgSkillCrossBomb
extends RefCounted

const SKILL_TYPE: int = 1
const SKILL_TABLE_PARAM_COL: int = 2

var skill_type: int = SKILL_TYPE
var skill_slot: int = -1
var cooldown_state: int = 0
var grid_row: int = 0
var grid_col: int = 0
var caster_id: int = 0


# @orig_method: 0x007EDAB0 CRpgSkillCrossBomb::CRpgSkillCrossBomb
func _init() -> void:
	skill_type = SKILL_TYPE
	skill_slot = -1
	cooldown_state = 0
	grid_row = 0
	grid_col = 0
	caster_id = 0


# @orig_method: 0x007EE3E3 CRpgSkillCrossBomb::Clone
func clone() -> RpgSkillCrossBomb:
	var copy: RpgSkillCrossBomb = RpgSkillCrossBomb.new()
	copy.skill_type = skill_type
	copy.skill_slot = skill_slot
	copy.cooldown_state = cooldown_state
	copy.grid_row = grid_row
	copy.grid_col = grid_col
	copy.caster_id = caster_id
	return copy


# @orig_method: 0x007ECA64 CRpgSkillCrossBomb::Prepare
func prepare(p_caster_id: int, p_row: int, p_col: int) -> bool:
	caster_id = GameObject.s32(p_caster_id)
	grid_row = GameObject.s32(p_row)
	grid_col = GameObject.s32(p_col)
	return true


# @orig_method: 0x007ECA91 CRpgSkillCrossBomb::Serialize
func serialize() -> Array[int]:
	return [
		caster_id & 0xFFFFFFFF,
		grid_row & 0xFFFF,
		grid_col & 0xFFFF,
	]


# @orig_method: 0x007ECA9D CRpgSkillCrossBomb::GetSkillTableParam
func get_skill_table_param(level: int, skill_table: RefCounted = null) -> int:
	if skill_table != null and skill_table.has_method("get_param"):
		return int(skill_table.call("get_param", skill_type, SKILL_TABLE_PARAM_COL, level))
	return 0
