# @orig_class: CTabWithTextList
# @c_ref: sub_9078AF, sub_9076E5, sub_9074A2, sub_907709
# @port_phase: P2_UI_CORE
class_name CATabWithTextList
extends CAButtonWithTextList

# Direct port of CTabWithTextList (ca_part2.c:160433-160705).
# Exclusive text-labeled sub-tab bar reused across CShopSlotWnd (5x), CMyPageWnd (3x),
# CUserPageWnd (3x), CMarketSlotWnd, CMagicBookMarketSlotWnd, and CFindGuildDlg.

signal tab_selected(ctrl_id: int)

var selected_id: int = -1


# @c_ref: sub_9074A2 (ca_part2.c:160433-160475)
func init_list(
	p_parent: Node,
	p_handler: Callable = Callable(),
	p_font_name: String = "",
	p_enable: bool = true,
	p_show: bool = true
) -> void:
	super.init_list(p_parent, p_handler, p_font_name, p_enable, p_show)
	selected_id = -1


# @c_ref: sub_907709 (ca_part2.c:160578-160611)
# Resets all sibling buttons to state 0, sets target button to state 4 (selected),
# and stores selected_id (this[12]).
func select_tab(ctrl_id: int, emit_sig: bool = true) -> bool:
	if not is_button_enabled(ctrl_id):
		return false
	for cid: int in _button_order:
		var sibling: CACtrlButton = _buttons_by_id.get(cid, null) as CACtrlButton
		if sibling != null:
			sibling.set_selected(false)
	var target: CACtrlButton = get_button(ctrl_id)
	if target != null:
		target.set_selected(true)
		selected_id = ctrl_id
	if emit_sig:
		tab_selected.emit(ctrl_id)
	return true


func get_selected_id() -> int:
	return selected_id


# Exact CButtonWithTextList::Draw (ca.exe.c:1060590-1060613):
#   Selected tab (state 4): 3-slice pill frames 0 (left 4px), 1 (mid w-8), 2 (right 4px)
#   Divider between tabs (i > 0): frame 3 at (x - 4, y)
func draw_bar_frames(canvas: CanvasItem, spr: CAImageResource) -> void:
	if canvas == null or spr == null or not spr.is_valid() or spr.get_frame_count() < 4:
		return
	var t0: Texture2D = spr.get_frame_texture(0)
	var t1: Texture2D = spr.get_frame_texture(1)
	var t2: Texture2D = spr.get_frame_texture(2)
	var t3: Texture2D = spr.get_frame_texture(3)
	var visible_idx: int = 0
	for cid: int in _button_order:
		var b: CACtrlButton = _buttons_by_id.get(cid, null) as CACtrlButton
		if b == null or not b.visible:
			continue
		var bx: float = b.position.x
		var by: float = b.position.y
		var bw: float = b.size.x
		var bh: float = b.size.y
		if b.is_selected and t0 != null and t1 != null and t2 != null:
			canvas.draw_texture_rect(t0, Rect2(bx, by, 4.0, bh), false)
			if bw > 8.0:
				canvas.draw_texture_rect(t1, Rect2(bx + 4.0, by, bw - 8.0, bh), false)
			canvas.draw_texture_rect(t2, Rect2(bx + bw - 4.0, by, 4.0, bh), false)
		if visible_idx > 0 and t3 != null:
			canvas.draw_texture(t3, Vector2(bx - 3.0, by + (bh - t3.get_size().y) * 0.5))
		visible_idx += 1


func _on_btn_triggered(ctrl_id: int) -> void:
	select_tab(ctrl_id, true)
	super._on_btn_triggered(ctrl_id)
