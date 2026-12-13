# @orig_class: CLobbySquareStage, CLobbySquareLeftSideUI, CLobbySquareMiniMap, CLobbySquareGameContext, CLobbySquareGameContextMan, CGOLobbySquareBigTree, CGOLobbySquareQuestNpc, CMapActionLobbySquareDefault, CMapScriptLobbySquare, CCmdLobbySquareAutoJoin, CCmdLobbySquareJoinUserRoom, CCmdLobbySquareFollowUserArea, CCmdLobbySquareWaitSessionInfo, CCmdLobbySquareEventNoticePopup, CCmdLobbySquareInduceSimpleGameUserTransNotify
# @port_phase: P3_3_LOBBY_PREPARE
class_name LobbySquareView
extends CAStageBaseView

# Crazy Arcade Lobby Square (Quảng trường) view mirroring CLobbySquareStage:
#   - Interactive square ground with TileSquare / TileLobbySquare sprites, Big Tree & Quest NPC markers
#   - Left-side shortcut menu (CLobbySquareLeftSideUI) wired with CAUISkinRegistry
#   - Top-right square minimap (CLobbySquareMiniMap / Square/SQ_MiniMap)

signal square_npc_interacted(npc_id: String)
signal square_quick_join_requested
signal back_to_lobby_requested

var _minimap: PanelContainer = null
var _minimap_tex: TextureRect = null
var _player_avatar: CAAvatarRenderer = null
var _btn_back: CACtrlButton = null
var _spot_buttons: Array[CACtrlButton] = []
var _tile_ground_res: CAImageResource = null
var _big_tree_res: CAImageResource = null
var _quest_npc_res: CAImageResource = null
var _portal_res: CAImageResource = null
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
	if img_lib != null:
		_tile_ground_res = img_lib.load_sprite_candidates([
			"TileSquare/SQ_ground000",
			"TileLobbySquare/Avatar_00",
		])
		_big_tree_res = img_lib.load_sprite_candidates([
			"TileLobbySquare/Avatar_object",
			"LobbySquare/ElecDisplay001",
		])
		_quest_npc_res = img_lib.load_sprite_candidates([
			"LobbySquare/DailyQuestPopupObject",
			"LobbySquare/DailyQuestPopupObject_Ready",
		])
		_portal_res = img_lib.load_sprite_candidates([
			"TileLobbySquare/Avatar_shop00",
			"LobbySquare/ChatUI_Bt_QuickJoin",
		])
		if _minimap_tex != null:
			var mm_res: CAImageResource = img_lib.load_sprite_candidates([
				"Square/SQ_MiniMap",
				"LobbySquare/LeftSideUI_Img_BG",
			])
			_minimap_tex.texture = mm_res.get_frame_texture(0) if (mm_res != null and mm_res.is_valid()) else null
		CAUISkinRegistry.bind_button(_btn_back, img_lib, "square_back", "VỀ SẢNH CHỜ", Vector2(124.0, 30.0), "gold")
		if _spot_buttons.size() >= 3:
			CAUISkinRegistry.bind_button(_spot_buttons[2], img_lib, "square_play", "Cổng Vào Phòng Nhanh", Vector2(124.0, 30.0), "blue")
	if _player_avatar != null and ctx != null:
		_player_avatar.bind_context(img_lib, null, ctx.selected_character_id, ctx.get_active_cosmetic_loadout())
		_player_avatar.position = _player_pos - Vector2(32.0, 52.0)
	queue_redraw()


func _build_ui() -> void:
	# Left side UI panel (CLobbySquareLeftSideUI)
	var left_panel := PanelContainer.new()
	left_panel.position = Vector2(12.0, 64.0)
	left_panel.size = Vector2(148.0, 224.0)
	CAOrigUI.style_dialog_panel(left_panel)
	add_child(left_panel)

	var lvb := VBoxContainer.new()
	lvb.add_theme_constant_override("separation", 8)
	left_panel.add_child(lvb)

	var lbl := Label.new()
	lbl.text = "QUẢNG TRƯỜNG"
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CAOrigUI.style_label_title(lbl, 13, Color(1.0, 0.94, 0.56))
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

	_minimap_tex = TextureRect.new()
	_minimap_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_minimap_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_minimap_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_minimap.add_child(_minimap_tex)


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
		var p: Vector2 = spot.get("pos", Vector2.ZERO) as Vector2
		var col: Color = spot.get("color", Color.WHITE) as Color
		var sres: CAImageResource = _big_tree_res if sid == "big_tree" else (_quest_npc_res if sid == "quest_npc" else _portal_res)
		var drew_tex: bool = false
		if sres != null and sres.is_valid():
			var stex: Texture2D = sres.get_frame_texture(0)
			if stex != null:
				var sz: Vector2 = stex.get_size()
				var draw_w: float = clampf(sz.x, 36.0, 110.0)
				var draw_h: float = clampf(sz.y, 36.0, 110.0)
				draw_texture_rect(stex, Rect2(p - Vector2(draw_w * 0.5, draw_h * 0.5), Vector2(draw_w, draw_h)), false)
				drew_tex = true
		if not drew_tex:
			draw_circle(p, 22.0, col)
			draw_arc(p, 22.0, 0.0, TAU, 24, Color(0.06, 0.14, 0.30), 2.5)
	if _player_avatar == null or not _player_avatar.visible:
		draw_circle(_player_pos, 10.0, Color(1.0, 0.92, 0.24))
