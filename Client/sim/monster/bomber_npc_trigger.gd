# @orig_class: CBomberNpcTrigger
# @c_ref: ca_part1.c:sub_577584 (L309879-309888 ctor -> CNpcTrigger::sub_577531/sub_7E0949), sub_577559 (L309860 dtor)
# @status: partial
class_name BomberNpcTrigger
extends NpcTrigger

var bomber_ref: WeakRef = null # this[1] = a2 (bomber ptr)


# @orig_method: 0x00577584 CBomberNpcTrigger::CBomberNpcTrigger
func _init(p_bomber: Variant = null, p_id: int = 0, p_cell: Vector2i = Vector2i.ZERO, p_radius: int = 2, p_wave_id: int = 1) -> void:
	super._init(p_id, p_cell, p_radius, p_wave_id)
	bomber_ref = weakref(p_bomber) if p_bomber != null else null
