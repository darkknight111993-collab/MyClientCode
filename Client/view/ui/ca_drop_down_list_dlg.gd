# @orig_class: CDropDownListDlg, IDropDownListItem
# @c_ref: sub_518CC0, sub_518D3E, sub_518E3B, sub_518539
# @port_phase: P2_UI_CORE
class_name CADropDownListDlg
extends CAWndView

# Direct port of CDropDownListDlg & IDropDownListItem (ca_part1.c:230209-230955).
# Verified C fields (sub_518CC0 / sub_518539):
#   - Inherits CDialogWnd (sub_A704A1)
#   - this[52] = selected_index (-1)
#   - this[53] = hover_index (-1)
#   - this[54] = caller-supplied backdrop image (no hardcoded default in C; vtable+4/+8)
#   - this[56..58] = vector of polymorphic IDropDownListItem entries (height via vtable+8)

signal item_selected(index: int, item_data: Variant)
signal hover_changed(index: int)
signal dropdown_closed()

var selected_index: int = -1
var hover_index: int = -1
var row_height: float = 0.0
var items: Array[Dictionary] = []


# @c_ref: sub_518CC0 (ca_part1.c:230871-230885)
func _init(p_id: int = 0, p_pos: Vector2 = Vector2.ZERO, p_size: Vector2 = Vector2.ZERO) -> void:
	super._init(p_id, p_pos, p_size)
	selected_index = -1
	hover_index = -1


# @c_ref: sub_518E3B (ca_part1.c:230932-230955)
func add_item(label: String, payload: Variant = null, enabled: bool = true, item_height: float = -1.0) -> int:
	var idx: int = items.size()
	items.append({
		"index": idx,
		"label": label,
		"payload": payload,
		"enabled": enabled,
		"height": item_height,
	})
	return idx


func clear_items() -> void:
	items.clear()
	selected_index = -1
	hover_index = -1


func get_item_count() -> int:
	return items.size()


func get_item(index: int) -> Dictionary:
	if index < 0 or index >= items.size():
		return {}
	return items[index]


func get_item_height(index: int) -> float:
	if index < 0 or index >= items.size():
		return 0.0
	var h: float = float(items[index].get("height", -1.0))
	return h if h > 0.0 else row_height


# @c_ref: sub_518539 (ca_part1.c:230349-230392)
func hit_test_y(local_y: float, start_y: float = 0.0) -> int:
	if local_y < start_y:
		return -1
	var cur_y: float = start_y
	for i: int in range(items.size()):
		var h: float = get_item_height(i)
		if h <= 0.0:
			continue
		if local_y >= cur_y and local_y < cur_y + h:
			return i
		cur_y += h
	return -1


func set_hover_index(index: int) -> void:
	var clamped: int = index if (index >= 0 and index < items.size()) else -1
	if clamped != hover_index:
		hover_index = clamped
		hover_changed.emit(hover_index)


func select_item(index: int, close_after: bool = true) -> bool:
	if index < 0 or index >= items.size():
		return false
	if not bool(items[index].get("enabled", true)):
		return false
	selected_index = index
	item_selected.emit(index, items[index].get("payload", null))
	if close_after:
		close_dropdown()
	return true


func open_at(p_pos: Vector2) -> void:
	set_orig_pos(p_pos.x, p_pos.y)
	show_wnd(true)


func close_dropdown() -> void:
	show_wnd(false)
	dropdown_closed.emit()
