# @orig_class: CInventoryWndNew, CInvenItemView, CItemWnd, CInventoryWndStrategy, CInventoryWndStrategyChatting, CInventoryWndStrategyExchange, CInventoryWndStrategyItemPeriodChange, CInventoryWndStrategyMyInfo, CInventoryWndStrategyPetWnd, CInventoryWndStrategyUserMarket, CItemSearchDlg, CItemSelectDlg, CItemLockPassCheckDlg, CUserItemLockDlg, CWinningItemSelectDlg, CRPGEquipItem, CRPGEquipLayer, CRPGInventoryView, IRPGInventoryUIHandler
# @port_phase: P4_SHOP_ECONOMY
class_name InventoryWndView
extends CAUIPanel

# Authentic Crazy Arcade Inventory / MyRoom Window mirroring:
#   - CInventoryWndNew / CInvenItemView / CItemWnd / CRPGInventoryView / CRPGEquipLayer
#   - Strategy modes: MyInfo, Exchange, UserMarket, PetWnd, Chatting, ItemPeriodChange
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

var _av_box: PanelContainer = null
var _det_box: PanelContainer = null
var _gpanel: PanelContainer = null
var _cat_tabs: CACtrlTab = null
var _search_edit: CACtrlEdit = null
var _grid: GridContainer = null
var _scroll_bar: CACtrlScrollBar = null
var _avatar_view: CAGameSlotView = null
var _sel_icon_img: CACtrlImage = null
var _equip_badge_img: CACtrlImage = null
var _detail_lbl: CACtrlLabel = null
var _status_lbl: CACtrlLabel = null
var _btn_eq: CACtrlButton = null
var _btn_un: CACtrlButton = null
var _btn_lock: CACtrlButton = null
var _btn_magic: CACtrlButton = null
var _btn_trade: CACtrlButton = null
var _btn_close: CACtrlButton = null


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
	if img_lib != null:
		var has_orig_bg: bool = apply_dialog_bg_skin(img_lib, "inventory")
		_sync_inner_transparency(has_orig_bg)
		CAUISkinRegistry.bind_button(_btn_eq, img_lib, "inven_equip", "Trang bị", Vector2(98.0, 28.0), "gold")
		CAUISkinRegistry.bind_button(_btn_un, img_lib, "inven_unequip", "Tháo ra", Vector2(98.0, 28.0), "blue")
		CAUISkinRegistry.bind_button(_btn_lock, img_lib, "inven_lock", "Khóa / Mở khóa đồ", Vector2(204.0, 26.0), "blue")
		CAUISkinRegistry.bind_button(_btn_magic, img_lib, "shop_special", "Hộp Phép", Vector2(96.0, 28.0), "green")
		CAUISkinRegistry.bind_button(_btn_trade, img_lib, "exchange_ok", "Giao dịch", Vector2(96.0, 28.0), "blue")
		CAUISkinRegistry.bind_button(_btn_close, img_lib, "common_close", "Đóng", Vector2(82.0, 28.0), "red")
		if _equip_badge_img != null:
			_equip_badge_img.keep_aspect = true
			_equip_badge_img.bind_sprite(img_lib, ["RPGMyInfo/RPG_MP_IcoEquip"], Vector2.ZERO, false, Vector2(20.0, 20.0), false)
		if _scroll_bar != null:
			_scroll_bar.bind_sprites(img_lib)
	if _avatar_view != null and ctx != null:
		var p_lv: int = ctx.user_dynamic_info.level if ctx.user_dynamic_info != null else 1
		_avatar_view.bind_slot(img_lib, null, ctx.selected_character_id, ctx.get_active_cosmetic_loadout(), ctx.player_name, "inventory", -1, p_lv)
	refresh_inventory()


func _sync_inner_transparency(has_orig_bg: bool) -> void:
	for inner_p: PanelContainer in [_av_box, _det_box, _gpanel]:
		if inner_p == null:
			continue
		if has_orig_bg:
			inner_p.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.92, 0.97, 1.0, 0.36), Color(0.32, 0.68, 0.98, 0.58), 8, 1, 6, 6, 0))
		else:
			CAOrigUI.style_inner_panel(inner_p)


func open_inventory(p_strategy: int = EInvenStrategy.STRAT_MY_INFO) -> void:
	strategy_mode = p_strategy
	refresh_inventory()
	visible = true
	if ctx != null:
		ctx.emit_ui_sound("Bt_c_Pop")
	move_spring_to(Vector2(60.0, 44.0), Vector2(60.0, 24.0))


func close_dialog() -> void:
	visible = false
	dialog_closed.emit()


func refresh_inventory() -> void:
	visible_items.clear()
	var kw: String = search_text.strip_edges().to_lower()
	if ctx != null:
		ctx.ensure_item_master_loaded()
	if ctx != null and ctx.item_inventory != null:
		for ui: UserItem in ctx.item_inventory.items:
			if active_category >= 0 and ui.category != active_category:
				continue
			var disp_name: String = ctx.resolve_item_display_name(ui)
			if not kw.is_empty() and not disp_name.to_lower().contains(kw) and not ui.item_name.to_lower().contains(kw):
				continue
			visible_items.append(ui)
	if _avatar_view != null and ctx != null:
		var p_lv2: int = ctx.user_dynamic_info.level if ctx.user_dynamic_info != null else 1
		_avatar_view.bind_slot(img_lib, null, ctx.selected_character_id, ctx.get_active_cosmetic_loadout(), ctx.player_name, "inventory", -1, p_lv2)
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
		var icon_path: String = ctx.resolve_item_icon_path(ui) if ctx != null else ""
		var disp_name: String = ctx.resolve_item_display_name(ui) if ctx != null else ui.item_name
		slot.set_slot_item(ui.item_id, ui.quantity, icon_path)
		slot.locked = ui.locked
		slot.equipped = ui.equipped
		slot.selected = (selected_item != null and selected_item.item_sn == ui.item_sn)
		slot.tooltip_text = "%s%s" % [disp_name, " [Đang trang bị]" if ui.equipped else ""]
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
		slot.slot_right_clicked.connect(func(_idx: int, _iid: int) -> void:
			selected_item = ui
			_toggle_equip_selected()
		)
		_grid.add_child(slot)

	if visible_items.is_empty():
		var empty := CACtrlLabel.new(0, "Kho đồ trống (hãy mua thêm vật phẩm tại Cửa hàng).")
		empty.apply_body_style(12, CAOrigUI.COL_TEXT_NAVY)
		_grid.add_child(empty)


func _refresh_detail() -> void:
	if _detail_lbl == null:
		return
	if selected_item == null:
		if _sel_icon_img != null:
			_sel_icon_img.bind_image(null)
		if _equip_badge_img != null:
			_equip_badge_img.visible = false
		var cnt: int = visible_items.size()
		_detail_lbl.text = "Tổng số vật phẩm hiển thị: %d\nNhấp chọn một ô để xem chi tiết, trang bị hoặc khóa bảo vệ." % cnt
		return
	if _sel_icon_img != null and img_lib != null:
		_sel_icon_img.keep_aspect = true
		var icon_cands: Array = []
		if ctx != null:
			var resolved_icon: String = ctx.resolve_item_icon_path(selected_item)
			if not resolved_icon.is_empty():
				if resolved_icon.begins_with("res://Assets/"):
					resolved_icon = resolved_icon.substr(13)
				elif resolved_icon.begins_with("Client/Assets/"):
					resolved_icon = resolved_icon.substr(14)
				elif resolved_icon.begins_with("Assets/"):
					resolved_icon = resolved_icon.substr(7)
				icon_cands.append(resolved_icon)
		icon_cands.append("RPGMyInfo/RPG_MP_Item")
		_sel_icon_img.bind_sprite(img_lib, icon_cands, Vector2.ZERO, false, Vector2(40.0, 40.0), false)
	if _equip_badge_img != null:
		_equip_badge_img.visible = selected_item.equipped
	var sel_name: String = ctx.resolve_item_display_name(selected_item) if ctx != null else selected_item.item_name
	var dur: String = "Vĩnh viễn" if selected_item.is_permanent() else ("%d ngày" % selected_item.remaining_days)
	var eq_str: String = "ĐANG TRANG BỊ" if selected_item.equipped else "Trong kho"
	var lk_str: String = "Đã khóa (CUserItemLock)" if selected_item.locked else "Mở"
	_detail_lbl.text = "%s (x%d)\nTrạng thái: %s  |  Khóa: %s\nThời hạn: %s  |  SN: #%d" % [
		sel_name,
		selected_item.quantity,
		eq_str,
		lk_str,
		dur,
		selected_item.item_sn,
	]


func _toggle_equip_selected() -> void:
	if selected_item == null or ctx == null or ctx.item_inventory == null:
		return
	var sel_name: String = ctx.resolve_item_display_name(selected_item)
	if selected_item.equipped:
		ctx.item_inventory.unequip_by_sn(selected_item.item_sn)
		_set_status("Đã tháo trang bị: %s" % sel_name)
		item_equipped_changed.emit(selected_item.item_sn, false)
	else:
		var res: Dictionary = ctx.item_inventory.equip_by_sn_for_char(selected_item.item_sn, ctx.selected_character_id)
		var ok: bool = bool(res.get("ok", false))
		if ok:
			ctx.sync_privileges_from_inventory()
			if selected_item.equip_slot == CosmeticRegistry.SLOT_FLAG:
				ctx.emit_flag_fanfare(CosmeticRegistry.get_spec(selected_item.item_id), ctx.selected_character_id, true)
			else:
				ctx.emit_ui_sound("Bt_c_Success")
			_set_status("Đã trang bị thành công: %s" % sel_name)
			item_equipped_changed.emit(selected_item.item_sn, true)
		else:
			ctx.emit_ui_sound("Bt_c_Cancle")
			_set_status(str(res.get("error", res.get("reason", "Vật phẩm này không thể trang bị trực tiếp."))))
	ctx.sync_active_account_snapshot()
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

	_av_box = PanelContainer.new()
	_av_box.custom_minimum_size = Vector2(204.0, 174.0)
	CAOrigUI.style_inner_panel(_av_box)
	left_vb.add_child(_av_box)

	var av_c := CenterContainer.new()
	_av_box.add_child(av_c)
	_avatar_view = CAGameSlotView.new("inventory", true, "bottom")
	av_c.add_child(_avatar_view)

	_det_box = PanelContainer.new()
	_det_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(_det_box)
	left_vb.add_child(_det_box)

	var det_hb := HBoxContainer.new()
	det_hb.add_theme_constant_override("separation", 6)
	_det_box.add_child(det_hb)

	var icon_col := VBoxContainer.new()
	icon_col.add_theme_constant_override("separation", 4)
	det_hb.add_child(icon_col)

	_sel_icon_img = CACtrlImage.new(0, Vector2.ZERO, Vector2(40.0, 40.0))
	_sel_icon_img.fallback_fill = Color(0.84, 0.93, 1.0, 0.40)
	_sel_icon_img.fallback_border = Color(0.32, 0.64, 0.94, 0.65)
	icon_col.add_child(_sel_icon_img)

	_equip_badge_img = CACtrlImage.new(0, Vector2.ZERO, Vector2(20.0, 20.0))
	_equip_badge_img.visible = false
	icon_col.add_child(_equip_badge_img)

	_detail_lbl = CACtrlLabel.new(0, "")
	_detail_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_detail_lbl.apply_body_style(11, CAOrigUI.COL_TEXT_NAVY, true)
	det_hb.add_child(_detail_lbl)

	var act_row := HBoxContainer.new()
	act_row.add_theme_constant_override("separation", 6)
	left_vb.add_child(act_row)

	_btn_eq = CACtrlButton.new(CMD_EQUIP, Vector2.ZERO)
	_btn_eq.click_sound_wave = "Bt_c_Success"
	_btn_eq.bind_sprite(null, [], Vector2.ZERO, "Trang bị", Vector2(98.0, 28.0), "gold", false)
	_btn_eq.command_triggered.connect(_on_command)
	act_row.add_child(_btn_eq)

	_btn_un = CACtrlButton.new(CMD_UNEQUIP, Vector2.ZERO)
	_btn_un.click_sound_wave = "Bt_c_Cancle"
	_btn_un.bind_sprite(null, [], Vector2.ZERO, "Tháo ra", Vector2(98.0, 28.0), "blue", false)
	_btn_un.command_triggered.connect(_on_command)
	act_row.add_child(_btn_un)

	_btn_lock = CACtrlButton.new(CMD_LOCK_TOGGLE, Vector2.ZERO)
	_btn_lock.click_sound_wave = "Bt_c_CheckBox"
	_btn_lock.bind_sprite(null, [], Vector2.ZERO, "Khóa / Mở khóa đồ", Vector2(204.0, 26.0), "blue", false)
	_btn_lock.command_triggered.connect(_on_command)
	left_vb.add_child(_btn_lock)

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

	_gpanel = PanelContainer.new()
	_gpanel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(_gpanel)
	right_vb.add_child(_gpanel)

	var scroll_row := HBoxContainer.new()
	scroll_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll_row.add_theme_constant_override("separation", 4)
	_gpanel.add_child(scroll_row)

	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	scroll_row.add_child(scroll)

	_grid = GridContainer.new()
	_grid.columns = 6
	_grid.add_theme_constant_override("h_separation", 6)
	_grid.add_theme_constant_override("v_separation", 6)
	scroll.add_child(_grid)

	_scroll_bar = CACtrlScrollBar.new(9412, CACtrlScrollBar.EOrientation.VERTICAL, Vector2(18.0, 260.0))
	_scroll_bar.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll_bar.bind_to_scroll_container(scroll)
	scroll_row.add_child(_scroll_bar)

	# Footer bar
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 8)
	vb.add_child(foot)

	_status_lbl = CACtrlLabel.new(0, "Sẵn sàng quản lý kho đồ.")
	_status_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_status_lbl.apply_outline_style(11, Color(1.0, 0.96, 0.78), Color(0.03, 0.14, 0.36), 2)
	foot.add_child(_status_lbl)

	_btn_magic = CACtrlButton.new(CMD_OPEN_MAGIC, Vector2.ZERO)
	_btn_magic.click_sound_wave = "Bt_c_Pop"
	_btn_magic.bind_sprite(null, [], Vector2.ZERO, "Hộp Phép", Vector2(96.0, 28.0), "green", false)
	_btn_magic.command_triggered.connect(_on_command)
	foot.add_child(_btn_magic)

	_btn_trade = CACtrlButton.new(CMD_OPEN_TRADE, Vector2.ZERO)
	_btn_trade.click_sound_wave = "Bt_c_Pop"
	_btn_trade.bind_sprite(null, [], Vector2.ZERO, "Giao dịch", Vector2(96.0, 28.0), "blue", false)
	_btn_trade.command_triggered.connect(_on_command)
	foot.add_child(_btn_trade)

	_btn_close = CACtrlButton.new(CMD_CLOSE, Vector2.ZERO)
	_btn_close.click_sound_wave = "Bt_c_Out"
	_btn_close.bind_sprite(null, [], Vector2.ZERO, "Đóng", Vector2(82.0, 28.0), "red", false)
	_btn_close.command_triggered.connect(_on_command)
	foot.add_child(_btn_close)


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
			if selected_item != null and ctx != null and ctx.item_inventory != null:
				var lock_res: Dictionary = ctx.item_inventory.toggle_lock_by_sn(selected_item.item_sn)
				if bool(lock_res.get("ok", false)):
					var lock_name: String = ctx.resolve_item_display_name(selected_item)
					_set_status("Đã %s vật phẩm %s." % ["khóa bảo vệ" if selected_item.locked else "mở khóa", lock_name])
					ctx.sync_active_account_snapshot()
					refresh_inventory()
		CMD_OPEN_MAGIC:
			open_magic_box_requested.emit()
		CMD_OPEN_TRADE:
			open_exchange_requested.emit()


func _set_status(msg: String) -> void:
	if _status_lbl != null:
		_status_lbl.text = msg
