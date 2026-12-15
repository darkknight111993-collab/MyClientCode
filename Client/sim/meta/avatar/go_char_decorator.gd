# @orig_class: CGOCharDecorator
# @status: done
class_name GOCharDecorator
extends GameObject

var deco_item_id: int = -1
var offset_x: int = 0
var offset_y: int = -24
var owner_slot: int = -1


# @orig_method: 0x0041A341 CGOCharDecorator::CGOCharDecorator
func _init(p_item_id: int = -1, p_ox: int = 0, p_oy: int = -24) -> void:
	deco_item_id = p_item_id
	offset_x = p_ox
	offset_y = p_oy
	owner_slot = -1
	set_valid(p_item_id >= 0)


func attach_to_bomber(bomber: GOBomber) -> void:
	if bomber == null:
		set_valid(false)
		return
	owner_slot = bomber.player_slot
	sync_last_update_pos()
	set_pos(bomber.pos_x + offset_x, bomber.pos_y + offset_y)
	if bomber.is_dead:
		set_valid(false)
	elif not is_valid:
		set_valid(true)
		sync_last_update_pos()
