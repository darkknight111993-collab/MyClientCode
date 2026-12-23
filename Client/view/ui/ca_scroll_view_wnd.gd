# @orig_class: CScrollViewWnd, IScrollViewItem
# @c_ref: sub_A7ECCC, sub_A7EB15, sub_A7EB78, sub_A7ED7B, sub_A7F14B, sub_A7F555
# @port_phase: P2_UI_CORE
class_name CAScrollViewWnd
extends CAWndView

# Direct port of CScrollViewWnd (ca_part2.c:479999-480803).
# Direct base of both CViewWnd and CCtrlWnd in C, and scrollable viewport hosting
# custom IScrollViewItem entries (e.g. CCAHeroLobbyInnerWnd).
# Verified C layout (ca_part2.c:480111-480119): no hardcoded item height/spacing;
# cell_width (this[42]) and cell_height (this[43]) come dynamically from item sprite
# dimensions, and virtual canvas size is (this[38] = cols * cell_w, this[39] = rows * cell_h).

signal scroll_changed(offset_y: int, max_offset_y: int)
signal item_selected(index: int, item: Variant)

var items: Array = []
var item_height: int = 0
var grid_rows: int = 0
var grid_cols: int = 1
var cell_width: int = 0
var cell_height: int = 0
var scroll_offset_y: int = 0
var selected_index: int = -1
var scroll_step: int = 1
var item_renderer: Callable = Callable()
var scrollbar: CACtrlPosition = null


# @c_ref: sub_A7ECCC (ca_part2.c:480124-480156)
func _init(p_id: int = 0, p_pos: Vector2 = Vector2.ZERO, p_size: Vector2 = Vector2.ZERO) -> void:
	super._init(p_id, p_pos, p_size)
	clip_contents = true


func bind_scrollbar(p_bar: CACtrlPosition) -> void:
	scrollbar = p_bar
	if scrollbar != null:
		var cb := Callable(self, "_on_scrollbar_changed")
		if not scrollbar.position_changed.is_connected(cb):
			scrollbar.position_changed.connect(cb)
		_sync_scrollbar()


func clear_items() -> void:
	items.clear()
	scroll_offset_y = 0
	selected_index = -1
	_sync_scrollbar()
	queue_redraw()


func add_item(item: Variant) -> int:
	items.append(item)
	_sync_scrollbar()
	queue_redraw()
	return items.size() - 1


func set_items(new_items: Array) -> void:
	items = new_items.duplicate()
	scroll_offset_y = clampi(scroll_offset_y, 0, get_max_scroll_offset())
	if selected_index >= items.size():
		selected_index = -1
	_sync_scrollbar()
	queue_redraw()


func get_item_count() -> int:
	return items.size()


# @c_ref: sub_A7ECCC (ca_part2.c:480111-480119)
func compute_virtual_size() -> Vector2i:
	return Vector2i(maxi(0, grid_cols) * maxi(0, cell_width), maxi(0, grid_rows) * maxi(0, cell_height))


func get_content_height() -> int:
	if item_height > 0:
		return items.size() * item_height
	if cell_height > 0 and grid_rows > 0:
		return grid_rows * cell_height
	return 0


func get_max_scroll_offset() -> int:
	var content_h: int = get_content_height()
	var view_h: int = int(size.y)
	return maxi(0, content_h - view_h)


func scroll_to(offset_y: int) -> int:
	var max_off: int = get_max_scroll_offset()
	var clamped: int = clampi(offset_y, 0, max_off)
	if clamped != scroll_offset_y:
		scroll_offset_y = clamped
		_sync_scrollbar()
		scroll_changed.emit(scroll_offset_y, max_off)
		queue_redraw()
	return scroll_offset_y


func scroll_by(delta_y: int) -> int:
	return scroll_to(scroll_offset_y + delta_y)


func select_item(index: int) -> bool:
	if index < 0 or index >= items.size():
		return false
	selected_index = index
	item_selected.emit(index, items[index])
	queue_redraw()
	return true


func get_visible_range() -> Vector2i:
	if items.is_empty() or item_height <= 0 or size.y <= 0.0:
		return Vector2i(0, 0)
	var first_idx: int = clampi(scroll_offset_y / item_height, 0, items.size())
	var last_idx: int = clampi(((scroll_offset_y + int(size.y) - 1) / item_height) + 1, first_idx, items.size())
	return Vector2i(first_idx, last_idx)


func _sync_scrollbar() -> void:
	if scrollbar == null:
		return
	var max_off: int = get_max_scroll_offset()
	scrollbar.set_range(0, max_off, maxi(1, int(size.y)), maxi(1, scroll_step))
	scrollbar.set_pos(scroll_offset_y, false)


func _on_scrollbar_changed(new_pos: int) -> void:
	scroll_to(new_pos)
