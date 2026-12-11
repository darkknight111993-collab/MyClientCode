# @orig_class: CRPGSkillRectNuclearBombBoss
# @status: done
class_name RPGSkillRectNuclearBombBoss
extends RefCounted

const SKILL_TYPE: int = 12
const SKILL_TABLE_PARAM_COL: int = 2

var skill_type: int = SKILL_TYPE
var skill_slot: int = -1
var cooldown_state: int = 0
var origin_x: int = 0
var origin_y: int = 0
var rect_param_x: int = 0
var rect_param_y: int = 0
var caster_id: int = 0
var rect_flag: int = -1


# @orig_method: 0x007EDF15 CRPGSkillRectNuclearBombBoss::CRPGSkillRectNuclearBombBoss
func _init() -> void:
	skill_type = SKILL_TYPE
	skill_slot = -1
	cooldown_state = 0
	origin_x = 0
	origin_y = 0
	rect_param_x = 0
	rect_param_y = 0
	caster_id = 0
	rect_flag = -1


# @orig_method: 0x007EE61F CRPGSkillRectNuclearBombBoss::Clone
func clone() -> RPGSkillRectNuclearBombBoss:
	var copy: RPGSkillRectNuclearBombBoss = RPGSkillRectNuclearBombBoss.new()
	copy.skill_type = skill_type
	copy.skill_slot = skill_slot
	copy.cooldown_state = cooldown_state
	copy.origin_x = origin_x
	copy.origin_y = origin_y
	copy.rect_param_x = rect_param_x
	copy.rect_param_y = rect_param_y
	copy.caster_id = caster_id
	copy.rect_flag = rect_flag
	return copy


# @orig_method: 0x007ED04B CRPGSkillRectNuclearBombBoss::Prepare
func prepare(
	p_caster_id: int,
	p_origin_x: int,
	p_origin_y: int,
	p_rect_x: int,
	p_rect_y: int
) -> bool:
	caster_id = GameObject.s32(p_caster_id)
	origin_x = GameObject.s32(p_origin_x)
	origin_y = GameObject.s32(p_origin_y)
	rect_param_x = GameObject.s32(p_rect_x)
	rect_param_y = GameObject.s32(p_rect_y)
	return true


# @orig_method: 0x009C2B1A CRPGSkillRectNuclearBombBoss::Serialize
func serialize() -> Array[int]:
	return [
		caster_id & 0xFFFFFFFF,
		origin_x & 0xFFFFFFFF,
		origin_y & 0xFFFFFFFF,
		rect_param_x & 0xFFFFFFFF,
		rect_param_y & 0xFFFFFFFF,
		rect_flag & 0xFF,
	]


# @orig_method: 0x007ECD9A CRPGSkillRectNuclearBombBoss::GetSkillTableParam
func get_skill_table_param(level: int, skill_table: RefCounted = null) -> int:
	if skill_table != null and skill_table.has_method("get_param"):
		return int(skill_table.call("get_param", skill_type, SKILL_TABLE_PARAM_COL, level))
	return 0
