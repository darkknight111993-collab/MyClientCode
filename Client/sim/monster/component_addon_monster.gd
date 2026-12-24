# @orig_class: CComponentAddOnMonster
# @c_ref: ca_part1.c:sub_7BF16D (L790383 ctor, AddOn ID 3), sub_7BF26E (L790429 dispatch to CGONpcObject in CMapScriptStageClear)
# @status: done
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


const PACKET_OP_NPC_541: int = 541
const PACKET_OP_NPC_542: int = 542
const PACKET_OP_NPC_543: int = 543

var handled_packet_log: Array[Dictionary] = []


# @orig_method: 0x007C6E46 CComponentAddOnMonster::HandlePacket
# @c_ref: ca_part1.c:sub_7C6E46 (L797836-797861 / code_0393.c):
#   541 -> sub_7C2091 (NPC spawn/sync), 542 -> sub_7C66BD (NPC state/action), 543 -> sub_7C44B2 (NPC attack/damage/death)
func handle_addon_packet(opcode: int, payload: Dictionary = {}) -> bool:
	if opcode != PACKET_OP_NPC_541 and opcode != PACKET_OP_NPC_542 and opcode != PACKET_OP_NPC_543:
		return false
	var npc_idx: int = int(payload.get("npc_index", payload.get("target_id", -1)))
	var param_a: int = int(payload.get("param_a", payload.get("state", 0)))
	var param_b: int = int(payload.get("param_b", payload.get("value", 0)))
	target_id = npc_idx
	if opcode == PACKET_OP_NPC_541:
		# sub_7C2091: spawn / position sync
		if map_script != null and npc_idx >= 0 and npc_idx < map_script.script_objects.size():
			var npc541: GONpcObject = map_script.script_objects[npc_idx]
			if npc541 != null:
				if payload.has("pos_x") and payload.has("pos_y"):
					npc541.set_world_pos(int(payload.get("pos_x", npc541.pos_x)), int(payload.get("pos_y", npc541.pos_y)))
				if payload.has("hp"):
					npc541.hp = maxi(0, int(payload.get("hp", npc541.hp)))
	elif opcode == PACKET_OP_NPC_542:
		# sub_7C66BD: NPC state / action event
		if map_script != null and npc_idx >= 0 and npc_idx < map_script.script_objects.size():
			var npc542: GONpcObject = map_script.script_objects[npc_idx]
			if npc542 != null and npc542.is_valid:
				npc542.on_monster_addon_event(param_a, param_b)
		else:
			dispatch_to_npcs(param_a, param_b)
	elif opcode == PACKET_OP_NPC_543:
		# sub_7C44B2: NPC attack / damage / death sync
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


func step_addon(_delta_ms: int) -> void:
	pass
