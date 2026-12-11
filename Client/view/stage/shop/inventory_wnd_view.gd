# @orig_class: CInventoryWndNew, CInvenItemView, CItemWnd, CInventoryWndStrategy, CInventoryWndStrategyChatting, CInventoryWndStrategyExchange, CInventoryWndStrategyItemPeriodChange, CInventoryWndStrategyMyInfo, CInventoryWndStrategyPetWnd, CInventoryWndStrategyUserMarket, CItemSearchDlg, CItemSelectDlg, CItemLockPassCheckDlg, CUserItemLockDlg, CWinningItemSelectDlg, CRPGEquipItem, CRPGEquipLayer, CRPGInventoryView, IRPGInventoryUIHandler
# @port_phase: P4_SHOP_ECONOMY
class_name InventoryWndView
extends CAUIPanel

# Authentic Crazy Arcade Inventory / MyRoom Window mirroring:
#   - CInventoryWndNew / CInvenItemView / CItemWnd / CRPGInventoryView / CRPGEquipLayer
#   - Strategy modes: MyInfo, Exchange, UserMarket, PetWnd, Chatting, ItemPeriodChange
#   - CItemSearchDlg / CItemSelectDlg / CUserItemLockDlg / CItemLockPassCheckDlg / CWinningItemSelectDlg
#   - Binds live to ctx.item_inventory (ItemInventoryNew) with real equip/unequip & item lock toggle!

signal item_equipped_changed(item_sn: int, equipped: bool)
signal item_selected_for_strategy(strategy_mode: int, user_item: UserItem)
signal open_magic_box_requested
signal open_exchange_requested
signal dialog_closed

enum EInvenStrategy {
	STRAT_MY_INFO = 0,
	STRAT_EXCHANGE = 1,
	STRAT_USER_MARKET = 2,
	STRAT_PET_WND = 3,
	STRAT_CHATTING = 4,
	STRAT_PERIOD_CHANGE = 5,
}

const CMD_EQUIP: int = 9401
const CMD_UNEQUIP: int = 9402
const CMD_LOCK_TOGGLE: int = 9403
const CMD_OPEN_MAGIC: int = 9404
const CMD_OPEN_TRADE: int = 9405
const CMD_CLOSE: int = 9406

var ctx: AppContext = null
var img_lib: CAImageLib = null
var icon_renderer: CAIconRenderer = null
var strategy_mode: int = EInvenStrategy.STRAT_MY_INFO
var active_category: int = -1
var search_text: String = ""
var visible_items: Array[UserItem] = []
var selected_item: UserItem = null

var _cat_tabs: CACtrlTab = null
var _search_edit: CACtrlEdit = null
var _grid: GridContainer = null
var _avatar_view: CAAvatarRenderer = null
var _detail_lbl: Label = null
var _status_lbl: Label = null


func _init() -> void:
	super._init(9400, Vector2(60.0, 44.0), Vector2(680.0, 512.0))
	visible = false
	draw_fallback_frame = false
	_build_ui()
	command_received.connect(_on_command)


func bind_context(p_ctx: AppContext, p_img_lib: CAImageLib) -> void:
	ctx = p_ctx
	img_lib = p_img_lib
	icon_renderer = CAIconRenderer.new(img_lib, null)
	if _avatar_view != null and ctx != null:
		_avatar_view.bind_context(img_lib, null, ctx.selected_character_id)
	refresh_inventory()


func open_inventory(p_strategy: int = EInvenStrategy.STRAT_MY_INFO) -> void:
	strategy_mode = p_strategy
	refresh_inventory()
	visible = true
	move_spring_to(Vector2(60.0, 44.0), Vector2(60.0, 24.0))


func close_dialog() -> void:
	visible = false
	dialog_closed.emit()


func refresh_inventory() -> void:
	visible_items.clear()
	var kw: String = search_text.strip_edges().to_lower()
	if ctx != null and ctx.item_inventory != null:
		for ui: UserItem in ctx.item_inventory.items:
			if active_category >= 0 and ui.category != active_category:
				continue
			if not kw.is_empty() and not ui.item_name.to_lower().contains(kw):
				continue
			visible_items.append(ui)
	_render_grid()
	_refresh_detail()


func _render_grid() -> void:
	if _grid == null:
		return
	for ch: Node in _grid.get_children():
		ch.queue_free()

	for i in range(visible_items.size()):
		var ui: UserItem = visible_items[i]
		var slot := CACtrlSlotLayout.new(i, Vector2(64.0, 64.0))
		slot.icon_renderer = icon_renderer
		var icon_path: String = ""
		if ctx != null:
			var si: ShopItem = ctx.get_shop_item_for_inventory_id(ui.item_id)
			if si != null:
				icon_path = si.icon_png_path
		slot.set_slot_item(ui.item_id, ui.quantity, icon_path)
		slot.locked = ui.locked
		slot.selected = (selected_item != null and selected_item.item_sn == ui.item_sn)
		slot.slot_clicked.connect(func(_idx: int, _iid: int) -> void:
			selected_item = ui
			_render_grid()
			_refresh_detail()
			item_selected_for_strategy.emit(strategy_mode, ui)
		)
		slot.slot_double_clicked.connect(func(_idx: int, _iid: int) -> void:
			selected_item = ui
			_toggle_equip_selected()
		)
		_grid.add_child(slot)

	if visible_items.is_empty():
		var empty := Label.new()
		empty.text = "Kho đồ trống (hãy mua thêm vật phẩm tại Cửa hàng)."
		CAOrigUI.style_label_body(empty, 12, CAOrigUI.COL_TEXT_NAVY)
		_grid.add_child(empty)


func _refresh_detail() -> void:
	if _detail_lbl == null:
		return
	if selected_item == null:
		var cnt: int = visible_items.size()
		_detail_lbl.text = "Tổng số vật phẩm hiển thị: %d\nNhấp chọn một ô để xem chi tiết, trang bị hoặc khóa bảo vệ." % cnt
		return
	var dur: String = "Vĩnh viễn" if selected_item.is_permanent() else ("%d ngày" % selected_item.remaining_days)
	var eq_str: String = "ĐANG TRANG BỊ" if selected_item.equipped else "Trong kho"
	var lk_str: String = "Đã khóa (CUserItemLock)" if selected_item.locked else "Mở"
	_detail_lbl.text = "%s (x%d)\nTrạng thái: %s  |  Khóa: %s\nThời hạn: %s  |  SN: #%d" % [
		selected_item.item_name,
		selected_item.quantity,
		eq_str,
		lk_str,
		dur,
		selected_item.item_sn,
	]


func _toggle_equip_selected() -> void:
	if selected_item == null or ctx == null or ctx.item_inventory == null:
		return
	if selected_item.equipped:
		ctx.item_inventory.unequip_slot(selected_item.equip_slot)
		_set_status("Đã tháo trang bị: %s" % selected_item.item_name)
		item_equipped_changed.emit(selected_item.item_sn, false)
	else:
		var res: Dictionary = ctx.item_inventory.equip_by_sn_for_char(selected_item.item_sn, ctx.selected_character_id)
		var ok: bool = bool(res.get("ok", false))
		if ok:
			ctx.sync_privileges_from_inventory()
			_set_status("Đã trang bị thành công: %s" % selected_item.item_name)
			item_equipped_changed.emit(selected_item.item_sn, true)
		else:
			_set_status(str(res.get("reason", "Vật phẩm này không thể trang bị trực tiếp.")))
	refresh_inventory()


func _build_ui() -> void:
	var frame := PanelContainer.new()
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	CAOrigUI.style_dialog_panel(frame)
	add_child(frame)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	frame.add_child(vb)

	vb.add_child(CAOrigUI.make_dialog_header("KHO ĐỒ / MYROOM (CInventoryWndNew)", Callable(self, "close_dialog")))

	var main_hb := HBoxContainer.new()
	main_hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_hb.add_theme_constant_override("separation", 10)
	vb.add_child(main_hb)

	# Left preview + details
	var left_vb := VBoxContainer.new()
	left_vb.custom_minimum_size = Vector2(210.0, 0.0)
	left_vb.add_theme_constant_override("separation", 6)
	main_hb.add_child(left_vb)

	var av_box := PanelContainer.new()
	av_box.custom_minimum_size = Vector2(204.0, 174.0)
	CAOrigUI.style_inner_panel(av_box)
	left_vb.add_child(av_box)

	var av_c := CenterContainer.new()
	av_box.add_child(av_c)
	_avatar_view = CAAvatarRenderer.new(Vector2(132.0, 156.0))
	av_c.add_child(_avatar_view)

	var det_box := PanelContainer.new()
	det_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(det_box)
	left_vb.add_child(det_box)

	_detail_lbl = Label.new()
	_detail_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CAOrigUI.style_label_body(_detail_lbl, 11, CAOrigUI.COL_TEXT_NAVY)
	det_box.add_child(_detail_lbl)

	var act_row := HBoxContainer.new()
	act_row.add_theme_constant_override("separation", 6)
	left_vb.add_child(act_row)

	var btn_eq := CACtrlButton.new(CMD_EQUIP, Vector2.ZERO)
	btn_eq.bind_sprite(null, [], Vector2.ZERO, "Trang bị", Vector2(98.0, 28.0), "gold", false)
	btn_eq.command_triggered.connect(_on_command)
	act_row.add_child(btn_eq)

	var btn_un := CACtrlButton.new(CMD_UNEQUIP, Vector2.ZERO)
	btn_un.bind_sprite(null, [], Vector2.ZERO, "Tháo ra", Vector2(98.0, 28.0), "blue", false)
	btn_un.command_triggered.connect(_on_command)
	act_row.add_child(btn_un)

	var btn_lock := CACtrlButton.new(CMD_LOCK_TOGGLE, Vector2.ZERO)
	btn_lock.bind_sprite(null, [], Vector2.ZERO, "Khóa / Mở khóa đồ", Vector2(204.0, 26.0), "blue", false)
	btn_lock.command_triggered.connect(_on_command)
	left_vb.add_child(btn_lock)

	# Right tabs + search + scrollable grid
	var right_vb := VBoxContainer.new()
	right_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_vb.add_theme_constant_override("separation", 6)
	main_hb.add_child(right_vb)

	_cat_tabs = CACtrlTab.new(9410, Vector2.ZERO, Vector2(430.0, 28.0))
	_cat_tabs.default_tab_size = Vector2(82.0, 26.0)
	_cat_tabs.add_tab("Tất cả")
	_cat_tabs.add_tab("Tiêu hao")
	_cat_tabs.add_tab("Trang phục")
	_cat_tabs.add_tab("Trang bị")
	_cat_tabs.add_tab("Trang trí")
	_cat_tabs.tab_selected.connect(_on_tab_selected)
	right_vb.add_child(_cat_tabs)

	_search_edit = CACtrlEdit.new(9411, 32, false)
	_search_edit.placeholder_text = "Tìm vật phẩm trong kho (CItemSearchDlg)..."
	_search_edit.custom_minimum_size = Vector2(0.0, 26.0)
	_search_edit.apply_orig_style(false, 12)
	_search_edit.text_changed.connect(func(t: String) -> void:
		search_text = t
		refresh_inventory()
	)
	right_vb.add_child(_search_edit)

	var gpanel := PanelContainer.new()
	gpanel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(gpanel)
	right_vb.add_child(gpanel)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	gpanel.add_child(scroll)

	_grid = GridContainer.new()
	_grid.columns = 6
	_grid.add_theme_constant_override("h_separation", 6)
	_grid.add_theme_constant_override("v_separation", 6)
	scroll.add_child(_grid)

	# Footer bar
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 8)
	vb.add_child(foot)

	_status_lbl = Label.new()
	_status_lbl.text = "Sẵn sàng quản lý kho đồ."
	_status_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_label_body(_status_lbl, 11, Color(1.0, 0.96, 0.78))
	foot.add_child(_status_lbl)

	var btn_magic := CACtrlButton.new(CMD_OPEN_MAGIC, Vector2.ZERO)
	btn_magic.bind_sprite(null, [], Vector2.ZERO, "Hộp Phép", Vector2(96.0, 28.0), "green", false)
	btn_magic.command_triggered.connect(_on_command)
	foot.add_child(btn_magic)

	var btn_trade := CACtrlButton.new(CMD_OPEN_TRADE, Vector2.ZERO)
	btn_trade.bind_sprite(null, [], Vector2.ZERO, "Giao dịch", Vector2(96.0, 28.0), "blue", false)
	btn_trade.command_triggered.connect(_on_command)
	foot.add_child(btn_trade)

	var btn_close := CACtrlButton.new(CMD_CLOSE, Vector2.ZERO)
	btn_close.bind_sprite(null, [], Vector2.ZERO, "Đóng", Vector2(82.0, 28.0), "red", false)
	btn_close.command_triggered.connect(_on_command)
	foot.add_child(btn_close)


func _on_tab_selected(idx: int) -> void:
	match idx:
		0:
			active_category = -1
		1:
			active_category = UserItem.CATEGORY_CONSUME
		2:
			active_category = UserItem.CATEGORY_AVATAR
		3:
			active_category = UserItem.CATEGORY_EQUIP
		_:
			active_category = UserItem.CATEGORY_DECO
	refresh_inventory()


func _on_command(cid: int) -> void:
	match cid:
		CMD_CLOSE:
			close_dialog()
		CMD_EQUIP:
			if selected_item != null and not selected_item.equipped:
				_toggle_equip_selected()
		CMD_UNEQUIP:
			if selected_item != null and selected_item.equipped:
				_toggle_equip_selected()
		CMD_LOCK_TOGGLE:
			if selected_item != null:
				selected_item.locked = not selected_item.locked
				_set_status("Đã %s vật phẩm %s." % ["khóa bảo vệ" if selected_item.locked else "mở khóa", selected_item.item_name])
				refresh_inventory()
		CMD_OPEN_MAGIC:
			open_magic_box_requested.emit()
		CMD_OPEN_TRADE:
			open_exchange_requested.emit()


func _set_status(msg: String) -> void:
	if _status_lbl != null:
		_status_lbl.text = msg
