# @orig_class: CLobbyStage, CLobbyStageWithSquareUI, CLobbyTopWnd, CLobbyRoomUIWnd, CLobbyStrategy, CNormalLobbyStrategy, CLadderLobbyStrategy, CRPGLobbyStrategy, CMissionLobbyStrategy, CStageClearLobbyStrategy, CWinningLobbyStrategy, CHiddenCatchLobbyStrategy, CExchangeLobbyStrategy, CSpecialTournamentLobbyStrategy, CCAHeroLobbyDlg, CCAHeroLobbyInnerWnd, CCmdLobbyCreateRoom, CCmdLobbyAutoJoin, CCmdLobbyJoinUserRoom, CCmdLobbyJoinEBSRoom, CCmdLobbyFollowUserArea, CCmdLobbyLoadingDlg, CCmdLobbyWaitSessionInfo, CCmdLobbyEventNoticePopup, CCmdLobbyCAHeroPopup, CCmdLobbyInduceSimpleGameUserTransNotify, CCmdLobbyTakenHeartPointTooltip, CCmdLobbyWinningMaxWinOver, CTakeCareOfEventWidgetForLobbyStage
# @port_phase: P3_3_LOBBY_PREPARE
class_name LobbyStageView
extends CAStageBaseView

# Authentic 800x600 Crazy Arcade Lobby Screen mirroring CLobbyStage + CLobbyRoomUIWnd + CLobbyTopWnd.
# Uses G1 (CAImageLib, CAAvatarRenderer) and G2 (CACtrlButton, CACtrlMsgView, CACtrlChatEdit).

signal create_room_requested
signal quick_join_requested
signal join_room_requested(room_def: Dictionary)
signal open_shop_requested
signal open_myroom_requested
signal open_shop_stage_requested
signal open_square_requested
signal open_lan_requested
signal practice_requested
signal hidden_catch_requested
signal feature_dialog_requested(dialog_key: String)
signal back_to_server_requested
signal lobby_chat_sent(channel: int, target: String, msg: String)

var _channel_lbl: Label = null
var _rooms_grid: GridContainer = null
var _avatar_view: CAAvatarRenderer = null
var _profile_lbl: Label = null
var _msg_view: CACtrlMsgView = null
var _chat_edit: CACtrlChatEdit = null
var _rooms: Array[Dictionary] = []
var _btn_create: CACtrlButton = null
var _btn_quick: CACtrlButton = null
var _btn_shop_stage: CACtrlButton = null
var _btn_shop: CACtrlButton = null
var _btn_inv: CACtrlButton = null
var _btn_back: CACtrlButton = null


func _init() -> void:
	super._init("LobbyStage")
	_build_ui()


func refresh_assets() -> void:
	load_stage_background(CAUISkinRegistry.get_stage_backgrounds("lobby"))
	if img_lib != null:
		CAUISkinRegistry.bind_button(_btn_create, img_lib, "lobby_create", "+ TẠO PHÒNG", Vector2(102.0, 26.0), "gold", false)
		CAUISkinRegistry.bind_button(_btn_quick, img_lib, "lobby_quick", "CHƠI NHANH", Vector2(94.0, 26.0), "green", false)
		CAUISkinRegistry.bind_button(_btn_shop_stage, img_lib, "lobby_shop", "SHOP G4", Vector2(74.0, 26.0), "orange", false)
		CAUISkinRegistry.bind_button(_btn_shop, img_lib, "lobby_shop", "CỬA HÀNG", Vector2(82.0, 26.0), "blue", false)
		CAUISkinRegistry.bind_button(_btn_inv, img_lib, "lobby_inven", "KHO ĐỒ", Vector2(72.0, 26.0), "blue", false)
		CAUISkinRegistry.bind_button(_btn_back, img_lib, "lobby_back", "ĐỔI KÊNH", Vector2(78.0, 26.0), "red", false)
	if _avatar_view != null:
		var cid: int = ctx.selected_character_id if ctx != null else 0
		var ld: Dictionary = ctx.get_active_cosmetic_loadout(cid) if ctx != null else {}
		_avatar_view.bind_context(img_lib, null, cid, ld)


func set_lobby_data(channel_name: String, profile_summary: String, rooms: Array) -> void:
	if _channel_lbl != null:
		_channel_lbl.text = "SẢNH CHỜ — " + channel_name
	if _profile_lbl != null:
		_profile_lbl.text = profile_summary
	if _avatar_view != null and ctx != null:
		_avatar_view.bind_context(img_lib, null, ctx.selected_character_id, ctx.get_active_cosmetic_loadout())
	_rooms.clear()
	for r in rooms:
		if r is Dictionary:
			_rooms.append(r as Dictionary)
	_rebuild_room_cards()


func append_chat(sender: String, body: String, kind: int = CACtrlMsgView.EMsgKind.MSG_NORMAL) -> void:
	if _msg_view != null:
		_msg_view.append_message(sender, body, kind)


func _build_ui() -> void:
	# Top bar (CLobbyTopWnd)
	var top_bar := PanelContainer.new()
	top_bar.position = Vector2(12.0, 6.0)
	top_bar.size = Vector2(776.0, 40.0)
	CAOrigUI.style_dialog_panel(top_bar)
	add_child(top_bar)

	var top_hb := HBoxContainer.new()
	top_hb.add_theme_constant_override("separation", 5)
	top_bar.add_child(top_hb)

	_channel_lbl = Label.new()
	_channel_lbl.text = "SẢNH CHỜ — KÊNH TỰ DO"
	_channel_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_label_title(_channel_lbl, 14, Color(1.0, 0.96, 0.72))
	top_hb.add_child(_channel_lbl)

	_btn_create = CACtrlButton.new(3301, Vector2.ZERO)
	_btn_create.click_sound_wave = "Bt_c_Pop"
	_btn_create.bind_sprite(null, [], Vector2.ZERO, "+ TẠO PHÒNG", Vector2(102.0, 26.0), "gold", false)
	_btn_create.pressed.connect(func() -> void: create_room_requested.emit())
	top_hb.add_child(_btn_create)

	_btn_quick = CACtrlButton.new(3302, Vector2.ZERO)
	_btn_quick.click_sound_wave = "Bt_c_GameStart"
	_btn_quick.bind_sprite(null, [], Vector2.ZERO, "CHƠI NHANH", Vector2(94.0, 26.0), "green", false)
	_btn_quick.pressed.connect(func() -> void: quick_join_requested.emit())
	top_hb.add_child(_btn_quick)

	_btn_shop_stage = CACtrlButton.new(3306, Vector2.ZERO)
	_btn_shop_stage.click_sound_wave = "Bt_c_Pop"
	_btn_shop_stage.bind_sprite(null, [], Vector2.ZERO, "SHOP G4", Vector2(74.0, 26.0), "orange", false)
	_btn_shop_stage.pressed.connect(func() -> void: open_shop_stage_requested.emit())
	top_hb.add_child(_btn_shop_stage)

	_btn_shop = CACtrlButton.new(3303, Vector2.ZERO)
	_btn_shop.click_sound_wave = "Bt_c_Pop"
	_btn_shop.bind_sprite(null, [], Vector2.ZERO, "CỬA HÀNG", Vector2(82.0, 26.0), "blue", false)
	_btn_shop.pressed.connect(func() -> void: open_shop_requested.emit())
	top_hb.add_child(_btn_shop)

	_btn_inv = CACtrlButton.new(3304, Vector2.ZERO)
	_btn_inv.click_sound_wave = "Bt_c_Pop"
	_btn_inv.bind_sprite(null, [], Vector2.ZERO, "KHO ĐỒ", Vector2(72.0, 26.0), "blue", false)
	_btn_inv.pressed.connect(func() -> void: open_myroom_requested.emit())
	top_hb.add_child(_btn_inv)

	_btn_back = CACtrlButton.new(3305, Vector2.ZERO)
	_btn_back.click_sound_wave = "Bt_c_Out"
	_btn_back.bind_sprite(null, [], Vector2.ZERO, "ĐỔI KÊNH", Vector2(78.0, 26.0), "red", false)
	_btn_back.pressed.connect(func() -> void: back_to_server_requested.emit())
	top_hb.add_child(_btn_back)

	# Second G3-G5 Community & Feature Launcher Strip (y=48..80)
	var hub_bar := PanelContainer.new()
	hub_bar.position = Vector2(12.0, 48.0)
	hub_bar.size = Vector2(776.0, 32.0)
	hub_bar.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.06, 0.24, 0.54, 0.92), Color(0.54, 0.84, 1.0), 8, 1, 6, 3, 1))
	add_child(hub_bar)

	var hub_hb := HBoxContainer.new()
	hub_hb.add_theme_constant_override("separation", 4)
	hub_bar.add_child(hub_hb)

	var hub_defs: Array = [
		{"text": "Quảng trường", "key": "square", "var": "green"},
		{"text": "Bạn bè", "key": "social", "var": "blue"},
		{"text": "Cặp đôi", "key": "couple", "var": "orange"},
		{"text": "Bang hội", "key": "guild", "var": "purple"},
		{"text": "Xếp hạng", "key": "ranking", "var": "gold"},
		{"text": "Nhiệm vụ", "key": "quest", "var": "green"},
		{"text": "Sự kiện", "key": "event", "var": "orange"},
		{"text": "MiniGame", "key": "minigame", "var": "purple"},
		{"text": "Hồ sơ", "key": "profile", "var": "blue"},
		{"text": "Tiện ích", "key": "utility", "var": "blue"},
		{"text": "Cài đặt", "key": "option", "var": "blue"},
		{"text": "HD", "key": "guide", "var": "green"},
	]
	for raw_hd in hub_defs:
		var hd: Dictionary = raw_hd as Dictionary
		var hbtn := Button.new()
		hbtn.text = str(hd.get("text", ""))
		hbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hbtn.custom_minimum_size = Vector2(0.0, 22.0)
		CAOrigUI.style_button(hbtn, str(hd.get("var", "blue")))
		hbtn.add_theme_font_size_override("font_size", 10)
		var key_cap: String = str(hd.get("key", ""))
		hbtn.pressed.connect(func() -> void:
			if key_cap == "square":
				open_square_requested.emit()
			else:
				feature_dialog_requested.emit(key_cap)
		)
		hub_hb.add_child(hbtn)

	# Room list panel (CLobbyRoomUIWnd)
	var rooms_panel := PanelContainer.new()
	rooms_panel.position = Vector2(12.0, 84.0)
	rooms_panel.size = Vector2(548.0, 336.0)
	CAOrigUI.style_dialog_panel(rooms_panel)
	add_child(rooms_panel)

	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rooms_panel.add_child(scroll)

	_rooms_grid = GridContainer.new()
	_rooms_grid.columns = 2
	_rooms_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rooms_grid.add_theme_constant_override("h_separation", 8)
	_rooms_grid.add_theme_constant_override("v_separation", 8)
	scroll.add_child(_rooms_grid)

	# Right Profile panel (CAvatarContextMyInfo)
	var prof_panel := PanelContainer.new()
	prof_panel.position = Vector2(568.0, 84.0)
	prof_panel.size = Vector2(220.0, 336.0)
	CAOrigUI.style_dialog_panel(prof_panel)
	add_child(prof_panel)

	var pvb := VBoxContainer.new()
	pvb.alignment = BoxContainer.ALIGNMENT_BEGIN
	pvb.add_theme_constant_override("separation", 5)
	prof_panel.add_child(pvb)

	var av_center := CenterContainer.new()
	pvb.add_child(av_center)
	_avatar_view = CAAvatarRenderer.new(CAAvatarRenderer.EContextMode.MODE_MY_INFO, Vector2(118.0, 114.0))
	av_center.add_child(_avatar_view)

	_profile_lbl = Label.new()
	_profile_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_profile_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CAOrigUI.style_label_body(_profile_lbl, 11, Color(0.95, 0.98, 1.0))
	pvb.add_child(_profile_lbl)

	var quick_mode_row := HBoxContainer.new()
	quick_mode_row.add_theme_constant_override("separation", 4)
	pvb.add_child(quick_mode_row)

	var btn_prac := Button.new()
	btn_prac.text = "Tập luyện"
	btn_prac.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_button(btn_prac, "green")
	btn_prac.add_theme_font_size_override("font_size", 11)
	btn_prac.pressed.connect(func() -> void: practice_requested.emit())
	quick_mode_row.add_child(btn_prac)

	var btn_hc := Button.new()
	btn_hc.text = "Ẩn Số"
	btn_hc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_button(btn_hc, "purple")
	btn_hc.add_theme_font_size_override("font_size", 11)
	btn_hc.pressed.connect(func() -> void: hidden_catch_requested.emit())
	quick_mode_row.add_child(btn_hc)

	var btn_lan := Button.new()
	btn_lan.text = "Mạng LAN (UDP :27015)"
	CAOrigUI.style_button(btn_lan, "blue")
	btn_lan.add_theme_font_size_override("font_size", 11)
	btn_lan.pressed.connect(func() -> void: open_lan_requested.emit())
	pvb.add_child(btn_lan)

	# Bottom Chat panel (CCtrlMsgView + CCtrlTempChatEdit)
	_msg_view = CACtrlMsgView.new(3310, Vector2(776.0, 134.0))
	_msg_view.position = Vector2(12.0, 424.0)
	add_child(_msg_view)

	_chat_edit = CACtrlChatEdit.new(3311, 96)
	_chat_edit.set_orig_rect(12.0, 564.0, 776.0, 26.0)
	_chat_edit.chat_submitted.connect(func(ch: int, target: String, msg: String) -> void:
		lobby_chat_sent.emit(ch, target, msg)
	)
	add_child(_chat_edit)


func _rebuild_room_cards() -> void:
	if _rooms_grid == null:
		return
	for ch in _rooms_grid.get_children():
		ch.queue_free()
	for i in range(_rooms.size()):
		var r: Dictionary = _rooms[i]
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.custom_minimum_size = Vector2(246.0, 88.0)
		card.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.95, 0.98, 1.0, 0.96), Color(0.24, 0.56, 0.92), 8, 2, 8, 6, 2))
		_rooms_grid.add_child(card)

		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 3)
		card.add_child(vb)

		var title := Label.new()
		title.text = "#%d  %s" % [int(r.get("id", 0)), str(r.get("title", "Phòng"))]
		CAOrigUI.style_label_title(title, 13, Color(0.10, 0.34, 0.72))
		vb.add_child(title)

		var mode_txt: String = CAOrigUI.get_mode_vn_name(int(r.get("mode", GameplayEnums.EGameMode.MODE_NORMAL)))
		var meta := Label.new()
		meta.text = "%s • Map: %s • Bots: %d" % [mode_txt, str(r.get("map", "Patrit01")), int(r.get("bots", 1))]
		CAOrigUI.style_label_body(meta, 11, CAOrigUI.COL_TEXT_NAVY)
		vb.add_child(meta)

		var r_cap: Dictionary = r.duplicate()
		r_cap["preset_index"] = i
		var join_btn := Button.new()
		join_btn.text = "VÀO PHÒNG"
		join_btn.custom_minimum_size = Vector2(0.0, 24.0)
		CAOrigUI.style_button(join_btn, "gold")
		join_btn.pressed.connect(func() -> void: join_room_requested.emit(r_cap))
		vb.add_child(join_btn)
