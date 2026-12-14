# @orig_class: CLobbySquareStage, CLobbySquareLeftSideUI, CLobbySquareMiniMap, CLobbySquareGameContext, CLobbySquareGameContextMan, CGOLobbySquareBigTree, CGOLobbySquareQuestNpc, CMapActionLobbySquareDefault, CMapScriptLobbySquare, CCmdLobbySquareAutoJoin, CCmdLobbySquareJoinUserRoom, CCmdLobbySquareFollowUserArea, CCmdLobbySquareWaitSessionInfo, CCmdLobbySquareEventNoticePopup, CCmdLobbySquareInduceSimpleGameUserTransNotify
# @port_phase: P3_3_LOBBY_PREPARE
class_name LobbySquareView
extends CAStageBaseView

# Crazy Arcade Lobby Square (Quảng trường) view mirroring CLobbySquareStage:
#   - Interactive square ground with TileSquare / TileLobbySquare sprites, Big Tree & Quest NPC CACtrlImage spots
#   - Left-side shortcut menu (CLobbySquareLeftSideUI) wired with CAUISkinRegistry
#   - Top-right square minimap (CLobbySquareMiniMap / Square/SQ_MiniMap) via CACtrlImage
#   - Bottom CACtrlGlobalBar ("lobby_square")

signal square_npc_interacted(npc_id: String)
signal square_quick_join_requested
signal back_to_lobby_requested
signal open_shop_stage_requested
signal feature_dialog_requested(dialog_key: String)
signal back_to_server_requested

var _left_panel: PanelContainer = null
var _minimap: PanelContainer = null
var _minimap_img: CACtrlImage = null
var _player_avatar: CAAvatarRenderer = null
var _btn_back: CACtrlButton = null
var _global_bar: CACtrlGlobalBar = null
var _spot_buttons: Array[CACtrlButton] = []
var _spot_imgs: Dictionary = {} # sid -> CACtrlImage
var _tile_ground_res: CAImageResource = null
var _player_pos: Vector2 = Vector2(400.0, 320.0)
var _npc_spots: Array[Dictionary] = [
	{"id": "big_tree", "label": "Cây Cổ Thụ Sự Kiện", "pos": Vector2(400.0, 190.0), "color": Color(0.24, 0.78, 0.32)},
	{"id": "quest_npc", "label": "NPC Nhiệm Vụ", "pos": Vector2(240.0, 310.0), "color": Color(1.0, 0.80, 0.18)},
	{"id": "portal_room", "label": "Cổng Vào Phòng Nhanh", "pos": Vector2(560.0, 310.0), "color": Color(0.32, 0.74, 1.0)},
]


func _init() -> void:
	super._init("LobbySquareStage")
	_build_ui()


func refresh_assets() -> void:
	load_stage_background(CAUISkinRegistry.get_stage_backgrounds("lobby_square"))
	_sync_panel_styles()
	if img_lib != null:
		_tile_ground_res = img_lib.load_sprite_candidates([
			"TileSquare/SQ_ground000",
			"TileLobbySquare/Avatar_00",
		])
		var tree_img: CACtrlImage = _spot_imgs.get("big_tree", null) as CACtrlImage
		if tree_img != null:
			tree_img.keep_aspect = true
			tree_img.bind_sprite(img_lib, [
				"TileLobbySquare/Avatar_object",
				"LobbySquare/ElecDisplay001",
			], Vector2(400.0 - 44.0, 190.0 - 44.0), true, Vector2(88.0, 88.0), true)
		var npc_img: CACtrlImage = _spot_imgs.get("quest_npc", null) as CACtrlImage
		if npc_img != null:
			npc_img.keep_aspect = true
			npc_img.bind_sprite(img_lib, [
				"LobbySquare/DailyQuestPopupObject_Ready",
				"LobbySquare/DailyQuestPopupObject",
			], Vector2(240.0 - 38.0, 310.0 - 38.0), true, Vector2(76.0, 76.0), true)
		var portal_img: CACtrlImage = _spot_imgs.get("portal_room", null) as CACtrlImage
		if portal_img != null:
			portal_img.keep_aspect = true
			portal_img.bind_sprite(img_lib, [
				"TileLobbySquare/Avatar_shop00",
				"LobbySquare/ChatUI_Bt_QuickJoin",
			], Vector2(560.0 - 40.0, 310.0 - 40.0), true, Vector2(80.0, 80.0), true)
		if _minimap_img != null:
			_minimap_img.keep_aspect = true
			_minimap_img.bind_sprite(img_lib, [
				"Square/SQ_MiniMap",
				"LobbySquare/MiniMap_Img_SquareBG",
				"LobbySquare/LeftSideUI_Img_BG",
			], Vector2.ZERO, false, Vector2(138.0, 98.0), false)
		CAUISkinRegistry.bind_button(_btn_back, img_lib, "square_back", "VỀ SẢNH CHỜ", Vector2(124.0, 30.0), "gold")
		if _spot_buttons.size() >= 3:
			CAUISkinRegistry.bind_button(_spot_buttons[2], img_lib, "square_play", "Cổng Vào Phòng Nhanh", Vector2(124.0, 30.0), "blue")
		if _global_bar != null:
			_global_bar.bind_assets(img_lib)
			_global_bar.configure_for_stage("lobby_square")
	if _player_avatar != null and ctx != null:
		_player_avatar.bind_context(img_lib, null, ctx.selected_character_id, ctx.get_active_cosmetic_loadout())
		_player_avatar.position = _player_pos - Vector2(32.0, 52.0)
	queue_redraw()


func _sync_panel_styles() -> void:
	if _left_panel != null:
		var left_tex: Texture2D = CAOrigUI.try_load_orig_texture(img_lib.catalog if img_lib != null else null, "LobbySquare/LeftSideUI_Img_BG") if img_lib != null else null
		if left_tex != null:
			var sbt := StyleBoxTexture.new()
			sbt.texture = left_tex
			sbt.content_margin_left = 10.0
			sbt.content_margin_right = 10.0
			sbt.content_margin_top = 10.0
			sbt.content_margin_bottom = 10.0
			_left_panel.add_theme_stylebox_override("panel", sbt)
		elif has_bg_sprite:
			_left_panel.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.08, 0.28, 0.62, 0.56), Color(0.55, 0.86, 1.0, 0.78), 10, 2, 10, 8, 0))
		else:
			CAOrigUI.style_dialog_panel(_left_panel)
	if _minimap != null:
		if has_bg_sprite:
			_minimap.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.06, 0.22, 0.52, 0.45), Color(0.58, 0.88, 1.0, 0.80), 8, 1, 5, 5, 0))
		else:
			CAOrigUI.style_dialog_panel(_minimap)


func _build_ui() -> void:
	# Interactive NPC / Big Tree / Portal CACtrlImage objects in Square ground
	for spot: Dictionary in _npc_spots:
		var sid: String = str(spot.get("id", ""))
		var p: Vector2 = spot.get("pos", Vector2.ZERO) as Vector2
		var spot_img := CACtrlImage.new(0, p - Vector2(40.0, 40.0), Vector2(80.0, 80.0))
		spot_img.fallback_fill = Color(0.0, 0.0, 0.0, 0.0)
		add_child(spot_img)
		_spot_imgs[sid] = spot_img

	# Left side UI panel (CLobbySquareLeftSideUI)
	_left_panel = PanelContainer.new()
	_left_panel.position = Vector2(12.0, 64.0)
	_left_panel.size = Vector2(148.0, 224.0)
	CAOrigUI.style_dialog_panel(_left_panel)
	add_child(_left_panel)

	var lvb := VBoxContainer.new()
	lvb.add_theme_constant_override("separation", 8)
	_left_panel.add_child(lvb)

	var lbl := CACtrlLabel.new(0, "QUẢNG TRƯỜNG")
	lbl.apply_title_style(13, Color(1.0, 0.94, 0.56), HORIZONTAL_ALIGNMENT_CENTER)
	lvb.add_child(lbl)

	_spot_buttons.clear()
	for spot: Dictionary in _npc_spots:
		var sid: String = str(spot.get("id", ""))
		var b := CACtrlButton.new(0, Vector2.ZERO)
		b.click_sound_wave = "Bt_c_Pop"
		b.bind_sprite(null, [], Vector2.ZERO, str(spot.get("label", "")), Vector2(124.0, 30.0), "blue", false)
		b.pressed.connect(func() -> void:
			_player_pos = spot.get("pos", Vector2(400.0, 320.0)) as Vector2
			if _player_avatar != null:
				_player_avatar.position = _player_pos - Vector2(32.0, 52.0)
			if sid == "portal_room":
				square_quick_join_requested.emit()
			else:
				square_npc_interacted.emit(sid)
			queue_redraw()
		)
		_spot_buttons.append(b)
		lvb.add_child(b)

	_btn_back = CACtrlButton.new(0, Vector2.ZERO)
	_btn_back.click_sound_wave = "Bt_c_Out"
	_btn_back.bind_sprite(null, [], Vector2.ZERO, "VỀ SẢNH CHỜ", Vector2(124.0, 30.0), "gold", false)
	_btn_back.pressed.connect(func() -> void: back_to_lobby_requested.emit())
	lvb.add_child(_btn_back)

	# Player avatar walking in square
	_player_avatar = CAAvatarRenderer.new(CAAvatarRenderer.EContextMode.MODE_GAME, Vector2(64.0, 72.0))
	_player_avatar.position = _player_pos - Vector2(32.0, 52.0)
	add_child(_player_avatar)

	# Top-right MiniMap (CLobbySquareMiniMap)
	_minimap = PanelContainer.new()
	_minimap.position = Vector2(636.0, 14.0)
	_minimap.size = Vector2(150.0, 112.0)
	CAOrigUI.style_dialog_panel(_minimap)
	add_child(_minimap)

	_minimap_img = CACtrlImage.new(0, Vector2.ZERO, Vector2(138.0, 98.0))
	_minimap_img.keep_aspect = true
	_minimap.add_child(_minimap_img)

	# Bottom Global Navigation Bar (reusable CACtrlGlobalBar)
	_global_bar = CACtrlGlobalBar.new("lobby_square")
	_global_bar.action_triggered.connect(_on_global_bar_action)
	add_child(_global_bar)


func _on_global_bar_action(action_key: String) -> void:
	match action_key:
		"option":
			feature_dialog_requested.emit("option")
		"back":
			back_to_lobby_requested.emit()
		"exit":
			back_to_server_requested.emit()
		"shop":
			open_shop_stage_requested.emit()
		"market":
			feature_dialog_requested.emit("special_market")
		"myitem":
			feature_dialog_requested.emit("inventory")
		"guide":
			feature_dialog_requested.emit("guide")
		"messenger":
			feature_dialog_requested.emit("social")


func _draw() -> void:
	super._draw()
	if not has_bg_sprite and _tile_ground_res != null and _tile_ground_res.is_valid():
		var gtex: Texture2D = _tile_ground_res.get_frame_texture(0)
		if gtex != null:
			var tw: float = maxf(32.0, gtex.get_size().x)
			var th: float = maxf(32.0, gtex.get_size().y)
			var x: float = 0.0
			while x < size.x:
				var y: float = 0.0
				while y < size.y:
					draw_texture_rect(gtex, Rect2(Vector2(x, y), Vector2(tw, th)), false)
					y += th
				x += tw
	for spot: Dictionary in _npc_spots:
		var sid: String = str(spot.get("id", ""))
		var sp_img: CACtrlImage = _spot_imgs.get(sid, null) as CACtrlImage
		if sp_img != null and sp_img.image_res != null and sp_img.image_res.is_valid():
			continue
		var p: Vector2 = spot.get("pos", Vector2.ZERO) as Vector2
		var col: Color = spot.get("color", Color.WHITE) as Color
		draw_circle(p, 22.0, col)
		draw_arc(p, 22.0, 0.0, TAU, 24, Color(0.06, 0.14, 0.30), 2.5)
	if _player_avatar == null or not _player_avatar.visible:
		draw_circle(_player_pos, 10.0, Color(1.0, 0.92, 0.24))
