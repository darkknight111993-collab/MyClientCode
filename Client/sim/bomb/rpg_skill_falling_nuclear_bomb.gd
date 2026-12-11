# @orig_class: CRPGSkillFallingNuclearBomb
# @status: done
class_name RPGSkillFallingNuclearBomb
extends RefCounted

const SKILL_TYPE: int = 3
const SKILL_TABLE_PARAM_COL: int = 2
const SKILL_TABLE_RANGE_COL: int = 4

var skill_type: int = SKILL_TYPE
var skill_slot: int = -1
var cooldown_state: int = 0
var target_col: int = 0
var target_row: int = 0
var caster_id: int = 0


# @orig_method: 0x007EDB7A CRPGSkillFallingNuclearBomb::CRPGSkillFallingNuclearBomb
func _init() -> void:
	skill_type = SKILL_TYPE
	skill_slot = -1
	cooldown_state = 0
	target_col = 0
	target_row = 0
	caster_id = 0


# @orig_method: 0x007EE44B CRPGSkillFallingNuclearBomb::Clone
func clone() -> RPGSkillFallingNuclearBomb:
	var copy: RPGSkillFallingNuclearBomb = RPGSkillFallingNuclearBomb.new()
	copy.skill_type = skill_type
	copy.skill_slot = skill_slot
	copy.cooldown_state = cooldown_state
	copy.target_col = target_col
	copy.target_row = target_row
	copy.caster_id = caster_id
	return copy


# @orig_method: 0x007ECB48 CRPGSkillFallingNuclearBomb::GetCastRange
func get_cast_range(level: int, skill_table: RefCounted = null) -> int:
	if skill_table != null and skill_table.has_method("get_param"):
		return int(skill_table.call("get_param", skill_type, SKILL_TABLE_RANGE_COL, level))
	return 0


# @orig_method: 0x007ECE71 CRPGSkillFallingNuclearBomb::Prepare
func prepare(
	p_caster_id: int,
	col: int,
	row: int,
	dir: int,
	cast_range: int,
	map_cols: int,
	map_rows: int
) -> bool:
	var out_col: int = GameObject.s32(col)
	var out_row: int = GameObject.s32(row)
	match dir:
		0:
			out_col -= cast_range
		1:
			out_row -= cast_range
		2:
			out_col += cast_range
		3:
			out_row += cast_range
	if out_col < 0 or out_col >= map_cols or out_row < 0 or out_row >= map_rows:
		return false
	target_col = out_col
	target_row = out_row
	caster_id = GameObject.s32(p_caster_id)
	return true


# @orig_method: 0x007ECB1A CRPGSkillFallingNuclearBomb::Serialize
func serialize() -> Array[int]:
	return [
		caster_id & 0xFFFFFFFF,
		target_col & 0xFFFF,
		target_row & 0xFFFF,
	]


# @orig_method: 0x007ECB26 CRPGSkillFallingNuclearBomb::GetSkillTableParam
func get_skill_table_param(level: int, skill_table: RefCounted = null) -> int:
	if skill_table != null and skill_table.has_method("get_param"):
		return int(skill_table.call("get_param", skill_type, SKILL_TABLE_PARAM_COL, level))
	return 0
