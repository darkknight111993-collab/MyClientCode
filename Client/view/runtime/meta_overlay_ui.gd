class_name MetaOverlayUI
extends CanvasLayer

signal overlay_closed
signal inventory_changed

var ctx: AppContext = null
var net_bridge: LanNetBridge = null
var catalog: CatalogDB = null

var _backdrop: ColorRect = null
var _panel: PanelContainer = null
var _tabs: TabContainer = null
var _lucci_label: Label = null
var _status_label: Label = null
var _popup_uidialog: UIDialog = null

var _shop_main_tab_row: HBoxContainer = null
var _shop_sub_tab_row: HBoxContainer = null
var _shop_search_edit: LineEdit = null
var _shop_char_filter: OptionButton = null
var _shop_strict_group_check: CheckBox = null
var _shop_count_label: Label = null
var _shop_detail_label: Label = null
var _shop_list: ItemList = null
var _shop_main_idx: int = 0
var _shop_sub_idx: int = 0
var _filtered_shop_items: Array[ShopItem] = []

var _inv_list: ItemList = null
var _inv_preview_char_slot: CenterContainer = null
var _inv_preview_bomb_slot: CenterContainer = null
var _inv_preview_info: Label = null
var _quest_label: Label = null
var _ladder_label: Label = null
var _guild_label: Label = null
var _guild_input: LineEdit = null

var _lan_status_label: Label = null
var _lan_ip_edit: LineEdit = null
var _lan_port_edit: LineEdit = null

var img_lib: CAImageLib = null
var _sub_scrim: ColorRect = null
var _sub_dialogs: Array[Control] = []
var _sub_dialogs_bound: bool = false
var _buy_present_dlg: ShopBuyPresentDlgView = null
var _special_market_dlg: ShopSpecialMarketDlgView = null
var _inventory_dlg: InventoryWndView = null
var _pet_dlg: PetAndCompanionWndView = null
var _magic_box_dlg: MagicBoxAndRewardDlgView = null
var _exchange_dlg: ExchangeAndScrollViews = null
var _social_dlg: SocialChatFriendDlgView = null
var _couple_dlg: CoupleDlgView = null
var _guild_dlg: GuildWndView = null
var _ranking_dlg: RankingLadderWndView = null
var _quest_dlg: QuestTitleWndView = null
var _event_dlg: EventNaviWndView = null


func _ready() -> void:
	layer = 15
	visible = false

	_backdrop = ColorRect.new()
	_backdrop.color = Color(0.02, 0.08, 0.22, 0.68)
	_backdrop.position = Vector2.ZERO
	_backdrop.size = Vector2(800.0, 600.0)
	add_child(_backdrop)

	_panel = PanelContainer.new()
	_panel.position = Vector2(46.0, 30.0)
	_panel.size = Vector2(708.0, 540.0)
	CAOrigUI.style_dialog_panel(_panel)
	add_child(_panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	_panel.add_child(vb)

	vb.add_child(CAOrigUI.make_dialog_header("CỬA HÀNG • KHO ĐỒ • NHIỆM VỤ • MẠNG LAN", Callable(self, "close_overlay")))

	var top := PanelContainer.new()
	CAOrigUI.style_inner_panel(top, Color(0.98, 0.96, 0.84))
	vb.add_child(top)

	var top_row := HBoxContainer.new()
	top.add_child(top_row)

	_lucci_label = CACtrlLabel.new(9030, "Lucci: 5000")
	_lucci_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_label_body(_lucci_label, 14, Color(0.45, 0.22, 0.0))
	top_row.add_child(_lucci_label)

	var btn_close := CACtrlButton.new(9001)
	btn_close.bind_sprite(null, [], Vector2.ZERO, "Đóng (Esc)", Vector2(92.0, 28.0), "red", false)
	btn_close.pressed.connect(close_overlay)
	top_row.add_child(btn_close)

	_tabs = TabContainer.new()
	_tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_tabs.add_theme_stylebox_override("panel", CAOrigUI.make_box(CAOrigUI.COL_INNER_ICE, CAOrigUI.COL_CARD_BORDER, 10, 2, 10, 8, 0))
	vb.add_child(_tabs)

	_build_shop_tab()
	_build_inventory_tab()
	_build_social_tab()
	_build_lan_tab()

	var st_box := PanelContainer.new()
	st_box.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.06, 0.30, 0.62), CAOrigUI.COL_FRAME_DARK, 8, 2, 8, 4, 0))
	vb.add_child(st_box)

	_status_label = CACtrlLabel.new(9031, "Sẵn sàng mua sắm và trang bị!")
	CAOrigUI.style_label_title(_status_label, 12, Color(0.88, 1.0, 0.86))
	st_box.add_child(_status_label)

	_build_sub_dialogs()


func bind_runtime(p_ctx: AppContext, p_net: LanNetBridge, p_catalog: CatalogDB = null) -> void:
	ctx = p_ctx
	net_bridge = p_net
	catalog = p_catalog
	img_lib = catalog.get_shared_image_lib() if catalog != null else CAImageLib.new(null)
	_sub_dialogs_bound = false


func _ensure_meta_bound() -> void:
	if _sub_dialogs_bound:
		return
	_sub_dialogs_bound = true
	if _panel != null:
		CAOrigUI.style_dialog_panel(_panel, catalog, "MyInfo/Dlg_MI-Dialog")
	CAUISkinRegistry.bind_tree_buttons(self, img_lib, {
		9001: "common_close",
		9002: "shop_buy",
		9003: "shop_special",
		9004: "shop_gift",
		9005: "shop_special",
		9006: "exchange_ok",
		9007: "inven_equip",
		9008: "shop_magic_open",
		9009: "shop_inven",
		9010: "shop_pet",
		9011: "shop_magic_open",
	})
	if ctx != null:
		ctx.ensure_shop_catalog_loaded()
	_bind_sub_dialogs_context()
	_rebuild_shop_tabs()
	refresh_all()


func open_tab(tab_index: int = 0) -> void:
	_ensure_meta_bound()
	visible = true
	_close_sub_dialogs()
	if ctx != null:
		ctx.ensure_shop_catalog_loaded()
		if _shop_main_tab_row != null and _shop_main_tab_row.get_child_count() == 0:
			_rebuild_shop_tabs()
	if ctx != null and ctx.window_man != null and _popup_uidialog == null:
		_popup_uidialog = ShopInventoryPopupDlg.new()
		_popup_uidialog.create({"id": 5010}, true)
		ctx.window_man.push_dialog(_popup_uidialog)
	if _tabs != null and tab_index >= 0 and tab_index < _tabs.get_tab_count():
		_tabs.current_tab = tab_index
	refresh_all()


func close_overlay() -> void:
	_close_sub_dialogs()
	visible = false
	if ctx != null and ctx.window_man != null and _popup_uidialog != null:
		ctx.window_man.pop_dialog(_popup_uidialog)
		_popup_uidialog = null
	overlay_closed.emit()


func _build_shop_tab() -> void:
	var box := VBoxContainer.new()
	box.name = "Cửa Hàng"
	box.add_theme_constant_override("separation", 5)
	_tabs.add_child(box)

	_shop_main_tab_row = HBoxContainer.new()
	_shop_main_tab_row.add_theme_constant_override("separation", 6)
	box.add_child(_shop_main_tab_row)

	var sub_bar := PanelContainer.new()
	sub_bar.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.84, 0.94, 1.0), CAOrigUI.COL_CARD_BORDER, 8, 1, 6, 4, 0))
	box.add_child(sub_bar)

	_shop_sub_tab_row = HBoxContainer.new()
	_shop_sub_tab_row.add_theme_constant_override("separation", 4)
	sub_bar.add_child(_shop_sub_tab_row)

	var filter_row := HBoxContainer.new()
	filter_row.add_theme_constant_override("separation", 6)
	box.add_child(filter_row)

	_shop_search_edit = CACtrlEdit.new(9020)
	_shop_search_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_shop_search_edit.custom_minimum_size = Vector2(180.0, 28.0)
	_shop_search_edit.placeholder_text = "Tìm tên hoặc mã vật phẩm..."
	_shop_search_edit.clear_button_enabled = true
	CAOrigUI.style_line_edit(_shop_search_edit)
	_shop_search_edit.text_changed.connect(func(_new_text: String) -> void: _refresh_shop_list())
	filter_row.add_child(_shop_search_edit)

	_shop_char_filter = OptionButton.new()
	_shop_char_filter.custom_minimum_size = Vector2(175.0, 28.0)
	CAOrigUI.style_option_button(_shop_char_filter)
	_shop_char_filter.add_item("Tất cả nhân vật", -1)
	_shop_char_filter.add_item("NV đang chọn", -2)
	for cid in range(8):
		_shop_char_filter.add_item("C%02d • %s" % [cid, CAOrigUI.get_char_vn_name(cid)], cid)
	_shop_char_filter.select(0)
	_shop_char_filter.item_selected.connect(func(_idx: int) -> void: _refresh_shop_list())
	filter_row.add_child(_shop_char_filter)

	_shop_strict_group_check = CheckBox.new()
	_shop_strict_group_check.text = "Đúng nhóm dáng"
	_shop_strict_group_check.button_pressed = true
	_shop_strict_group_check.add_theme_color_override("font_color", CAOrigUI.COL_TEXT_NAVY)
	_shop_strict_group_check.add_theme_font_size_override("font_size", 11)
	_shop_strict_group_check.toggled.connect(func(_pressed: bool) -> void: _refresh_shop_list())
	filter_row.add_child(_shop_strict_group_check)

	_shop_count_label = CACtrlLabel.new(9032, "0 món")
	_shop_count_label.custom_minimum_size = Vector2(88.0, 0.0)
	_shop_count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	CAOrigUI.style_label_body(_shop_count_label, 11, CAOrigUI.COL_TEXT_SUB)
	filter_row.add_child(_shop_count_label)

	_shop_list = ItemList.new()
	_shop_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_item_list(_shop_list)
	_shop_list.item_selected.connect(func(_idx: int) -> void: _update_shop_detail_label())
	box.add_child(_shop_list)

	var detail_box := PanelContainer.new()
	detail_box.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.95, 0.99, 1.0), CAOrigUI.COL_CARD_BORDER, 7, 1, 8, 4, 0))
	box.add_child(detail_box)

	_shop_detail_label = CACtrlLabel.new(9033, "Chọn vật phẩm để xem chi tiết...")
	_shop_detail_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CAOrigUI.style_label_body(_shop_detail_label, 11, CAOrigUI.COL_TEXT_NAVY)
	detail_box.add_child(_shop_detail_label)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	box.add_child(row)

	var btn_buy := CACtrlButton.new(9002)
	btn_buy.bind_sprite(null, [], Vector2.ZERO, "MUA VẬT PHẨM ĐÃ CHỌN", Vector2(168.0, 32.0), "gold", false)
	btn_buy.pressed.connect(_on_buy_pressed)
	row.add_child(btn_buy)

	var btn_gacha := CACtrlButton.new(9003)
	btn_gacha.bind_sprite(null, [], Vector2.ZERO, "GACHAPON (500)", Vector2(124.0, 32.0), "purple", false)
	btn_gacha.pressed.connect(_on_gacha_pressed)
	row.add_child(btn_gacha)

	var btn_gift_lucci := CACtrlButton.new(9004)
	btn_gift_lucci.bind_sprite(null, [], Vector2.ZERO, "Tặng / Đổi Lucci", Vector2(120.0, 32.0), "blue", false)
	btn_gift_lucci.pressed.connect(func() -> void: open_sub_dialog("buy_present"))
	row.add_child(btn_gift_lucci)

	var btn_special := CACtrlButton.new(9005)
	btn_special.bind_sprite(null, [], Vector2.ZERO, "Chợ ĐB / Bbokki", Vector2(118.0, 32.0), "orange", false)
	btn_special.pressed.connect(func() -> void: open_sub_dialog("special_market"))
	row.add_child(btn_special)

	var btn_exchange := CACtrlButton.new(9006)
	btn_exchange.bind_sprite(null, [], Vector2.ZERO, "Giao dịch", Vector2(86.0, 32.0), "green", false)
	btn_exchange.pressed.connect(func() -> void: open_sub_dialog("exchange"))
	row.add_child(btn_exchange)


func _build_inventory_tab() -> void:
	var box := VBoxContainer.new()
	box.name = "Kho Đồ & Pet"
	box.add_theme_constant_override("separation", 8)
	_tabs.add_child(box)

	var prev_card := PanelContainer.new()
	CAOrigUI.style_inner_panel(prev_card, Color(0.95, 0.99, 1.0))
	box.add_child(prev_card)

	var prev_row := HBoxContainer.new()
	prev_row.add_theme_constant_override("separation", 12)
	prev_card.add_child(prev_row)

	_inv_preview_char_slot = CenterContainer.new()
	_inv_preview_char_slot.custom_minimum_size = Vector2(76.0, 76.0)
	prev_row.add_child(_inv_preview_char_slot)

	_inv_preview_bomb_slot = CenterContainer.new()
	_inv_preview_bomb_slot.custom_minimum_size = Vector2(56.0, 56.0)
	prev_row.add_child(_inv_preview_bomb_slot)

	_inv_preview_info = CACtrlLabel.new(9034, "Xem trước trang trí nhân vật và bóng nước...")
	_inv_preview_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inv_preview_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CAOrigUI.style_label_body(_inv_preview_info, 12)
	prev_row.add_child(_inv_preview_info)

	_inv_list = ItemList.new()
	_inv_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_item_list(_inv_list)
	box.add_child(_inv_list)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	box.add_child(row)

	var btn_equip := CACtrlButton.new(9007)
	btn_equip.bind_sprite(null, [], Vector2.ZERO, "TRANG BỊ / THÁO", Vector2(138.0, 34.0), "green", false)
	btn_equip.pressed.connect(_on_toggle_equip_pressed)
	row.add_child(btn_equip)

	var btn_synth := CACtrlButton.new(9008)
	btn_synth.bind_sprite(null, [], Vector2.ZERO, "GHÉP MAGICBOX", Vector2(130.0, 34.0), "purple", false)
	btn_synth.pressed.connect(_on_magic_box_pressed)
	row.add_child(btn_synth)

	var btn_inv_grid := CACtrlButton.new(9009)
	btn_inv_grid.bind_sprite(null, [], Vector2.ZERO, "Kho Đồ Lưới", Vector2(106.0, 34.0), "blue", false)
	btn_inv_grid.pressed.connect(func() -> void: open_sub_dialog("inventory"))
	row.add_child(btn_inv_grid)

	var btn_pet_wnd := CACtrlButton.new(9010)
	btn_pet_wnd.bind_sprite(null, [], Vector2.ZERO, "Thú Cưng & AI", Vector2(114.0, 34.0), "gold", false)
	btn_pet_wnd.pressed.connect(func() -> void: open_sub_dialog("pet"))
	row.add_child(btn_pet_wnd)

	var btn_mbox_g4 := CACtrlButton.new(9011)
	btn_mbox_g4.bind_sprite(null, [], Vector2.ZERO, "Hộp Phép Thuật", Vector2(116.0, 34.0), "orange", false)
	btn_mbox_g4.pressed.connect(func() -> void: open_sub_dialog("magic_box"))
	row.add_child(btn_mbox_g4)


func _build_social_tab() -> void:
	var box := VBoxContainer.new()
	box.name = "Nhiệm Vụ / Bang"
	box.add_theme_constant_override("separation", 6)
	_tabs.add_child(box)

	var g5_bar := HBoxContainer.new()
	g5_bar.add_theme_constant_override("separation", 4)
	box.add_child(g5_bar)
	var social_launchers: Array = [
		["Bạn bè / Chat", "social", "blue"],
		["Cặp đôi", "couple", "purple"],
		["Bang hội", "guild", "gold"],
		["Xếp hạng", "ranking", "orange"],
		["Nhiệm vụ / Title", "quest", "green"],
		["Sự kiện", "event", "blue"],
	]
	var sl_idx: int = 0
	for sl_raw in social_launchers:
		var sl: Array = sl_raw as Array
		var sbtn := CACtrlButton.new(9040 + sl_idx)
		sbtn.bind_sprite(null, [], Vector2.ZERO, str(sl[0]), Vector2(0.0, 26.0), str(sl[2]), false)
		sbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sbtn.add_theme_font_size_override("font_size", 11)
		var cap_k: String = str(sl[1])
		sbtn.pressed.connect(func() -> void: open_sub_dialog(cap_k))
		g5_bar.add_child(sbtn)
		sl_idx += 1

	_quest_label = CACtrlLabel.new(9035, "")
	_quest_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CAOrigUI.style_label_body(_quest_label, 12)
	box.add_child(_quest_label)

	var btn_claim := CACtrlButton.new(9046)
	btn_claim.bind_sprite(null, [], Vector2.ZERO, "NHẬN THƯỞNG NHIỆM VỤ ĐÃ HOÀN THÀNH", Vector2(0.0, 30.0), "green", false)
	btn_claim.pressed.connect(_on_claim_quests_pressed)
	box.add_child(btn_claim)

	_ladder_label = CACtrlLabel.new(9036, "")
	_ladder_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CAOrigUI.style_label_body(_ladder_label, 12)
	box.add_child(_ladder_label)

	_guild_label = CACtrlLabel.new(9037, "")
	_guild_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_guild_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CAOrigUI.style_label_body(_guild_label, 12)
	box.add_child(_guild_label)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	box.add_child(row)

	_guild_input = CACtrlEdit.new(9050, 96, false)
	_guild_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_guild_input.placeholder_text = "Nhắn tin Bang hội..."
	CAOrigUI.style_line_edit(_guild_input)
	row.add_child(_guild_input)

	var btn_post := CACtrlButton.new(9047)
	btn_post.bind_sprite(null, [], Vector2.ZERO, "Gửi Bang", Vector2(88.0, 28.0), "blue", false)
	btn_post.pressed.connect(_on_send_guild_pressed)
	row.add_child(btn_post)


func _build_lan_tab() -> void:
	var box := VBoxContainer.new()
	box.name = "Mạng LAN (UDP)"
	box.add_theme_constant_override("separation", 8)
	_tabs.add_child(box)

	var st_card := PanelContainer.new()
	CAOrigUI.style_inner_panel(st_card, Color(0.95, 0.99, 1.0))
	box.add_child(st_card)

	_lan_status_label = CACtrlLabel.new(9038, "")
	_lan_status_label.custom_minimum_size = Vector2(0.0, 76.0)
	_lan_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CAOrigUI.style_label_body(_lan_status_label, 13)
	st_card.add_child(_lan_status_label)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 8)
	box.add_child(grid)

	var lbl_ip := CACtrlLabel.new(9039, "Địa chỉ IP máy chủ (Host):")
	CAOrigUI.style_label_body(lbl_ip, 13)
	grid.add_child(lbl_ip)

	_lan_ip_edit = CACtrlEdit.new(9051, 48, false)
	_lan_ip_edit.text = "127.0.0.1"
	_lan_ip_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_line_edit(_lan_ip_edit)
	grid.add_child(_lan_ip_edit)

	var lbl_port := CACtrlLabel.new(9048, "Cổng UDP:")
	CAOrigUI.style_label_body(lbl_port, 13)
	grid.add_child(lbl_port)

	_lan_port_edit = CACtrlEdit.new(9052, 12, false)
	_lan_port_edit.text = str(LanNetBridge.DEFAULT_PORT)
	_lan_port_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_line_edit(_lan_port_edit)
	grid.add_child(_lan_port_edit)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	box.add_child(row)

	var btn_host := CACtrlButton.new(9053)
	btn_host.bind_sprite(null, [], Vector2.ZERO, "MỞ PHÒNG LAN (HOST)", Vector2(168.0, 30.0), "gold", false)
	btn_host.pressed.connect(_on_host_lan_pressed)
	row.add_child(btn_host)

	var btn_join := CACtrlButton.new(9054)
	btn_join.bind_sprite(null, [], Vector2.ZERO, "THAM GIA LAN (JOIN)", Vector2(164.0, 30.0), "green", false)
	btn_join.pressed.connect(_on_join_lan_pressed)
	row.add_child(btn_join)

	var btn_disc := CACtrlButton.new(9055)
	btn_disc.bind_sprite(null, [], Vector2.ZERO, "NGẮT KẾT NỐI", Vector2(130.0, 30.0), "red", false)
	btn_disc.pressed.connect(_on_disconnect_lan_pressed)
	row.add_child(btn_disc)


func refresh_all() -> void:
	if ctx == null:
		return
	var bal: int = ctx.item_inventory.lucci_balance if ctx.item_inventory != null else 0
	var cash: int = ctx.item_inventory.cash_balance if ctx.item_inventory != null else 0
	var lvl: int = ctx.user_dynamic_info.level if ctx.user_dynamic_info != null else 1
	var wins: int = ctx.user_dynamic_info.wins if ctx.user_dynamic_info != null else 0
	var losses: int = ctx.user_dynamic_info.losses if ctx.user_dynamic_info != null else 0
	_lucci_label.text = "%s (%s • Lv.%d • %dT-%dB)  |  Lucci: %d  |  Cash: %d" % [
		ctx.player_name,
		CAOrigUI.get_char_vn_name(ctx.selected_character_id),
		lvl,
		wins,
		losses,
		bal,
		cash,
	]

	# Shop list
	if _shop_main_tab_row != null and _shop_main_tab_row.get_child_count() == 0:
		_rebuild_shop_tabs()
	_refresh_shop_list()

	# Inventory list + live cosmetic preview
	_inv_list.clear()
	for ui: UserItem in ctx.item_inventory.items:
		var eq_tag: String = "[ĐANG ĐEO] " if ui.equipped else ""
		var exp_tag: String = "[HẾT HẠN] " if ui.is_expired() else ""
		var lock_tag: String = "[KHÓA] " if ui.locked else ""
		var badge: String = CosmeticRegistry.format_item_badge(ui.item_id, ui.equip_slot)
		var compat_tag: String = ""
		if ui.equip_slot >= 0 and not bool(CosmeticRegistry.can_char_equip_item(ui.item_id, ctx.selected_character_id).get("ok", true)):
			compat_tag = "[KHÁC NHÓM] "
		_inv_list.add_item("#%d %s%s%s%s%s %s (x%d)" % [ui.item_sn, eq_tag, exp_tag, lock_tag, compat_tag, badge, ui.item_name, ui.quantity])
	if _inv_list.item_count > 0:
		_inv_list.select(0)
	_refresh_inventory_preview()

	# Quests / Ladder / Guild
	var q_lines: Array[String] = ["NHIỆM VỤ HÀNG NGÀY:"]
	for qid in ctx.quest_log.quests.keys():
		var q: Dictionary = ctx.quest_log.quests[qid] as Dictionary
		var st_txt: String = "Đang làm"
		if int(q.get("state", 0)) == UserQuestLog.STATE_COMPLETED:
			st_txt = "ĐỦ ĐIỀU KIỆN NHẬN THƯỞNG!"
		elif int(q.get("state", 0)) == UserQuestLog.STATE_CLAIMED:
			st_txt = "Đã nhận"
		q_lines.append("  • %s: %d/%d (+%d Lucci) [%s]" % [
			str(q.get("title", "Nhiệm vụ")),
			int(q.get("progress", 0)),
			int(q.get("goal", 1)),
			int(q.get("reward_lucci", 0)),
			st_txt,
		])
	_quest_label.text = "\n".join(q_lines)

	var board: Array[LadderInfo] = ctx.ladder_man.get_leaderboard()
	var l_lines: Array[String] = ["BẢNG XẾP HẠNG ĐẤU HẠNG (TOP 5 / %d):" % board.size()]
	if board.is_empty():
		l_lines.append("  Hãy chơi chế độ Đấu Hạng (Ladder) để ghi nhận điểm xếp hạng!")
	else:
		var show_cnt: int = mini(board.size(), 5)
		for bi in range(show_cnt):
			var entry: LadderInfo = board[bi]
			l_lines.append("  #%d %s — %d điểm (%dT/%dB)" % [bi + 1, entry.player_name, entry.rating, entry.wins, entry.losses])
	_ladder_label.text = "\n".join(l_lines)

	var couple_line: String = "Cặp đôi: %s (%s • %d điểm tình yêu • %d ngày)" % [ctx.couple_mgr.partner_name, ctx.couple_mgr.ring_name, ctx.couple_mgr.love_points, ctx.couple_mgr.days_together] if (ctx.couple_mgr != null and ctx.couple_mgr.is_coupled()) else "Cặp đôi: Chưa kết đôi"
	var fr_line: String = "Bạn bè (%d): %s" % [ctx.active_friends.size(), ", ".join(ctx.active_friends)] if not ctx.active_friends.is_empty() else "Bạn bè: Chưa có"
	var g_lines: Array[String] = [couple_line, fr_line, "BANG HỘI: %s" % ctx.guild_msg_mgr.notice_text]
	for gm: Dictionary in ctx.guild_msg_mgr.messages:
		g_lines.append("  [%s] %s" % [str(gm.get("sender", "?")), str(gm.get("body", ""))])
	_guild_label.text = "\n".join(g_lines)

	# LAN status
	var net_st: String = net_bridge.status_text if net_bridge != null else "Chưa gắn mạng"
	var peers: int = ctx.udp_peer_man.get_peer_count() if ctx.udp_peer_man != null else 0
	var rtt: int = ctx.net_sync_man.rtt_ms if ctx.net_sync_man != null else 0
	var est_tick: int = ctx.net_sync_man.get_estimated_server_tick() if ctx.net_sync_man != null else 0
	_lan_status_label.text = "Trạng thái: %s\nSố máy UDP đã kết nối: %d\nĐộ trễ NetSyncMan (RTT): %d ms  |  Server Tick: %d" % [
		net_st,
		peers,
		rtt,
		est_tick,
	]


func _rebuild_shop_tabs() -> void:
	if _shop_main_tab_row == null or _shop_sub_tab_row == null:
		return
	for ch in _shop_main_tab_row.get_children():
		ch.queue_free()
	for ch in _shop_sub_tab_row.get_children():
		ch.queue_free()
	if ctx == null or ctx.shop_groups.is_empty():
		return

	_shop_main_idx = clampi(_shop_main_idx, 0, ctx.shop_groups.size() - 1)
	for mi in range(ctx.shop_groups.size()):
		var tab_d: Dictionary = ctx.shop_groups[mi]
		var btn := CACtrlButton.new(9060 + mi)
		btn.bind_sprite(null, [], Vector2.ZERO, str(tab_d.get("name_vng_2015", tab_d.get("key", "Tab"))), Vector2(0.0, 28.0), "gold" if mi == _shop_main_idx else "blue", false)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.add_theme_font_size_override("font_size", 12)
		var cap_mi: int = mi
		btn.pressed.connect(func() -> void: _select_shop_main_tab(cap_mi))
		_shop_main_tab_row.add_child(btn)

	var active_main: Dictionary = ctx.shop_groups[_shop_main_idx]
	var raw_subs: Variant = active_main.get("sub_tabs", [])
	if raw_subs is Array:
		var subs: Array = raw_subs as Array
		_shop_sub_idx = clampi(_shop_sub_idx, 0, maxi(subs.size() - 1, 0))
		for si in range(subs.size()):
			if not (subs[si] is Dictionary):
				continue
			var sub_d: Dictionary = subs[si] as Dictionary
			var sbtn := CACtrlButton.new(9080 + si)
			sbtn.bind_sprite(null, [], Vector2.ZERO, str(sub_d.get("name_vng_2015", sub_d.get("shop_group_id", "Sub"))), Vector2(0.0, 25.0), "orange" if si == _shop_sub_idx else "card", false)
			sbtn.add_theme_font_size_override("font_size", 11)
			var cap_si: int = si
			sbtn.pressed.connect(func() -> void: _select_shop_sub_tab(cap_si))
			_shop_sub_tab_row.add_child(sbtn)


func _select_shop_main_tab(idx: int) -> void:
	_shop_main_idx = idx
	_shop_sub_idx = 0
	_rebuild_shop_tabs()
	_refresh_shop_list()


func _select_shop_sub_tab(idx: int) -> void:
	_shop_sub_idx = idx
	_rebuild_shop_tabs()
	_refresh_shop_list()


func _get_selected_filter_char_id() -> int:
	if _shop_char_filter == null or ctx == null:
		return -1
	var sel_id: int = _shop_char_filter.get_selected_id()
	if sel_id == -2:
		return ctx.selected_character_id
	return sel_id


func _refresh_shop_list() -> void:
	if ctx == null or _shop_list == null:
		return
	_shop_list.clear()
	_filtered_shop_items.clear()

	var query: String = _shop_search_edit.text if _shop_search_edit != null else ""
	var filter_char: int = _get_selected_filter_char_id()
	var strict_grp: bool = _shop_strict_group_check.button_pressed if _shop_strict_group_check != null else false
	if _shop_strict_group_check != null:
		_shop_strict_group_check.disabled = (filter_char < 0)

	if ctx.shop_groups.is_empty():
		var q_low: String = query.strip_edges().to_lower()
		for si: ShopItem in ctx.shop_catalog:
			if filter_char >= 0 and not si.is_compatible_with_char(filter_char, strict_grp):
				continue
			if not q_low.is_empty() and not (q_low in si.item_name.to_lower()):
				continue
			_filtered_shop_items.append(si)
	else:
		_shop_main_idx = clampi(_shop_main_idx, 0, ctx.shop_groups.size() - 1)
		var main_d: Dictionary = ctx.shop_groups[_shop_main_idx]
		var main_key: String = str(main_d.get("key", ""))
		var subs: Array = main_d.get("sub_tabs", []) as Array
		var sub_d: Dictionary = {}
		if not subs.is_empty():
			_shop_sub_idx = clampi(_shop_sub_idx, 0, subs.size() - 1)
			if subs[_shop_sub_idx] is Dictionary:
				sub_d = subs[_shop_sub_idx] as Dictionary
		_filtered_shop_items = ctx.filter_shop_items(main_key, sub_d, query, filter_char, strict_grp)
		var q_global: String = query.strip_edges().to_lower()
		if _filtered_shop_items.is_empty() and not q_global.is_empty():
			for si_all: ShopItem in ctx.shop_catalog:
				if si_all == null:
					continue
				if filter_char >= 0 and not si_all.is_compatible_with_char(filter_char, strict_grp):
					continue
				if q_global in si_all.item_name.to_lower() or q_global in si_all.item_code.to_lower() or q_global in si_all.master_id.to_lower():
					_filtered_shop_items.append(si_all)

	for si: ShopItem in _filtered_shop_items:
		var tags: String = ""
		if si.is_hot:
			tags += "[HOT] "
		elif si.is_new:
			tags += "[MỚI] "
		elif si.badge == "free":
			tags += "[FREE] "
		elif si.badge == "event":
			tags += "[EVENT] "
		if si.sale_percent > 0:
			tags += "[-%d%%] " % si.sale_percent
		var compat_tag: String = "[%s]" % si.get_compat_label()
		var compat_warn: String = ""
		if not si.is_compatible_with_char(ctx.selected_character_id, true):
			compat_warn = " [KHÁC NHÓM]"
		var qty_txt: String = " (x%d)" % si.stack_count if si.stack_count > 1 else ""
		_shop_list.add_item("%s%s %s%s%s  —  %d %s" % [
			tags,
			compat_tag,
			si.item_name,
			qty_txt,
			compat_warn,
			si.get_final_price(),
			si.get_currency_label(),
		])

	if _shop_count_label != null:
		_shop_count_label.text = "%d / %d món" % [_filtered_shop_items.size(), ctx.shop_catalog.size()]

	if _shop_list.item_count > 0:
		_shop_list.select(0)
	_update_shop_detail_label()


func _update_shop_detail_label() -> void:
	if _shop_detail_label == null or _shop_list == null:
		return
	var sel: PackedInt32Array = _shop_list.get_selected_items()
	if sel.is_empty():
		_shop_detail_label.text = "Không có vật phẩm phù hợp bộ lọc hiện tại."
		return
	var idx: int = sel[0]
	if idx < 0 or idx >= _filtered_shop_items.size():
		return
	var si: ShopItem = _filtered_shop_items[idx]
	var code_txt: String = si.item_code if not si.item_code.is_empty() else ("ID #%d" % si.item_id)
	var pos_txt: String = si.attach_position if not si.attach_position.is_empty() else CosmeticRegistry.get_slot_vn_label(si.equip_slot)
	_shop_detail_label.text = "%s (%s)  •  Vị trí: %s  •  Tương thích: %s  •  Giá: %d %s" % [
		si.item_name,
		code_txt,
		pos_txt,
		si.get_compat_label(),
		si.get_final_price(),
		si.get_currency_label(),
	]


func _on_buy_pressed() -> void:
	if ctx == null or _shop_list == null:
		return
	var sel: PackedInt32Array = _shop_list.get_selected_items()
	if sel.is_empty():
		return
	var idx: int = sel[0]
	if idx < 0 or idx >= _filtered_shop_items.size():
		return
	var si: ShopItem = _filtered_shop_items[idx]
	var buy_dlg := ItemBuyDlg.new()
	buy_dlg.open_for_item(si, 1)
	var bought: UserItem = buy_dlg.confirm_purchase(ctx.item_inventory)
	if bought != null:
		ctx.lucci_display.set_lucci(ctx.item_inventory.lucci_balance, false)
		ctx.sync_inventory_managers()
		ctx.sync_privileges_from_inventory()
		ctx.sync_active_account_snapshot()
		ctx.emit_ui_sound("Bt_c_Buy")
		_status_label.text = "Đã mua thành công: %s! (Còn lại: %d Lucci | %d Cash)" % [
			bought.item_name,
			ctx.item_inventory.lucci_balance,
			ctx.item_inventory.cash_balance,
		]
		inventory_changed.emit()
	else:
		ctx.emit_ui_sound("Bt_c_Cancle")
		_status_label.text = "Mua thất bại: Không đủ %s (%d %s)." % [
			si.get_currency_label(),
			si.get_final_price(),
			si.get_currency_label(),
		]
	refresh_all()


func _on_gacha_pressed() -> void:
	if ctx == null:
		return
	var won: UserItem = ctx.gachapon.roll(ctx.item_inventory)
	if won != null:
		ctx.lucci_display.set_lucci(ctx.item_inventory.lucci_balance, false)
		ctx.sync_privileges_from_inventory()
		ctx.sync_active_account_snapshot()
		ctx.emit_ui_sound("Bt_c_Success")
		_status_label.text = "Chúc mừng! Quay Gachapon trúng: %s!" % won.item_name
		inventory_changed.emit()
	else:
		_status_label.text = "Cần %d Lucci để quay Gachapon." % ctx.gachapon.roll_cost_lucci
	refresh_all()


func _refresh_inventory_preview() -> void:
	if ctx == null or _inv_preview_char_slot == null or _inv_preview_bomb_slot == null or _inv_preview_info == null:
		return
	for ch in _inv_preview_char_slot.get_children():
		ch.queue_free()
	for ch in _inv_preview_bomb_slot.get_children():
		ch.queue_free()
	var loadout: Dictionary = ctx.get_active_cosmetic_loadout()
	_inv_preview_char_slot.add_child(CAOrigUI.create_char_portrait(ctx.selected_character_id, catalog, Vector2(72.0, 72.0), loadout))
	var bomb_deco_id: int = int(loadout.get("bomb_deco_id", 0))
	_inv_preview_bomb_slot.add_child(CAOrigUI.create_bomb_preview(bomb_deco_id, catalog, Vector2(52.0, 52.0)))

	var grp: String = CosmeticRegistry.get_char_body_group(ctx.selected_character_id)
	var grp_label: String = CosmeticRegistry.get_group_vn_label(grp)
	var frame_d: Dictionary = loadout.get("frame", {}) as Dictionary
	var flag_d: Dictionary = loadout.get("flag", {}) as Dictionary
	var head_d: Dictionary = loadout.get("head", {}) as Dictionary
	var cloth_d: Dictionary = loadout.get("cloth", {}) as Dictionary
	var acc_d: Dictionary = loadout.get("accessory", {}) as Dictionary
	var eff_d: Dictionary = loadout.get("effect", {}) as Dictionary
	var mb_d: Dictionary = loadout.get("motion_blur", {}) as Dictionary
	var bomb_d: Dictionary = loadout.get("bomb_spec", {}) as Dictionary
	var parts: Array[String] = []
	if not frame_d.is_empty():
		parts.append("Khung: %s" % str(frame_d.get("name_vn", "")))
	if not flag_d.is_empty():
		parts.append("Cờ: %s" % str(flag_d.get("name_vn", "")))
	if not head_d.is_empty():
		parts.append("Mũ: %s" % str(head_d.get("name_vn", "")))
	if not cloth_d.is_empty():
		parts.append("Áo: %s" % str(cloth_d.get("name_vn", "")))
	if not acc_d.is_empty():
		parts.append("Cánh: %s" % str(acc_d.get("name_vn", "")))
	if not eff_d.is_empty():
		parts.append("Hiệu ứng: %s" % str(eff_d.get("name_vn", "")))
	if not mb_d.is_empty():
		var adv_tag: String = " + Adv" if bool(loadout.get("adv_motion_blur", false)) else ""
		parts.append("Vệt chạy: %s%s" % [str(mb_d.get("name_vn", "")), adv_tag])
	elif bool(loadout.get("adv_motion_blur", false)):
		parts.append("AdvMotionBlur: Bật")
	var bomb_txt: String = str(bomb_d.get("name_vn", "Bóng Nước Cơ Bản")) if not bomb_d.is_empty() else "Bóng Nước Cơ Bản"
	var eq_summary: String = ", ".join(parts) if not parts.is_empty() else "Chưa đeo trang trí"
	var privs: Dictionary = ctx.get_privilege_summary()
	var priv_tags: Array = privs.get("tags", []) as Array
	var priv_line: String = ("\nĐặc quyền: %s" % ", ".join(priv_tags)) if not priv_tags.is_empty() else ""
	_inv_preview_info.text = "%s (%s) • %d món đang hiển thị\nTrang trí: %s\nBóng nước: %s%s" % [
		CAOrigUI.get_char_vn_name(ctx.selected_character_id),
		grp_label,
		CosmeticRegistry.count_active_cosmetics(loadout),
		eq_summary,
		bomb_txt,
		priv_line,
	]


func _on_toggle_equip_pressed() -> void:
	if ctx == null:
		return
	var sel: PackedInt32Array = _inv_list.get_selected_items()
	if sel.is_empty():
		return
	var idx: int = sel[0]
	if idx < 0 or idx >= ctx.item_inventory.items.size():
		return
	var ui: UserItem = ctx.item_inventory.items[idx]
	if ui.equipped:
		ctx.item_inventory.unequip_slot(ui.equip_slot)
		_status_label.text = "Đã tháo: %s." % ui.item_name
	else:
		var res: Dictionary = ctx.item_inventory.equip_by_sn_for_char(ui.item_sn, ctx.selected_character_id)
		if bool(res.get("ok", false)):
			_status_label.text = "Đã trang bị: %s!" % ui.item_name
		else:
			_status_label.text = str(res.get("error", "Không thể trang bị %s." % ui.item_name))
	ctx.avatar_context.apply_from_inventory(ctx.item_inventory, ctx.selected_character_id)
	ctx.sync_inventory_managers()
	ctx.sync_active_account_snapshot()
	inventory_changed.emit()
	refresh_all()


func _on_magic_box_pressed() -> void:
	if ctx == null:
		return
	var mb := MagicBoxDlg.new()
	for ui: UserItem in ctx.item_inventory.items:
		if not ui.equipped and not ui.locked:
			mb.add_material_sn(ui.item_sn)
			if mb.material_sns.size() >= MagicBoxDlg.REQUIRED_MATERIALS:
				break
	var out_item: UserItem = mb.synthesize(ctx.item_inventory)
	if out_item != null:
		ctx.sync_active_account_snapshot()
		_status_label.text = "Ghép MagicBox thành công: %s!" % out_item.item_name
		inventory_changed.emit()
	else:
		_status_label.text = "Cần ít nhất 2 vật phẩm chưa trang bị (không bị khóa) để ghép."
	refresh_all()


func _on_claim_quests_pressed() -> void:
	if ctx == null:
		return
	var total_reward: int = 0
	for qid in ctx.quest_log.quests.keys():
		total_reward += ctx.quest_log.claim_reward(int(qid), ctx.item_inventory)
	if total_reward > 0:
		ctx.quest_log.sync_to_quest_man(ctx.user_quest_man)
		ctx.lucci_display.set_lucci(ctx.item_inventory.lucci_balance, false)
		ctx.sync_active_account_snapshot()
		_status_label.text = "Đã nhận thưởng +%d Lucci từ nhiệm vụ!" % total_reward
	else:
		_status_label.text = "Chưa có nhiệm vụ nào hoàn thành để nhận thưởng."
	refresh_all()


func _on_send_guild_pressed() -> void:
	if ctx == null or _guild_input == null:
		return
	var body: String = _guild_input.text.strip_edges()
	if body.is_empty():
		return
	_guild_input.clear()
	ctx.guild_msg_mgr.push_message(ctx.player_name, body, 0)
	_status_label.text = "Đã gửi tin nhắn tới Bang hội."
	refresh_all()


func _on_host_lan_pressed() -> void:
	if net_bridge == null:
		return
	var port: int = int(_lan_port_edit.text)
	if port <= 0:
		port = LanNetBridge.DEFAULT_PORT
	net_bridge.start_host(port)
	_status_label.text = net_bridge.status_text
	refresh_all()


func _on_join_lan_pressed() -> void:
	if net_bridge == null:
		return
	var port: int = int(_lan_port_edit.text)
	if port <= 0:
		port = LanNetBridge.DEFAULT_PORT
	net_bridge.join_host(_lan_ip_edit.text, port)
	_status_label.text = net_bridge.status_text
	refresh_all()


func _on_disconnect_lan_pressed() -> void:
	if net_bridge == null:
		return
	net_bridge.stop_network()
	_status_label.text = net_bridge.status_text
	refresh_all()


# ==============================================================================
# PORTED G4 & G5 SUB-DIALOG HUB
# ==============================================================================
func _build_sub_dialogs() -> void:
	_sub_scrim = ColorRect.new()
	_sub_scrim.color = Color(0.02, 0.06, 0.16, 0.62)
	_sub_scrim.position = Vector2.ZERO
	_sub_scrim.size = Vector2(800.0, 600.0)
	_sub_scrim.visible = false
	add_child(_sub_scrim)

	_buy_present_dlg = ShopBuyPresentDlgView.new()
	_buy_present_dlg.purchase_completed.connect(func(_si: ShopItem, ui: UserItem) -> void:
		_on_sub_dialog_inventory_mutated("Đã mua thành công: %s!" % (ui.item_name if ui != null else "Vật phẩm"))
	)
	_buy_present_dlg.gift_sent.connect(func(si: ShopItem, rec: String, _msg: String) -> void:
		_on_sub_dialog_inventory_mutated("Đã tặng %s tới %s!" % [si.item_name if si != null else "quà", rec])
	)
	_buy_present_dlg.lucci_exchanged.connect(func(_cash: int, lucci: int) -> void:
		_on_sub_dialog_inventory_mutated("Đổi thành công +%d Lucci!" % lucci)
	)
	_buy_present_dlg.dialog_closed.connect(_sync_sub_scrim)
	_register_sub_dialog(_buy_present_dlg)

	_special_market_dlg = ShopSpecialMarketDlgView.new()
	_special_market_dlg.special_purchase_made.connect(func(_mkt: String, iname: String, _cost: int) -> void:
		_on_sub_dialog_inventory_mutated("Giao dịch chợ đặc biệt: %s!" % iname)
	)
	_special_market_dlg.dialog_closed.connect(_sync_sub_scrim)
	_register_sub_dialog(_special_market_dlg)

	_inventory_dlg = InventoryWndView.new()
	_inventory_dlg.item_equipped_changed.connect(func(_sn: int, _eq: bool) -> void:
		_on_sub_dialog_inventory_mutated("Đã cập nhật trang bị nhân vật.")
	)
	_inventory_dlg.open_magic_box_requested.connect(func() -> void: open_sub_dialog("magic_box"))
	_inventory_dlg.open_exchange_requested.connect(func() -> void: open_sub_dialog("exchange"))
	_inventory_dlg.dialog_closed.connect(_sync_sub_scrim)
	_register_sub_dialog(_inventory_dlg)

	_pet_dlg = PetAndCompanionWndView.new()
	_pet_dlg.pet_equipped.connect(func(pid: String, _ai: int) -> void:
		_on_sub_dialog_inventory_mutated("Đã trang bị thú cưng: %s!" % pid)
	)
	_pet_dlg.pet_fed.connect(func(pid: String, intim: int) -> void:
		_on_sub_dialog_inventory_mutated("Thú cưng %s đạt thân mật %d!" % [pid, intim])
	)
	_pet_dlg.dialog_closed.connect(_sync_sub_scrim)
	_register_sub_dialog(_pet_dlg)

	_magic_box_dlg = MagicBoxAndRewardDlgView.new()
	_magic_box_dlg.synthesis_completed.connect(func(rname: String, _iid: int) -> void:
		_on_sub_dialog_inventory_mutated("Ghép MagicBox thành công: %s!" % rname)
	)
	_magic_box_dlg.box_opened.connect(func(_btype: String, rtxt: String) -> void:
		_on_sub_dialog_inventory_mutated("Mở hộp nhận được: %s!" % rtxt)
	)
	_magic_box_dlg.dialog_closed.connect(_sync_sub_scrim)
	_register_sub_dialog(_magic_box_dlg)

	_exchange_dlg = ExchangeAndScrollViews.new()
	_exchange_dlg.trade_confirmed.connect(func(partner: String, lucci: int, _items: Array) -> void:
		_on_sub_dialog_inventory_mutated("Đã hoàn tất giao dịch với %s (%d Lucci)!" % [partner, lucci])
	)
	_exchange_dlg.trade_cancelled.connect(_sync_sub_scrim)
	_register_sub_dialog(_exchange_dlg)

	_social_dlg = SocialChatFriendDlgView.new()
	_social_dlg.friend_added.connect(func(fname: String) -> void:
		_status_label.text = "Đã thêm bạn: %s" % fname
		refresh_all()
	)
	_social_dlg.dialog_closed.connect(_sync_sub_scrim)
	_register_sub_dialog(_social_dlg)

	_couple_dlg = CoupleDlgView.new()
	_couple_dlg.couple_proposed.connect(func(partner: String, ring: String, _msg: String) -> void:
		_status_label.text = "Đã kết đôi với %s (%s)!" % [partner, ring]
		refresh_all()
	)
	_couple_dlg.couple_broken.connect(func() -> void:
		_status_label.text = "Đã chia tay cặp đôi."
		refresh_all()
	)
	_couple_dlg.dialog_closed.connect(_sync_sub_scrim)
	_register_sub_dialog(_couple_dlg)

	_guild_dlg = GuildWndView.new()
	_guild_dlg.guild_notice_posted.connect(func(_n: String) -> void:
		_status_label.text = "Đã cập nhật thông báo Bang hội."
		refresh_all()
	)
	_guild_dlg.dialog_closed.connect(_sync_sub_scrim)
	_register_sub_dialog(_guild_dlg)

	_ranking_dlg = RankingLadderWndView.new()
	_ranking_dlg.dialog_closed.connect(_sync_sub_scrim)
	_register_sub_dialog(_ranking_dlg)

	_quest_dlg = QuestTitleWndView.new()
	_quest_dlg.quest_reward_claimed.connect(func(_qid: String, lucci: int) -> void:
		_on_sub_dialog_inventory_mutated("Nhận thưởng nhiệm vụ +%d Lucci!" % lucci)
	)
	_quest_dlg.dialog_closed.connect(_sync_sub_scrim)
	_register_sub_dialog(_quest_dlg)

	_event_dlg = EventNaviWndView.new()
	_event_dlg.event_reward_claimed.connect(func(_eid: String, bonus: int) -> void:
		_on_sub_dialog_inventory_mutated("Nhận quà sự kiện +%d Lucci!" % bonus)
	)
	_event_dlg.dialog_closed.connect(_sync_sub_scrim)
	_register_sub_dialog(_event_dlg)


func _register_sub_dialog(dlg: Control) -> void:
	dlg.visible = false
	add_child(dlg)
	_sub_dialogs.append(dlg)


func _bind_sub_dialogs_context() -> void:
	if _buy_present_dlg != null:
		_buy_present_dlg.bind_context(ctx, img_lib)
	if _special_market_dlg != null:
		_special_market_dlg.bind_context(ctx, img_lib)
	if _inventory_dlg != null:
		_inventory_dlg.bind_context(ctx, img_lib)
	if _pet_dlg != null:
		_pet_dlg.bind_context(ctx, img_lib)
	if _magic_box_dlg != null:
		_magic_box_dlg.bind_context(ctx, img_lib)
	if _exchange_dlg != null:
		_exchange_dlg.bind_context(ctx, img_lib)
	if _social_dlg != null:
		_social_dlg.bind_context(ctx, img_lib)
	if _couple_dlg != null:
		_couple_dlg.bind_context(ctx, img_lib)
	if _guild_dlg != null:
		_guild_dlg.bind_context(ctx, img_lib)
	if _ranking_dlg != null:
		_ranking_dlg.bind_context(ctx, img_lib)
	if _quest_dlg != null:
		_quest_dlg.bind_context(ctx, img_lib)
	if _event_dlg != null:
		_event_dlg.bind_context(ctx, img_lib)


func open_sub_dialog(key: String) -> void:
	_ensure_meta_bound()
	_close_sub_dialogs()
	if _sub_scrim != null:
		_sub_scrim.visible = true
	match key:
		"buy_present":
			if _buy_present_dlg != null:
				var sel_item: ShopItem = null
				if _shop_list != null:
					var sel: PackedInt32Array = _shop_list.get_selected_items()
					if not sel.is_empty() and sel[0] >= 0 and sel[0] < _filtered_shop_items.size():
						sel_item = _filtered_shop_items[sel[0]]
				if sel_item != null:
					_buy_present_dlg.open_for_item(sel_item, ShopBuyPresentDlgView.EShopDlgMode.MODE_PRESENT)
				else:
					_buy_present_dlg.open_lucci_exchange()
		"special_market":
			if _special_market_dlg != null:
				_special_market_dlg.open_market(0)
		"inventory":
			if _inventory_dlg != null:
				_inventory_dlg.open_inventory()
		"pet":
			if _pet_dlg != null:
				_pet_dlg.open_pet_window()
		"magic_box":
			if _magic_box_dlg != null:
				_magic_box_dlg.open_dialog(0)
		"exchange":
			if _exchange_dlg != null:
				_exchange_dlg.open_exchange("test02")
		"social":
			if _social_dlg != null:
				_social_dlg.open_social(0)
		"couple":
			if _couple_dlg != null:
				_couple_dlg.open_couple()
		"guild":
			if _guild_dlg != null:
				_guild_dlg.open_guild(0)
		"ranking":
			if _ranking_dlg != null:
				_ranking_dlg.open_ranking(0)
		"quest":
			if _quest_dlg != null:
				_quest_dlg.open_quests(0)
		"event":
			if _event_dlg != null:
				_event_dlg.open_navi()
		_:
			if _sub_scrim != null:
				_sub_scrim.visible = false


func _close_sub_dialogs() -> void:
	for dlg: Control in _sub_dialogs:
		if dlg != null:
			dlg.visible = false
	if _sub_scrim != null:
		_sub_scrim.visible = false


func _sync_sub_scrim() -> void:
	if _sub_scrim == null:
		return
	var any_vis: bool = false
	for dlg: Control in _sub_dialogs:
		if dlg != null and dlg.visible:
			any_vis = true
			break
	_sub_scrim.visible = any_vis


func _on_sub_dialog_inventory_mutated(msg: String) -> void:
	if ctx != null:
		ctx.sync_privileges_from_inventory()
		ctx.sync_active_account_snapshot()
	if _status_label != null:
		_status_label.text = msg
	inventory_changed.emit()
	refresh_all()
	_sync_sub_scrim()
