# @orig_class: CGODisplayItem
# @c_ref: code_0030.c sub_44EF44, sub_44EF84, sub_44EFAF, sub_44EFED, sub_44F044, sub_44F086, sub_44F0B0
# @status: done
class_name GODisplayItem
extends GameObject

var item_info_ptr: Variant = null          # this[36] (from sub_8A8BDD(dword_E60818, item_id))
var item_sprite: Variant = null            # this[37] (from sub_8A154A(item_info_ptr))
var sort_order: int = 0                    # this[51] (sub_44F0B0)

# Compatibility fields for game_wnd.gd / HUD tests
var item_code: int = -1
var quantity: int = 0
var cooldown_ticks: int = 0


# @orig_method: 0x0044EF44 CGODisplayItem::CGODisplayItem
func _init() -> void:
	super._init()
	item_info_ptr = null
	item_sprite = null
	sort_order = 0
	item_code = -1
	quantity = 0
	cooldown_ticks = 0
	set_valid(true)


# @orig_method: 0x0044EF84 CGODisplayItem::~CGODisplayItem
func dispose() -> void:
	item_info_ptr = null
	item_sprite = null
	set_valid(false)


# @orig_method: 0x0044F044 CGODisplayItem::Init
func init_display_item(
	p_x: int,
	p_y: int,
	p_item_id: int,
	p_y_bias: int = 0,
	p_lookup_item_cb: Callable = Callable(),
	p_resolve_sprite_cb: Callable = Callable()
) -> void:
	set_pos(p_x, p_y + p_y_bias)
	item_code = p_item_id
	item_info_ptr = p_lookup_item_cb.call(p_item_id) if p_lookup_item_cb.is_valid() else null
	if item_info_ptr != null and p_resolve_sprite_cb.is_valid():
		item_sprite = p_resolve_sprite_cb.call(item_info_ptr)
	else:
		item_sprite = null
	set_valid(item_code >= 0)


# @orig_method: 0x0044F0B0 CGODisplayItem::SetSortOrder
func set_sort_order(p_order: int) -> void:
	sort_order = p_order


# @orig_method: 0x0044EFED CGODisplayItem::GetDrawOffsetPos (subtracts dword_E241F4 from Y)
func get_draw_pos_with_bias(p_y_bias: int = 0) -> Vector2i:
	return Vector2i(pos_x, pos_y - p_y_bias)


# Compatibility helper for game_wnd.gd / HUD slot display
func set_slot_item(p_item_code: int, p_quantity: int) -> void:
	item_code = p_item_code
	quantity = maxi(p_quantity, 0)
	set_valid(item_code >= 0 and quantity > 0)


func trigger_cooldown(ticks: int = 15) -> void:
	cooldown_ticks = maxi(ticks, 0)


func step_cooldown() -> void:
	if cooldown_ticks > 0:
		cooldown_ticks -= 1
