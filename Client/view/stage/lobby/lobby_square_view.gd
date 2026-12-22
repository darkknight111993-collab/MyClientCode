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
signal exit_game_requested

var _left_panel: PanelContainer = null
var _minimap: PanelContainer = null
var _minimap_img: CACtrlImage = null
var _player_avatar: CAAvatarRenderer = null
var _player_bomber_view: GOBomberView = null
var _btn_back: CACtrlButton = null
var _global_bar: CACtrlGlobalBar = null
var _spot_buttons: Array[CACtrlButton] = []
var _spot_imgs: Dictionary = {} # sid -> CACtrlImage
var _tile_ground_res: CAImageResource = null
var _player_pos: Vector2 = Vector2(400.0, 320.0)
var _walk_target: Vector2 = Vector2(400.0, 320.0)
var _walking_to_target: bool = false
var _pending_spot_id: String = ""
var _sim_accum_ms: float = 0.0
var square_stage_sim: LobbySquareStage = null
var local_square_bomber: GOLobbySquareBomber = null
var local_square_fx: SquareGOBomberEffect = null
var _npc_spots: Array[Dictionary] = [
	{"id": "big_tree", "label": "Cây Cổ Thụ Sự Kiện", "pos": Vector2(400.0, 190.0), "color": Color(0.24, 0.78, 0.32)},
	{"id": "quest_npc", "label": "NPC Nhiệm Vụ", "pos": Vector2(240.0, 310.0), "color": Color(1.0, 0.80, 0.18)},
	{"id": "portal_room", "label": "Cổng Vào Phòng Nhanh", "pos": Vector2(560.0, 310.0), "color": Color(0.32, 0.74, 1.0)},
]


func _init() -> void:
	super._init("LobbySquareStage")
	square_stage_sim = LobbySquareStage.new()
	local_square_bomber = GOLobbySquareBomber.new()
	local_square_fx = SquareGOBomberEffect.new(0)
	square_stage_sim.register_plaza_entity(1, local_square_bomber)
	square_stage_sim.local_bomber_id = 1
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
		_global_bar.set_no_fallback_draw(true)
		_global_bar.bind_assets(img_lib)
		if ctx != null:
			_global_bar.set_two_player_mode(ctx.is_two_player_mode())
			_global_bar.bind_event_config(ctx.event_config)
		_global_bar.configure_for_stage("lobby_square")
	_sync_square_bomber_from_ctx()
	queue_redraw()


func _sync_square_bomber_from_ctx() -> void:
	var cid: int = ctx.selected_character_id if ctx != null else 0
	var ld: Dictionary = ctx.get_active_cosmetic_loadout() if ctx != null else {}
	var db: CatalogDB = img_lib.catalog if img_lib != null else null
	if local_square_bomber != null:
		local_square_bomber.char_id = cid
		local_square_bomber.set_valid(true)
		local_square_bomber.set_pos(int(_player_pos.x), int(_player_pos.y))
		local_square_bomber.apply_cosmetic_loadout(ld)
		if db != null:
			db.bind_game_object(local_square_bomber, CharacterCatalog.get_template_name(cid))
		local_square_bomber.set_state_and_reset(GOBomber.STATE_STOP_BASE + GOBomberBase.DIR_DOWN)
	if _player_bomber_view != null and local_square_bomber != null:
		_player_bomber_view.bind_bomber(local_square_bomber, db)
		_player_bomber_view.sync_from_sim(0)
	if _player_avatar != null and ctx != null:
		_player_avatar.bind_context(img_lib, null, cid, ld)
		_player_avatar.position = _player_pos - Vector2(32.0, 52.0)
		_player_avatar.visible = (db == null or not local_square_bomber.has_template())


func show_square_chat(msg: String, channel: int = 0) -> void:
	if local_square_bomber == null:
		return
	var now_ms: int = int(Time.get_ticks_msec()) + 1
	local_square_bomber.chat_text = msg
	if channel == 1:
		local_square_bomber.chat_bubble_timer_b = now_ms
		local_square_bomber.chat_state_b = 1
	else:
		local_square_bomber.chat_bubble_timer_a = now_ms
		local_square_bomber.chat_state_a = 1
	local_square_bomber.update_chat_bubble(now_ms)


func _process(delta: float) -> void:
	if not visible or local_square_bomber == null:
		return
	_sim_accum_ms += delta * 1000.0
	var stepped: bool = false
	while _sim_accum_ms >= 30.0:
		_sim_accum_ms -= 30.0
		_step_square_sim(30)
		stepped = true
	if stepped:
		if _player_bomber_view != null:
			_player_bomber_view.sync_from_sim(int(_sim_accum_ms))
		if _player_avatar != null:
			_player_avatar.position = _player_pos - Vector2(32.0, 52.0)


func _step_square_sim(delta_ms: int) -> void:
	var move_dir: int = -1
	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A):
		move_dir = GOBomberBase.DIR_LEFT
	elif Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D):
		move_dir = GOBomberBase.DIR_RIGHT
	elif Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W):
		move_dir = GOBomberBase.DIR_UP
	elif Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S):
		move_dir = GOBomberBase.DIR_DOWN

	if move_dir >= 0:
		_walking_to_target = false
		_pending_spot_id = ""
		var wstate: int = GOBomber.STATE_WALK_BASE + move_dir
		if local_square_bomber.state != wstate:
			local_square_bomber.set_state_and_reset(wstate)
	elif _walking_to_target:
		var diff: Vector2 = _walk_target - _player_pos
		if diff.length() <= 6.0:
			_walking_to_target = false
			local_square_bomber.set_state_and_reset(GOBomber.STATE_STOP_BASE + local_square_bomber.get_facing_dir())
			if not _pending_spot_id.is_empty():
				var spot_id: String = _pending_spot_id
				_pending_spot_id = ""
				if spot_id == "portal_room":
					square_quick_join_requested.emit()
				else:
					local_square_bomber.begin_interaction(_npc_spot_index(spot_id))
					square_npc_interacted.emit(spot_id)
		else:
			var tdir: int = (
				(GOBomberBase.DIR_LEFT if diff.x < 0.0 else GOBomberBase.DIR_RIGHT)
				if absf(diff.x) >= absf(diff.y)
				else (GOBomberBase.DIR_UP if diff.y < 0.0 else GOBomberBase.DIR_DOWN)
			)
			var wstate2: int = GOBomber.STATE_WALK_BASE + tdir
			if local_square_bomber.state != wstate2:
				local_square_bomber.set_state_and_reset(wstate2)
	else:
		var fdir: int = local_square_bomber.get_facing_dir()
		if local_square_bomber.state >= GOBomber.STATE_WALK_BASE and local_square_bomber.state <= GOBomber.STATE_WALK_BASE + 3:
			local_square_bomber.set_state_and_reset(GOBomber.STATE_STOP_BASE + fdir)

	local_square_bomber.square_step_logic()
	local_square_bomber.update_chat_bubble(int(Time.get_ticks_msec()) + 1)
	local_square_bomber.update_lobby_idle(delta_ms)
	if local_square_fx != null:
		local_square_fx.update(delta_ms)

	# Keep bomber inside walkable plaza bounds
	var cx: int = clampi(local_square_bomber.pos_x, 175, 760)
	var cy: int = clampi(local_square_bomber.pos_y, 130, 500)
	if cx != local_square_bomber.pos_x or cy != local_square_bomber.pos_y:
		local_square_bomber.set_pos(cx, cy)
	_player_pos = Vector2(float(local_square_bomber.pos_x), float(local_square_bomber.pos_y))


func _npc_spot_index(spot_id: String) -> int:
	for i in range(_npc_spots.size()):
		if str(_npc_spots[i].get("id", "")) == spot_id:
			return i
	return -1


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.position.x > 165.0 and mb.position.y < 520.0:
				_walk_target = Vector2(clampf(mb.position.x, 175.0, 760.0), clampf(mb.position.y, 130.0, 500.0))
				_walking_to_target = true
				_pending_spot_id = ""
				if local_square_bomber != null:
					local_square_bomber.end_interaction()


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
			_walk_target = spot.get("pos", Vector2(400.0, 320.0)) as Vector2
			_walking_to_target = true
			_pending_spot_id = sid
			if local_square_bomber != null:
				local_square_bomber.begin_interaction(_npc_spot_index(sid))
			queue_redraw()
		)
		_spot_buttons.append(b)
		lvb.add_child(b)

	_btn_back = CACtrlButton.new(0, Vector2.ZERO)
	_btn_back.click_sound_wave = "Bt_c_Out"
	_btn_back.bind_sprite(null, [], Vector2.ZERO, "VỀ SẢNH CHỜ", Vector2(124.0, 30.0), "gold", false)
	_btn_back.pressed.connect(func() -> void: back_to_lobby_requested.emit())
	lvb.add_child(_btn_back)

	# Live GOLobbySquareBomber rendered via GOBomberView + CAAvatarRenderer fallback
	_player_bomber_view = GOBomberView.new()
	_player_bomber_view.z_index = 4
	add_child(_player_bomber_view)

	_player_avatar = CAAvatarRenderer.new(CAAvatarRenderer.EContextMode.MODE_GAME, Vector2(64.0, 72.0))
	_player_avatar.position = _player_pos - Vector2(32.0, 52.0)
	_player_avatar.visible = false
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
	_global_bar.set_no_fallback_draw(true)
	_global_bar.action_triggered.connect(_on_global_bar_action)
	add_child(_global_bar)


func _on_global_bar_action(action_key: String) -> void:
	match action_key:
		"option":
			feature_dialog_requested.emit("option")
		"back", "toggle_ui":
			back_to_lobby_requested.emit()
		"exit":
			exit_game_requested.emit()
		"shop":
			open_shop_stage_requested.emit()
		"market", "magic_market":
			feature_dialog_requested.emit("user_market")
		"coupon_shop", "gachapon", "promo_basket", "promo_mmarble", "promo_marble_coin", "promo_big_luck_box", "promo_tl_shop":
			feature_dialog_requested.emit("special_market")
		"magic_box":
			feature_dialog_requested.emit("magic_box")
		"tournament":
			feature_dialog_requested.emit("ranking")
		"quest":
			feature_dialog_requested.emit("quest")
		"profile":
			feature_dialog_requested.emit("profile")
		"guild":
			feature_dialog_requested.emit("guild")
		"myitem":
			feature_dialog_requested.emit("profile_item")
		"guide":
			feature_dialog_requested.emit("guide")
		"messenger":
			feature_dialog_requested.emit("social")
		"plant_tree", "confused_fight", "confused_fight_alt_6021", "snowy_champ", "iam_boss", "sea_champion", "special_login", "attend_king", "big_event", "bnb_olympic", "quest_marble", "ca_hero", "level_bar", "capoint_bar", "follow_me", "level_jumping", "redeem_novice", "hi_lobby_square", "ca_quiz", "funfun_binggo":
			feature_dialog_requested.emit("event")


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
	if (_player_bomber_view == null or not _player_bomber_view.visible) and (_player_avatar == null or not _player_avatar.visible):
		draw_circle(_player_pos, 10.0, Color(1.0, 0.92, 0.24))
