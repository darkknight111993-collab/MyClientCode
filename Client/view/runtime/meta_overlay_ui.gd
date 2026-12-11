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

var _shop_list: ItemList = null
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

	_lucci_label = Label.new()
	_lucci_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_label_body(_lucci_label, 14, Color(0.45, 0.22, 0.0))
	_lucci_label.text = "Lucci: 5000"
	top_row.add_child(_lucci_label)

	var btn_close := Button.new()
	btn_close.text = "Đóng (Esc)"
	CAOrigUI.style_button(btn_close, "red")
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

	_status_label = Label.new()
	CAOrigUI.style_label_title(_status_label, 12, Color(0.88, 1.0, 0.86))
	_status_label.text = "Sẵn sàng mua sắm và trang bị!"
	st_box.add_child(_status_label)


func bind_runtime(p_ctx: AppContext, p_net: LanNetBridge, p_catalog: CatalogDB = null) -> void:
	ctx = p_ctx
	net_bridge = p_net
	catalog = p_catalog
	refresh_all()


func open_tab(tab_index: int = 0) -> void:
	visible = true
	if ctx != null and ctx.window_man != null and _popup_uidialog == null:
		_popup_uidialog = ShopInventoryPopupDlg.new()
		_popup_uidialog.create({"id": 5010}, true)
		ctx.window_man.push_dialog(_popup_uidialog)
	if _tabs != null and tab_index >= 0 and tab_index < _tabs.get_tab_count():
		_tabs.current_tab = tab_index
	refresh_all()


func close_overlay() -> void:
	visible = false
	if ctx != null and ctx.window_man != null and _popup_uidialog != null:
		ctx.window_man.pop_dialog(_popup_uidialog)
		_popup_uidialog = null
	overlay_closed.emit()


func _build_shop_tab() -> void:
	var box := VBoxContainer.new()
	box.name = "Cửa Hàng"
	box.add_theme_constant_override("separation", 8)
	_tabs.add_child(box)

	var info := Label.new()
	info.text = "Mua Khung, Cờ, Áo/Mũ theo nhóm nhân vật, Cánh/Hào quang dùng chung, Bóng nước & Pet:"
	CAOrigUI.style_label_body(info, 12)
	box.add_child(info)

	_shop_list = ItemList.new()
	_shop_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_item_list(_shop_list)
	box.add_child(_shop_list)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	box.add_child(row)

	var btn_buy := Button.new()
	btn_buy.text = "MUA VẬT PHẨM ĐÃ CHỌN"
	btn_buy.custom_minimum_size = Vector2(210.0, 36.0)
	CAOrigUI.style_button(btn_buy, "gold")
	btn_buy.pressed.connect(_on_buy_pressed)
	row.add_child(btn_buy)

	var btn_gacha := Button.new()
	btn_gacha.text = "QUAY GACHAPON (500 Lucci)"
	btn_gacha.custom_minimum_size = Vector2(210.0, 36.0)
	CAOrigUI.style_button(btn_gacha, "purple")
	btn_gacha.pressed.connect(_on_gacha_pressed)
	row.add_child(btn_gacha)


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

	_inv_preview_info = Label.new()
	_inv_preview_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inv_preview_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CAOrigUI.style_label_body(_inv_preview_info, 12)
	_inv_preview_info.text = "Xem trước trang trí nhân vật và bóng nước..."
	prev_row.add_child(_inv_preview_info)

	_inv_list = ItemList.new()
	_inv_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_item_list(_inv_list)
	box.add_child(_inv_list)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	box.add_child(row)

	var btn_equip := Button.new()
	btn_equip.text = "TRANG BỊ / THÁO"
	btn_equip.custom_minimum_size = Vector2(180.0, 36.0)
	CAOrigUI.style_button(btn_equip, "green")
	btn_equip.pressed.connect(_on_toggle_equip_pressed)
	row.add_child(btn_equip)

	var btn_synth := Button.new()
	btn_synth.text = "GHÉP ĐỒ MAGICBOX (2 MÓN)"
	btn_synth.custom_minimum_size = Vector2(220.0, 36.0)
	CAOrigUI.style_button(btn_synth, "purple")
	btn_synth.pressed.connect(_on_magic_box_pressed)
	row.add_child(btn_synth)


func _build_social_tab() -> void:
	var box := VBoxContainer.new()
	box.name = "Nhiệm Vụ / Bang"
	box.add_theme_constant_override("separation", 6)
	_tabs.add_child(box)

	_quest_label = Label.new()
	_quest_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CAOrigUI.style_label_body(_quest_label, 12)
	box.add_child(_quest_label)

	var btn_claim := Button.new()
	btn_claim.text = "NHẬN THƯỞNG NHIỆM VỤ ĐÃ HOÀN THÀNH"
	CAOrigUI.style_button(btn_claim, "green")
	btn_claim.pressed.connect(_on_claim_quests_pressed)
	box.add_child(btn_claim)

	_ladder_label = Label.new()
	_ladder_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CAOrigUI.style_label_body(_ladder_label, 12)
	box.add_child(_ladder_label)

	_guild_label = Label.new()
	_guild_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_guild_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CAOrigUI.style_label_body(_guild_label, 12)
	box.add_child(_guild_label)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	box.add_child(row)

	_guild_input = LineEdit.new()
	_guild_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_guild_input.placeholder_text = "Nhắn tin Bang hội..."
	CAOrigUI.style_line_edit(_guild_input)
	row.add_child(_guild_input)

	var btn_post := Button.new()
	btn_post.text = "Gửi Bang"
	CAOrigUI.style_button(btn_post, "blue")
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

	_lan_status_label = Label.new()
	_lan_status_label.custom_minimum_size = Vector2(0.0, 76.0)
	_lan_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CAOrigUI.style_label_body(_lan_status_label, 13)
	st_card.add_child(_lan_status_label)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 8)
	box.add_child(grid)

	var lbl_ip := Label.new()
	lbl_ip.text = "Địa chỉ IP máy chủ (Host):"
	CAOrigUI.style_label_body(lbl_ip, 13)
	grid.add_child(lbl_ip)

	_lan_ip_edit = LineEdit.new()
	_lan_ip_edit.text = "127.0.0.1"
	_lan_ip_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_line_edit(_lan_ip_edit)
	grid.add_child(_lan_ip_edit)

	var lbl_port := Label.new()
	lbl_port.text = "Cổng UDP:"
	CAOrigUI.style_label_body(lbl_port, 13)
	grid.add_child(lbl_port)

	_lan_port_edit = LineEdit.new()
	_lan_port_edit.text = str(LanNetBridge.DEFAULT_PORT)
	_lan_port_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_line_edit(_lan_port_edit)
	grid.add_child(_lan_port_edit)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	box.add_child(row)

	var btn_host := Button.new()
	btn_host.text = "MỞ PHÒNG LAN (HOST)"
	CAOrigUI.style_button(btn_host, "gold")
	btn_host.pressed.connect(_on_host_lan_pressed)
	row.add_child(btn_host)

	var btn_join := Button.new()
	btn_join.text = "THAM GIA LAN (JOIN)"
	CAOrigUI.style_button(btn_join, "green")
	btn_join.pressed.connect(_on_join_lan_pressed)
	row.add_child(btn_join)

	var btn_disc := Button.new()
	btn_disc.text = "NGẮT KẾT NỐI"
	CAOrigUI.style_button(btn_disc, "red")
	btn_disc.pressed.connect(_on_disconnect_lan_pressed)
	row.add_child(btn_disc)


func refresh_all() -> void:
	if ctx == null:
		return
	var bal: int = ctx.item_inventory.lucci_balance if ctx.item_inventory != null else 0
	var cash: int = ctx.item_inventory.cash_balance if ctx.item_inventory != null else 0
	var lvl: int = ctx.profile_mgr.level if ctx.profile_mgr != null else 1
	var wins: int = ctx.profile_mgr.wins if ctx.profile_mgr != null else 0
	var losses: int = ctx.profile_mgr.losses if ctx.profile_mgr != null else 0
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
	_shop_list.clear()
	for si: ShopItem in ctx.shop_catalog:
		var tags: String = ""
		if si.is_hot:
			tags += "[HOT] "
		if si.is_new:
			tags += "[MỚI] "
		if si.sale_percent > 0:
			tags += "[-%d%%] " % si.sale_percent
		var badge: String = CosmeticRegistry.format_item_badge(si.item_id, si.equip_slot)
		var compat_warn: String = ""
		if si.equip_slot >= 0 and not bool(CosmeticRegistry.can_char_equip_item(si.item_id, ctx.selected_character_id).get("ok", true)):
			compat_warn = " [KHÁC NHÓM]"
		_shop_list.add_item("%s%s %s%s  —  %d Lucci (x%d)" % [tags, badge, si.item_name, compat_warn, si.get_final_price(), si.stack_count])
	if _shop_list.item_count > 0:
		_shop_list.select(0)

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


func _on_buy_pressed() -> void:
	if ctx == null:
		return
	var sel: PackedInt32Array = _shop_list.get_selected_items()
	if sel.is_empty():
		return
	var idx: int = sel[0]
	if idx < 0 or idx >= ctx.shop_catalog.size():
		return
	var si: ShopItem = ctx.shop_catalog[idx]
	var buy_dlg := ItemBuyDlg.new()
	buy_dlg.open_for_item(si, 1)
	var bought: UserItem = buy_dlg.confirm_purchase(ctx.item_inventory)
	if bought != null:
		ctx.lucci_display.set_lucci(ctx.item_inventory.lucci_balance, false)
		ctx.item_inventory.sync_to_legacy_manager(ctx.user_inventory_man)
		ctx.sync_active_account_snapshot()
		_status_label.text = "Đã mua thành công: %s! (Còn lại: %d Lucci)" % [bought.item_name, ctx.item_inventory.lucci_balance]
		inventory_changed.emit()
	else:
		_status_label.text = "Mua thất bại: %s" % (buy_dlg.last_error if not buy_dlg.last_error.is_empty() else "Không đủ Lucci")
	refresh_all()


func _on_gacha_pressed() -> void:
	if ctx == null:
		return
	var won: UserItem = ctx.gachapon.roll(ctx.item_inventory)
	if won != null:
		ctx.lucci_display.set_lucci(ctx.item_inventory.lucci_balance, false)
		ctx.sync_active_account_snapshot()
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
	var bomb_txt: String = str(bomb_d.get("name_vn", "Bóng Nước Cơ Bản")) if not bomb_d.is_empty() else "Bóng Nước Cơ Bản"
	var eq_summary: String = ", ".join(parts) if not parts.is_empty() else "Chưa đeo trang trí"
	_inv_preview_info.text = "%s (%s) • %d món đang hiển thị\nTrang trí: %s\nBóng nước: %s" % [
		CAOrigUI.get_char_vn_name(ctx.selected_character_id),
		grp_label,
		CosmeticRegistry.count_active_cosmetics(loadout),
		eq_summary,
		bomb_txt,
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
	ctx.item_inventory.sync_to_legacy_manager(ctx.user_inventory_man)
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
