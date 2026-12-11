# @orig_class: CRPGSkillBombMissile
# @status: done
class_name RPGSkillBombMissile
extends RefCounted

const SKILL_TYPE: int = 5
const SKILL_TABLE_PARAM_COL: int = 2

var skill_type: int = SKILL_TYPE
var skill_slot: int = -1
var cooldown_state: int = 0
var missile_id: int = 0
var owner_slot: int = 0
var power: int = 0
var grid_row: int = 0
var grid_col: int = 0
var dir: int = 0
var caster_id: int = 0


# @orig_method: 0x007EDC4F CRPGSkillBombMissile::CRPGSkillBombMissile
func _init() -> void:
	skill_type = SKILL_TYPE
	skill_slot = -1
	cooldown_state = 0
	missile_id = 0
	owner_slot = 0
	power = 0
	grid_row = 0
	grid_col = 0
	dir = 0
	caster_id = 0


# @orig_method: 0x007EE4B3 CRPGSkillBombMissile::Clone
func clone() -> RPGSkillBombMissile:
	var copy: RPGSkillBombMissile = RPGSkillBombMissile.new()
	copy.skill_type = skill_type
	copy.skill_slot = skill_slot
	copy.cooldown_state = cooldown_state
	copy.missile_id = missile_id
	copy.owner_slot = owner_slot
	copy.power = power
	copy.grid_row = grid_row
	copy.grid_col = grid_col
	copy.dir = dir
	copy.caster_id = caster_id
	return copy


# @orig_method: 0x007ECBDD CRPGSkillBombMissile::Prepare
func prepare(p_caster_id: int, p_row: int, p_col: int, p_dir: int) -> bool:
	caster_id = GameObject.s32(p_caster_id)
	grid_row = GameObject.s32(p_row)
	grid_col = GameObject.s32(p_col)
	dir = p_dir & 0xFF
	return true


# @orig_method: 0x009C28F8 CRPGSkillBombMissile::Serialize
func serialize() -> Array[int]:
	return [
		caster_id & 0xFFFFFFFF,
		missile_id & 0xFFFF,
		owner_slot & 0xFFFF,
		power & 0xFFFF,
		grid_row & 0xFFFF,
		grid_col & 0xFFFF,
		dir & 0xFF,
	]


# @orig_method: 0x007ECC24 CRPGSkillBombMissile::GetSkillTableParam
func get_skill_table_param(level: int, skill_table: RefCounted = null) -> int:
	if skill_table != null and skill_table.has_method("get_param"):
		return int(skill_table.call("get_param", skill_type, SKILL_TABLE_PARAM_COL, level))
	return 0
