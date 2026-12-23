# @orig_class: CTabList
# @c_ref: sub_9077FD, sub_907589, sub_9073A1, sub_9075AD
# @port_phase: P2_UI_CORE
class_name CATabList
extends CAButtonList

# Direct port of CTabList (ca_part2.c:160357-160665).
# Exclusive button-tab group reused across CShopSlotWnd, CShopStageNew, CSlotList,
# CSlotListMain, CMyPageWnd, CMarketSlotWnd, CMagicBookMarketSlotWnd,
# CFindGuildDlg, CGuildInfoWnd, CUserAdminWnd, CGuildMarkEditorDlg, CGCouponShopDlg.

signal tab_selected(ctrl_id: int)

const FLAG_HOLD_STATE_4: int = 0x40

var selected_id: int = -1
var _selected_state_code: int = 0  # 0=normal, 1=down/selected, 4=toggle-selected (sub_9075AD)


# @c_ref: sub_9073A1 (ca_part2.c:160357-160364)
func init_list(p_parent: Node, p_handler: Callable = Callable(), p_enable: bool = true, p_show: bool = true) -> void:
	super.init_list(p_parent, p_handler, p_enable, p_show)
	selected_id = -1
	_selected_state_code = 0


# @c_ref: sub_9075AD (ca_part2.c:160512-160548)
# Resets all sibling buttons to state 0 (unselected), then sets target button to state 4
# (if style_flag & 0x40) or state 1, and records selected_id.
func select_tab(ctrl_id: int, force_allow: bool = false, emit_sig: bool = true) -> bool:
	if not is_button_enabled(ctrl_id, force_allow):
		return false
	for cid: int in _button_order:
		var sibling: CACtrlButton = _buttons_by_id.get(cid, null) as CACtrlButton
		if sibling != null:
			sibling.set_selected(false)
	var target: CACtrlButton = get_button(ctrl_id)
	if target != null:
		_selected_state_code = 4 if ((get_style_flag(ctrl_id) & FLAG_HOLD_STATE_4) != 0) else 1
		target.set_selected(true)
		selected_id = ctrl_id
	if emit_sig:
		tab_selected.emit(ctrl_id)
	return true


func get_selected_id() -> int:
	return selected_id


func get_selected_state_code() -> int:
	return _selected_state_code


func _on_btn_triggered(ctrl_id: int) -> void:
	select_tab(ctrl_id, false, true)
	super._on_btn_triggered(ctrl_id)
