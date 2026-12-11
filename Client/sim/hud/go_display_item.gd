# @orig_class: CGODisplayItem
# @status: done
class_name GODisplayItem
extends GameObject

var item_code: int = -1
var quantity: int = 0
var cooldown_ticks: int = 0


# @orig_method: 0x0044EF44 CGODisplayItem::CGODisplayItem
func _init() -> void:
	item_code = -1
	quantity = 0
	cooldown_ticks = 0
	set_draw_z_bias(1050)
	set_valid(true)


# @orig_method: 0x0044EF84 CGODisplayItem::SetSlotItem
func set_slot_item(p_item_code: int, p_quantity: int) -> void:
	item_code = p_item_code
	quantity = maxi(p_quantity, 0)
	set_valid(item_code >= 0 and quantity > 0)


func trigger_cooldown(ticks: int = 15) -> void:
	cooldown_ticks = maxi(ticks, 0)


func step_cooldown() -> void:
	if cooldown_ticks > 0:
		cooldown_ticks -= 1
