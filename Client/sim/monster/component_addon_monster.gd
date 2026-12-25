# @orig_class: CComponentAddOnMonster
# @c_ref: ca_part1.c:sub_7BF16D (L790383 ctor, AddOn ID 3), sub_7BF26E (L790429 dispatch to CGONpcObject in CMapScriptStageClear)
# @status: partial
class_name ComponentAddOnMonster
extends IComponentAddOn

const ADDON_ID_MONSTER: int = 3

# Exact fields initialized in ca_part1.c:sub_7BF16D (64B struct):
# this[6] = 1, this[7] = 1, this[10] = -1, this[8..9, 11..15] = 0
var addon_id: int = ADDON_ID_MONSTER
var flag_6: int = 1
var flag_7: int = 1
var field_8: int = 0
var field_9: int = 0
var target_id: int = -1
var field_11: int = 0
var field_12: int = 0
var field_13: int = 0
var field_14: int = 0
var field_15: int = 0
var map_script: MapScriptStageClear = null


# @orig_method: 0x007BF16D CComponentAddOnMonster::CComponentAddOnMonster
func _init() -> void:
	super._init("CComponentAddOnMonster")
	addon_id = ADDON_ID_MONSTER
	flag_6 = 1
	flag_7 = 1
	field_8 = 0
	field_9 = 0
	target_id = -1
	field_11 = 0
	field_12 = 0
	field_13 = 0
	field_14 = 0
	field_15 = 0
	map_script = null


func bind_map_script(p_script: MapScriptStageClear) -> void:
	map_script = p_script


# @orig_method: 0x007BF26E CComponentAddOnMonster::DispatchToNpcObjects
# @c_ref: ca_part1.c:sub_7BF26E (L790429): iterates CMapScriptStageClear::script_objects,
# RTTI-casts to CGONpcObject, and invokes vtable+212(param_a, param_b) if alive/valid.
func dispatch_to_npcs(param_a: int, param_b: int) -> int:
	if map_script == null:
		return 0
	var dispatched: int = 0
	for npc: GONpcObject in map_script.script_objects:
		if npc != null and npc.is_valid and npc.hp > 0:
			npc.on_monster_addon_event(param_a, param_b)
			dispatched += 1
	return dispatched


const PACKET_OP_STAGE_CLEAR_403: int = 403 # sub_7BECA7 -> sub_7BEB68 (byte <= 14 -> sub_75430C)
const STAGE_CLEAR_403_MAX_ID: int = 14 # 0x0E in sub_7BEB68
const MAP_SCRIPT_EVENT_EXPIRE: int = 22 # sub_7BFB48 triggers CMapScriptStageClear event 22

# Legacy compatibility opcodes (NOTE: in C++, sub_7C6E46 opcodes 541-543 belong to CComponentAddOnSkill::sub_7C73E7, retained here for existing MonsterComponent callers)
const PACKET_OP_NPC_541: int = 541
const PACKET_OP_NPC_542: int = 542
const PACKET_OP_NPC_543: int = 543

var owner_stage: RefCounted = null # sub_7BEBB9 -> sub_7BD363
var handled_packet_log: Array[Dictionary] = []
var stage_clear_403_events: Array[int] = []
var script_event_22_log: Array[int] = []


# @orig_method: 0x007BEBB9 CComponentAddOnMonster::BindOwnerStage
# @c_ref: ca_part1.c:sub_7BEBB9 -> sub_7BD363(this, owner) + vtable+4 (sub_7C0997)
func bind_owner_stage(p_owner_stage: RefCounted) -> void:
	owner_stage = p_owner_stage


# @orig_method: 0x007BECA7 CComponentAddOnMonster::OnPacket (vtable+20) -> sub_7BEB68
# @c_ref: ca_part1.c:sub_7BECA7 (opcode == 403 -> sub_7BEB68: byte v3 <= 14 -> CMapScriptStageClear::sub_75430C)
func handle_addon_packet(opcode: int, payload: Dictionary = {}) -> bool:
	if opcode == PACKET_OP_STAGE_CLEAR_403:
		var stage_param: int = int(payload.get("stage_param", payload.get("param_a", -1)))
		if stage_param >= 0 and stage_param <= STAGE_CLEAR_403_MAX_ID:
			stage_clear_403_events.append(stage_param)
			if map_script != null and map_script.has_method("on_stage_clear_403"):
				map_script.call("on_stage_clear_403", stage_param)
			handled_packet_log.append({
				"opcode": opcode,
				"npc_index": -1,
				"param_a": stage_param,
				"param_b": 0,
			})
			return true
		return false
	if opcode != PACKET_OP_NPC_541 and opcode != PACKET_OP_NPC_542 and opcode != PACKET_OP_NPC_543:
		return false
	# Preserved compatibility path for MonsterComponent / MatchController callers (in C++, 541-543 are handled by CComponentAddOnSkill::sub_7C6E46)
	var npc_idx: int = int(payload.get("npc_index", payload.get("target_id", -1)))
	var param_a: int = int(payload.get("param_a", payload.get("state", 0)))
	var param_b: int = int(payload.get("param_b", payload.get("value", 0)))
	target_id = npc_idx
	if opcode == PACKET_OP_NPC_541:
		if map_script != null and npc_idx >= 0 and npc_idx < map_script.script_objects.size():
			var npc541: GONpcObject = map_script.script_objects[npc_idx]
			if npc541 != null:
				if payload.has("pos_x") and payload.has("pos_y"):
					npc541.set_world_pos(int(payload.get("pos_x", npc541.pos_x)), int(payload.get("pos_y", npc541.pos_y)))
				if payload.has("hp"):
					npc541.hp = maxi(0, int(payload.get("hp", npc541.hp)))
	elif opcode == PACKET_OP_NPC_542:
		if map_script != null and npc_idx >= 0 and npc_idx < map_script.script_objects.size():
			var npc542: GONpcObject = map_script.script_objects[npc_idx]
			if npc542 != null and npc542.is_valid:
				npc542.on_monster_addon_event(param_a, param_b)
		else:
			dispatch_to_npcs(param_a, param_b)
	elif opcode == PACKET_OP_NPC_543:
		if map_script != null and npc_idx >= 0 and npc_idx < map_script.script_objects.size():
			var npc543: GONpcObject = map_script.script_objects[npc_idx]
			if npc543 != null and npc543.is_valid:
				var dmg: int = int(payload.get("damage", 0))
				if dmg > 0:
					npc543.take_damage(dmg)
				elif payload.has("hp"):
					npc543.hp = maxi(0, int(payload.get("hp", npc543.hp)))
					if npc543.hp <= 0:
						npc543.set_valid(false)
	handled_packet_log.append({
		"opcode": opcode,
		"npc_index": npc_idx,
		"param_a": param_a,
		"param_b": param_b,
	})
	return true


# @orig_method: 0x007BFB48 CComponentAddOnMonster::Step (vtable+8)
# @c_ref: ca_part1.c:sub_7BFB48: decrements field_9 (this[9]); on reaching 0, triggers CMapScriptStageClear event 22 for target_id (this[10]) and resets field_9=0, target_id=-1, then calls sub_7BF9E9 (sub_7BEDE3/sub_7BF7F0/sub_7BEEBE)
# TODO_VERIFY: sub_7BF9E9 sub-routines (sub_7BEDE3, sub_7BF7F0, sub_7BEEBE) monster HUD/HUD bar sync.
func step_addon(_delta_ms: int) -> void:
	if field_9 > 0:
		field_9 -= 1
		if field_9 == 0:
			var expired_target: int = target_id
			if map_script != null and expired_target >= 0:
				script_event_22_log.append(expired_target)
				if map_script.has_method("trigger_script_event"):
					map_script.call("trigger_script_event", MAP_SCRIPT_EVENT_EXPIRE, expired_target)
			field_9 = 0
			target_id = -1

