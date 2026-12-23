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


func _on_btn_triggered(ctrl_id: int) -> void:
	select_tab(ctrl_id, true)
	super._on_btn_triggered(ctrl_id)
