# @orig_class: CGOSetItemEffect
# @status: done
class_name GOSetItemEffect
extends GameObject

var set_id: int = -1
var aura_tick: int = 0
var active: bool = false


# @orig_method: 0x0096C59D CGOSetItemEffect::CGOSetItemEffect
func _init(p_set_id: int = -1) -> void:
	set_id = p_set_id
	aura_tick = 0
	active = p_set_id >= 0
	set_valid(active)


func activate_set(p_set_id: int, x: int, y: int) -> void:
	set_id = p_set_id
	active = p_set_id >= 0
	set_pos(x, y)
	set_valid(active)


func step_aura(x: int, y: int) -> void:
	if not active:
		return
	aura_tick += 1
	set_pos(x, y)
