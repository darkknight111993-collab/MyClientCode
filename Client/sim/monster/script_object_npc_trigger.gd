# @orig_class: CScriptObjectNpcTrigger
# @c_ref: ca_part1.c:sub_7E1FC7 (L822461-822470 ctor -> CNpcTrigger::sub_7E0949), sub_7E1FFA (L822473 dtor)
# @status: partial
class_name ScriptObjectNpcTrigger
extends NpcTrigger

var script_object_ref: WeakRef = null # this[1] = a2 (CScriptObject ptr)


# @orig_method: 0x007E1FC7 CScriptObjectNpcTrigger::CScriptObjectNpcTrigger
func _init(p_script_object: Variant = null, p_id: int = 0, p_cell: Vector2i = Vector2i.ZERO, p_radius: int = 2, p_wave_id: int = 1) -> void:
	super._init(p_id, p_cell, p_radius, p_wave_id)
	script_object_ref = weakref(p_script_object) if p_script_object != null else null
