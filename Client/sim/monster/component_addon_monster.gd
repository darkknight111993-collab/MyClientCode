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


func step_addon(_delta_ms: int) -> void:
	pass
