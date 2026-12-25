# @orig_class: CComponentAddOnSkill
# @c_ref: ca_part1.c:799284-799297 (code_0394.c: sub_7C8271 dtor), 799349-799490 (sub_7C83DB ctor -> sub_7BD32F)
# @status: partial
class_name ComponentAddOnSkill
extends IComponentAddOn

var owner_slot: int = 0
var c_addon_type_id: int = -1 # a7 passed to IComponentAddOn::sub_7BD32F(this, a7)
var c_field_28_ref: Variant = null # this + 28 (released via sub_401BFB in sub_7C8271)
var c_field_36_ref: Variant = null # this + 36 (released via sub_401BFB in sub_7C8271)

# TODO_VERIFY: local skill-slot & aura helpers (native skill containers at this+40/+56/+72 destroyed by sub_7C78C3/sub_7C7822/sub_7C8219).
var equipped_skills: Array[RpgSkill] = []
var active_aura: GOSkillContinueEffect = null


# @orig_method: 0x007C83DB CComponentAddOnSkill::CComponentAddOnSkill
# @c_ref: ca_part1.c:799349-799490 (sub_7C83DB)
func _init(p_slot: int = 0, p_addon_type_id: int = -1) -> void:
	super._init("CComponentAddOnSkill")
	owner_slot = p_slot
	c_addon_type_id = p_addon_type_id
	c_field_28_ref = null
	c_field_36_ref = null
	equipped_skills = []
	active_aura = GOSkillContinueEffect.new()


# @orig_method: 0x007C8271 CComponentAddOnSkill::~CComponentAddOnSkill
# @c_ref: ca_part1.c:799284-799297 (sub_7C8271)
func dispose() -> void:
	equipped_skills.clear()
	active_aura = null
	c_field_28_ref = null
	c_field_36_ref = null


# @c_ref: ca_part1.c:sub_7C73E7 (vtable+20) -> sub_7C6E46: opcodes 541 (sub_7C2091), 542 (sub_7C66BD), 543 (sub_7C44B2)
const PKT_SKILL_541: int = 541
const PKT_SKILL_542: int = 542
const PKT_SKILL_543: int = 543

# @c_ref: ca_part1.c:sub_7C73DC (vtable+8) -> sub_7C6D8C: delayed skill queue at this[15]
# Each item: {"delay_ticks": int (v4[4]), "target_id": int (v4[3]), "skill_ref": Variant (v4+5), "arg_x": int (v4[8]), "arg_y": int (v4[7])}
var pending_delayed_skills: Array[Dictionary] = []
var executed_skill_events: Array[Dictionary] = []
var handled_skill_packets: Array[Dictionary] = []
var execute_delayed_skill_cb: Callable = Callable() # TODO_VERIFY: sub_7C3043 full skill target execution


# @orig_method: 0x007C73E7 CComponentAddOnSkill::OnPacket (vtable+20) -> sub_7C6E46
# @c_ref: ca_part1.c:sub_7C73E7 / sub_7C6E46 (opcodes 541/542/543)
func handle_skill_packet(opcode: int, payload: Dictionary = {}) -> bool:
	if opcode != PKT_SKILL_541 and opcode != PKT_SKILL_542 and opcode != PKT_SKILL_543:
		return false
	handled_skill_packets.append({
		"opcode": opcode,
		"payload": payload.duplicate(),
	})
	return true


func enqueue_delayed_skill(target_id: int, delay_ticks: int, skill_ref: Variant = null, arg_x: int = 0, arg_y: int = 0) -> void:
	pending_delayed_skills.append({
		"target_id": target_id,
		"delay_ticks": delay_ticks,
		"skill_ref": skill_ref,
		"arg_x": arg_x,
		"arg_y": arg_y,
	})


# @orig_method: 0x007C73DC CComponentAddOnSkill::Step (vtable+8) -> sub_7C6D8C
# @c_ref: ca_part1.c:sub_7C6D8C: decrements v4[4] if > 0; triggers when 0 (either already 0 or reached 0)
func step_delayed_queue_c() -> int:
	var fired: int = 0
	var remaining: Array[Dictionary] = []
	for entry: Dictionary in pending_delayed_skills:
		var ticks: int = int(entry.get("delay_ticks", 0))
		var should_fire: bool = (ticks == 0)
		if ticks > 0:
			ticks -= 1
			entry["delay_ticks"] = ticks
			should_fire = (ticks == 0)
		if should_fire:
			executed_skill_events.append(entry)
			if execute_delayed_skill_cb.is_valid():
				execute_delayed_skill_cb.call(
					int(entry.get("target_id", -1)),
					entry.get("skill_ref", null),
					int(entry.get("arg_x", 0)),
					int(entry.get("arg_y", 0))
				)
			fired += 1
		else:
			remaining.append(entry)
	pending_delayed_skills = remaining
	return fired


# TODO_VERIFY: local helper (NOT ctor 0x007C83DB).
func equip_skill(skill: RpgSkill) -> void:
	if skill != null and not equipped_skills.has(skill):
		equipped_skills.append(skill)


func cast_slot(idx: int, caster: GOBomber, target: Variant = null) -> bool:
	if idx < 0 or idx >= equipped_skills.size():
		return false
	var ok: bool = equipped_skills[idx].cast(caster, target)
	if ok and caster != null and active_aura != null:
		active_aura.start_continue(equipped_skills[idx].skill_id, caster.pos_x, caster.pos_y, equipped_skills[idx].duration_ticks)
	return ok


func step_all(caster: GOBomber = null) -> void:
	step_delayed_queue_c()
	for sk: RpgSkill in equipped_skills:
		sk.step_skill()
	if active_aura != null and active_aura.is_valid:
		if caster != null:
			active_aura.set_pos(caster.pos_x, caster.pos_y)
		active_aura.step_continue()


func step_addon(_delta_ms: int) -> void:
	step_all()

