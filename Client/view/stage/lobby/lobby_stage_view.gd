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
signal back_to_server_requested
signal lobby_chat_sent(channel: int, target: String, msg: String)

var _channel_lbl: Label = null
var _rooms_grid: GridContainer = null
var _avatar_view: CAAvatarRenderer = null
var _profile_lbl: Label = null
var _msg_view: CACtrlMsgView = null
var _chat_edit: CACtrlChatEdit = null
var _rooms: Array[Dictionary] = []


func _init() -> void:
	super._init("LobbyStage")
	_build_ui()


func refresh_assets() -> void:
	load_stage_background([
		"Lobby/CAStage",
		"Lobby/Bg",
		"Lobby/LobbyBg",
	])
	if _avatar_view != null:
		_avatar_view.bind_context(img_lib, null, ctx.selected_character_id if ctx != null else 0)


func set_lobby_data(channel_name: String, profile_summary: String, rooms: Array) -> void:
	if _channel_lbl != null:
		_channel_lbl.text = "SẢNH CHỜ — " + channel_name
	if _profile_lbl != null:
		_profile_lbl.text = profile_summary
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
	top_bar.position = Vector2(12.0, 10.0)
	top_bar.size = Vector2(776.0, 44.0)
	CAOrigUI.style_dialog_panel(top_bar)
	add_child(top_bar)

	var top_hb := HBoxContainer.new()
	top_hb.add_theme_constant_override("separation", 8)
	top_bar.add_child(top_hb)

	_channel_lbl = Label.new()
	_channel_lbl.text = "SẢNH CHỜ — KÊNH TỰ DO"
	_channel_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_label_title(_channel_lbl, 15, Color(1.0, 0.96, 0.72))
	top_hb.add_child(_channel_lbl)

	var btn_create := CACtrlButton.new(3301, Vector2.ZERO)
	btn_create.bind_sprite(null, [], Vector2.ZERO, "+ TẠO PHÒNG", Vector2(114.0, 28.0), "gold", false)
	btn_create.pressed.connect(func() -> void: create_room_requested.emit())
	top_hb.add_child(btn_create)

	var btn_quick := CACtrlButton.new(3302, Vector2.ZERO)
	btn_quick.bind_sprite(null, [], Vector2.ZERO, "VÀO NHANH", Vector2(100.0, 28.0), "green", false)
	btn_quick.pressed.connect(func() -> void: quick_join_requested.emit())
	top_hb.add_child(btn_quick)

	var btn_shop := CACtrlButton.new(3303, Vector2.ZERO)
	btn_shop.bind_sprite(null, [], Vector2.ZERO, "CỬA HÀNG", Vector2(92.0, 28.0), "blue", false)
	btn_shop.pressed.connect(func() -> void: open_shop_requested.emit())
	top_hb.add_child(btn_shop)

	var btn_inv := CACtrlButton.new(3304, Vector2.ZERO)
	btn_inv.bind_sprite(null, [], Vector2.ZERO, "KHO ĐỒ", Vector2(82.0, 28.0), "blue", false)
	btn_inv.pressed.connect(func() -> void: open_myroom_requested.emit())
	top_hb.add_child(btn_inv)

	var btn_back := CACtrlButton.new(3305, Vector2.ZERO)
	btn_back.bind_sprite(null, [], Vector2.ZERO, "ĐỔI KÊNH", Vector2(88.0, 28.0), "red", false)
	btn_back.pressed.connect(func() -> void: back_to_server_requested.emit())
	top_hb.add_child(btn_back)

	# Room list panel (CLobbyRoomUIWnd)
	var rooms_panel := PanelContainer.new()
	rooms_panel.position = Vector2(12.0, 60.0)
	rooms_panel.size = Vector2(548.0, 354.0)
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
	prof_panel.position = Vector2(568.0, 60.0)
	prof_panel.size = Vector2(220.0, 354.0)
	CAOrigUI.style_dialog_panel(prof_panel)
	add_child(prof_panel)

	var pvb := VBoxContainer.new()
	pvb.alignment = BoxContainer.ALIGNMENT_BEGIN
	pvb.add_theme_constant_override("separation", 8)
	prof_panel.add_child(pvb)

	var av_center := CenterContainer.new()
	pvb.add_child(av_center)
	_avatar_view = CAAvatarRenderer.new(CAAvatarRenderer.EContextMode.MODE_MY_INFO, Vector2(130.0, 146.0))
	av_center.add_child(_avatar_view)

	_profile_lbl = Label.new()
	_profile_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CAOrigUI.style_label_body(_profile_lbl, 12, Color(0.95, 0.98, 1.0))
	pvb.add_child(_profile_lbl)

	# Bottom Chat panel (CCtrlMsgView + CCtrlTempChatEdit)
	_msg_view = CACtrlMsgView.new(3310, Vector2(776.0, 136.0))
	_msg_view.position = Vector2(12.0, 422.0)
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
	for r: Dictionary in _rooms:
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.custom_minimum_size = Vector2(246.0, 86.0)
		card.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.95, 0.98, 1.0, 0.96), Color(0.24, 0.56, 0.92), 8, 2, 8, 6, 2))
		_rooms_grid.add_child(card)

		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 4)
		card.add_child(vb)

		var title := Label.new()
		title.text = "#%d  %s" % [int(r.get("id", 0)), str(r.get("title", "Phòng"))]
		CAOrigUI.style_label_title(title, 13, Color(0.10, 0.34, 0.72))
		vb.add_child(title)

		var meta := Label.new()
		meta.text = "Map: %s • Bots: %d" % [str(r.get("map", "Patrit01")), int(r.get("bots", 1))]
		CAOrigUI.style_label_body(meta, 11, CAOrigUI.COL_TEXT_NAVY)
		vb.add_child(meta)

		var r_cap: Dictionary = r
		var join_btn := Button.new()
		join_btn.text = "VÀO PHÒNG"
		join_btn.custom_minimum_size = Vector2(0.0, 24.0)
		CAOrigUI.style_button(join_btn, "gold")
		join_btn.pressed.connect(func() -> void: join_room_requested.emit(r_cap))
		vb.add_child(join_btn)
