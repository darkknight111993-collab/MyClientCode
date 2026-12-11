# @orig_class: CRpgSkillDirBomb
# @status: done
class_name RpgSkillDirBomb
extends RefCounted

const SKILL_TYPE: int = 0
const SKILL_TABLE_PARAM_COL: int = 2

var skill_type: int = SKILL_TYPE
var skill_slot: int = -1
var cooldown_state: int = 0
var dir: int = 3
var grid_row: int = 0
var grid_col: int = 0
var caster_id: int = 0


# @orig_method: 0x007EDA4A CRpgSkillDirBomb::CRpgSkillDirBomb
func _init() -> void:
	skill_type = SKILL_TYPE
	skill_slot = -1
	cooldown_state = 0
	dir = 3
	grid_row = 0
	grid_col = 0
	caster_id = 0


# @orig_method: 0x007EE3AF CRpgSkillDirBomb::Clone
func clone() -> RpgSkillDirBomb:
	var copy: RpgSkillDirBomb = RpgSkillDirBomb.new()
	copy.skill_type = skill_type
	copy.skill_slot = skill_slot
	copy.cooldown_state = cooldown_state
	copy.dir = dir
	copy.grid_row = grid_row
	copy.grid_col = grid_col
	copy.caster_id = caster_id
	return copy


# @orig_method: 0x007EC9FB CRpgSkillDirBomb::Prepare
func prepare(p_caster_id: int, p_dir: int, p_row: int, p_col: int) -> bool:
	caster_id = GameObject.s32(p_caster_id)
	dir = p_dir & 0xFF
	grid_row = GameObject.s32(p_row)
	grid_col = GameObject.s32(p_col)
	return true


# @orig_method: 0x009C26AF CRpgSkillDirBomb::Serialize
func serialize() -> Array[int]:
	return [
		caster_id & 0xFFFFFFFF,
		dir & 0xFF,
		grid_row & 0xFFFF,
		grid_col & 0xFFFF,
	]


# @orig_method: 0x007ECA42 CRpgSkillDirBomb::GetSkillTableParam
func get_skill_table_param(level: int, skill_table: RefCounted = null) -> int:
	if skill_table != null and skill_table.has_method("get_param"):
		return int(skill_table.call("get_param", skill_type, SKILL_TABLE_PARAM_COL, level))
	return 0
