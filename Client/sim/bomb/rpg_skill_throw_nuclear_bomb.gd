# @orig_class: CRPGSkillThrowNuclearBomb
# @status: done
class_name RPGSkillThrowNuclearBomb
extends RefCounted

const SKILL_TYPE: int = 11
const SKILL_TABLE_PARAM_COL: int = 2

var skill_type: int = SKILL_TYPE
var skill_slot: int = -1
var cooldown_state: int = 0
var origin_x: int = 0
var origin_y: int = 0
var target_x: int = 0
var target_y: int = 0
var caster_id: int = 0
var throw_flag: int = -1


# @orig_method: 0x007EDEA8 CRPGSkillThrowNuclearBomb::CRPGSkillThrowNuclearBomb
func _init() -> void:
	skill_type = SKILL_TYPE
	skill_slot = -1
	cooldown_state = 0
	origin_x = 0
	origin_y = 0
	target_x = 0
	target_y = 0
	caster_id = 0
	throw_flag = -1


# @orig_method: 0x007EE5EB CRPGSkillThrowNuclearBomb::Clone
func clone() -> RPGSkillThrowNuclearBomb:
	var copy: RPGSkillThrowNuclearBomb = RPGSkillThrowNuclearBomb.new()
	copy.skill_type = skill_type
	copy.skill_slot = skill_slot
	copy.cooldown_state = cooldown_state
	copy.origin_x = origin_x
	copy.origin_y = origin_y
	copy.target_x = target_x
	copy.target_y = target_y
	copy.caster_id = caster_id
	copy.throw_flag = throw_flag
	return copy


# @orig_method: 0x007ED005 CRPGSkillThrowNuclearBomb::Prepare
func prepare(
	p_caster_id: int,
	p_origin_x: int,
	p_origin_y: int,
	p_target_x: int,
	p_target_y: int
) -> bool:
	caster_id = GameObject.s32(p_caster_id)
	origin_x = GameObject.s32(p_origin_x)
	origin_y = GameObject.s32(p_origin_y)
	target_x = GameObject.s32(p_target_x)
	target_y = GameObject.s32(p_target_y)
	return true


# @orig_method: 0x009C2BB5 CRPGSkillThrowNuclearBomb::Serialize
func serialize() -> Array[int]:
	return [
		caster_id & 0xFFFFFFFF,
		origin_x & 0xFFFFFFFF,
		origin_y & 0xFFFFFFFF,
		target_x & 0xFFFFFFFF,
		target_y & 0xFFFFFFFF,
		throw_flag & 0xFF,
	]


# @orig_method: 0x007ECD6C CRPGSkillThrowNuclearBomb::GetSkillTableParam
func get_skill_table_param(level: int, skill_table: RefCounted = null) -> int:
	if skill_table != null and skill_table.has_method("get_param"):
		return int(skill_table.call("get_param", skill_type, SKILL_TABLE_PARAM_COL, level))
	return 0
