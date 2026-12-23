# @orig_class: CScrollDropDownListDlg
# @c_ref: sub_518DA1, sub_518DFA, sub_5181E5, sub_51859F, sub_5185FE
# @port_phase: P2_UI_CORE
class_name CAScrollDropDownListDlg
extends CADropDownListDlg

# Direct port of CScrollDropDownListDlg (ca_part1.c:230209-230929).
# Verified C constants & fields (sub_5181E5 / sub_51859F / sub_5185FE / sub_518DA1):
#   - Inherits CDropDownListDlg (sub_518CC0)
#   - this[61] = top_visible_index (0)
#   - this[62] = visible_row_count (0)
#   - List items render starting at Y = 2 (LIST_START_Y)
#   - Embeds CCtrlPosition (CACtrlPosition) placed at (241, 5)
#   - WM_MOUSEWHEEL (522) scrolls by -wheel_delta / 120

signal scroll_top_changed(top_index: int)

const LIST_START_Y: int = 2
const POS_SCROLLBAR: Vector2 = Vector2(241.0, 5.0)
const MOUSEWHEEL_DELTA_UNIT: int = 120

var top_visible_index: int = 0
var visible_row_count: int = 0
var scrollbar: CACtrlPosition = null


# @c_ref: sub_518DA1, sub_5181E5 (ca_part1.c:230209-230914)
func _init(
	p_id: int = 0,
	p_pos: Vector2 = Vector2.ZERO,
	p_size: Vector2 = Vector2.ZERO,
	p_visible_rows: int = 0
) -> void:
	super._init(p_id, p_pos, p_size)
	top_visible_index = 0
	visible_row_count = maxi(0, p_visible_rows)
	scrollbar = CACtrlPosition.new(p_id * 10 + 1, POS_SCROLLBAR, Vector2.ZERO, true, true)
	scrollbar.position_changed.connect(_on_scroll_pos_changed)
	register_ctrl(p_id * 10 + 1, scrollbar)


func bind_scroll_assets(img_lib: CAImageLib, use_small_skin: bool = true, track_sprite: String = "") -> bool:
	if scrollbar == null:
		return false
	return scrollbar.bind_assets(img_lib, use_small_skin, track_sprite)


func set_visible_row_count(count: int) -> void:
	visible_row_count = maxi(0, count)
	_sync_scroll_range()


func add_item(label: String, payload: Variant = null, enabled: bool = true, item_height: float = -1.0) -> int:
	var idx: int = super.add_item(label, payload, enabled, item_height)
	_sync_scroll_range()
	return idx


# @c_ref: sub_5185FE (ca_part1.c:230470-230516)
func handle_mouse_wheel(wheel_delta: int) -> int:
	@warning_ignore("integer_division")
	var step: int = wheel_delta / MOUSEWHEEL_DELTA_UNIT
	return set_top_visible_index(top_visible_index - step)


func clear_items() -> void:
	super.clear_items()
	top_visible_index = 0
	_sync_scroll_range()


func get_max_top_index() -> int:
	if visible_row_count <= 0:
		return 0
	return maxi(0, items.size() - visible_row_count)


func set_top_visible_index(idx: int) -> int:
	var clamped: int = clampi(idx, 0, get_max_top_index())
	if clamped != top_visible_index:
		top_visible_index = clamped
		if scrollbar != null:
			scrollbar.set_pos(top_visible_index, false)
		scroll_top_changed.emit(top_visible_index)
	return top_visible_index


func get_visible_items() -> Array[Dictionary]:
	if visible_row_count <= 0 or items.is_empty():
		return items.duplicate()
	var end_idx: int = mini(items.size(), top_visible_index + visible_row_count)
	var out: Array[Dictionary] = []
	for i: int in range(top_visible_index, end_idx):
		out.append(items[i])
	return out


func _sync_scroll_range() -> void:
	var max_top: int = get_max_top_index()
	top_visible_index = clampi(top_visible_index, 0, max_top)
	if scrollbar != null:
		scrollbar.set_range(0, max_top, maxi(1, visible_row_count), 1)
		scrollbar.set_pos(top_visible_index, false)


func _on_scroll_pos_changed(new_pos: int) -> void:
	set_top_visible_index(new_pos)
