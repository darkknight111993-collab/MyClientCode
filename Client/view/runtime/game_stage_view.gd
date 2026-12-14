class_name GameStageView
extends Node2D

signal restart_requested
signal return_to_prepare_requested
signal return_to_lobby_requested
signal open_meta_overlay_requested

const BOARD_OFFSET: Vector2 = Vector2(20.0, 40.0)
const TILE_PX: int = TileGrid.TILE_SIZE

var match_ctrl: MatchController = null
var catalog: CatalogDB = null

var _board_root: Node2D = null
var _ground_layer: Node2D = null
var _entity_layer: Node2D = null
var _overlay_layer: Node2D = null
var _hud_layer: CanvasLayer = null

var _hud_top_label: Label = null
var _hud_timer_label: Label = null
var _hud_roster_label: Label = null
var _hud_stats_label: Label = null
var _hud_bottom_label: Label = null
var _result_backdrop: ColorRect = null
var _result_panel: PanelContainer = null
var _result_header_label: Label = null
var _result_label: Label = null
var _result_badge_label: Label = null
var _result_sub_label: Label = null
var _result_uidialog: UIDialog = null

var _img_lib: CAImageLib = null
var _battle_fx_view: CABattleParticleFxView = null
var _ui_fx_overlay: CAUiFxOverlayView = null
var _rpg_skill_bar: RpgSkillBarView = null
var _result_dlg_view: GameResultDlgView = null
var _fx_seen_lucci_ids: Dictionary = {}
var _fx_pet_save_was_active: bool = false
var _fx_pet_trail_tick: int = 0
var _fx_hurry_30_shown: bool = false
var _fx_hurry_10_shown: bool = false
var _fx_result_banner_shown: bool = false

var _object_sprites: Dictionary = {} # Vector2i -> Node2D
var _object_tile_names: Dictionary = {} # Vector2i -> String
var _ground_nodes: Dictionary = {} # Vector2i -> Node2D
var _ground_tile_names: Dictionary = {} # Vector2i -> String
var _bomber_views: Array[GOBomberView] = []
var _bomber_bound_templates: Dictionary = {} # slot -> String
var _bomb_views: Dictionary = {} # instance_id -> GOBombView
var _flame_views: Dictionary = {} # instance_id -> GameObjectView
var _item_views: Dictionary = {} # instance_id -> GameObjectView
var _bubble_views: Dictionary = {} # slot -> GameObjectView
var _monster_views: Dictionary = {} # instance_id -> GameObjectView
var _fx_views: Dictionary = {} # instance_id -> GameObjectView
var _dart_views: Dictionary = {} # instance_id -> GameObjectView
var _trap_views: Dictionary = {} # instance_id -> GameObjectView
var _ship_views: Dictionary = {} # instance_id -> GameObjectView
var _clone_views: Dictionary = {} # instance_id -> GameObjectView
var _deco_views: Dictionary = {} # instance_id -> GameObjectView
var _pet_view: GameObjectView = null
var _dynamic_overlay_drawer: Node2D = null


func _ready() -> void:
	_board_root = Node2D.new()
	_board_root.position = BOARD_OFFSET
	add_child(_board_root)

	_ground_layer = Node2D.new()
	_ground_layer.z_index = -100
	_board_root.add_child(_ground_layer)

	_entity_layer = Node2D.new()
	_entity_layer.y_sort_enabled = false
	_board_root.add_child(_entity_layer)

	_overlay_layer = Node2D.new()
	_overlay_layer.z_index = 2000
	_board_root.add_child(_overlay_layer)

	_dynamic_overlay_drawer = Node2D.new()
	_dynamic_overlay_drawer.z_index = 1500
	_dynamic_overlay_drawer.draw.connect(_draw_dynamic_overlays)
	_board_root.add_child(_dynamic_overlay_drawer)

	_build_hud()


func set_view_active(active: bool) -> void:
	visible = active
	if _hud_layer != null:
		_hud_layer.visible = active
	if not active:
		_close_result_uidialog()
		if _result_dlg_view != null:
			_result_dlg_view.close_result()
		if _battle_fx_view != null:
			_battle_fx_view.clear_all()
		if _ui_fx_overlay != null:
			_ui_fx_overlay.clear_all_fx()


func _build_hud() -> void:
	_hud_layer = CanvasLayer.new()
	add_child(_hud_layer)

	# Outer Crazy Arcade aquatic border bars around the 600x520 playfield (20,40 -> 620,560)
	var top_bar := PanelContainer.new()
	top_bar.position = Vector2.ZERO
	top_bar.size = Vector2(800.0, 38.0)
	top_bar.add_theme_stylebox_override("panel", CAOrigUI.make_box(CAOrigUI.COL_HEADER_BLUE, CAOrigUI.COL_FRAME_DARK, 0, 2, 10, 4, 0))
	_hud_layer.add_child(top_bar)

	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 8)
	top_bar.add_child(top_row)

	_hud_top_label = CACtrlLabel.new(8010, "")
	_hud_top_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_label_title(_hud_top_label, 14, Color(1.0, 0.97, 0.80))
	top_row.add_child(_hud_top_label)

	var btn_meta := CACtrlButton.new(8001)
	btn_meta.bind_sprite(null, [], Vector2.ZERO, "Cửa hàng / Pet", Vector2(114.0, 28.0), "orange", false)
	btn_meta.pressed.connect(func() -> void: open_meta_overlay_requested.emit())
	top_row.add_child(btn_meta)

	var btn_leave := CACtrlButton.new(8002)
	btn_leave.bind_sprite(null, [], Vector2.ZERO, "Về phòng", Vector2(82.0, 28.0), "red", false)
	btn_leave.pressed.connect(func() -> void: return_to_prepare_requested.emit())
	top_row.add_child(btn_leave)

	# Left thin frame border (x=0..20, y=38..600)
	var left_bar := ColorRect.new()
	left_bar.color = CAOrigUI.COL_FRAME_BLUE
	left_bar.position = Vector2(0.0, 38.0)
	left_bar.size = Vector2(20.0, 562.0)
	_hud_layer.add_child(left_bar)

	# Bottom classic Boom Online hotkey & item strip (x=20..626, y=562..600)
	var bot_bar := PanelContainer.new()
	bot_bar.position = Vector2(20.0, 560.0)
	bot_bar.size = Vector2(610.0, 40.0)
	bot_bar.add_theme_stylebox_override("panel", CAOrigUI.make_box(CAOrigUI.COL_FRAME_BLUE, CAOrigUI.COL_FRAME_DARK, 6, 2, 8, 2, 0))
	_hud_layer.add_child(bot_bar)

	_hud_bottom_label = CACtrlLabel.new(8011, "[WASD/Mũi tên] Di chuyển  |  [Space] Đặt bóng  |  [E/Shift] Kim  |  [Q] Skill  |  [F5] Chơi lại")
	_hud_bottom_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hud_bottom_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	CAOrigUI.style_label_title(_hud_bottom_label, 12, Color(0.95, 0.99, 1.0))
	bot_bar.add_child(_hud_bottom_label)

	# Right classic Boom Online HUD Panel (x=632..800, y=38..600)
	var side_panel := PanelContainer.new()
	side_panel.position = Vector2(632.0, 38.0)
	side_panel.size = Vector2(168.0, 562.0)
	side_panel.add_theme_stylebox_override("panel", CAOrigUI.make_box(CAOrigUI.COL_FRAME_BLUE, CAOrigUI.COL_FRAME_DARK, 0, 2, 8, 8, 0))
	_hud_layer.add_child(side_panel)

	var svb := VBoxContainer.new()
	svb.add_theme_constant_override("separation", 8)
	side_panel.add_child(svb)

	# Digital Match Clock Box
	var clock_box := PanelContainer.new()
	clock_box.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.05, 0.24, 0.54), Color(1.0, 0.84, 0.20), 10, 2, 6, 6, 2))
	svb.add_child(clock_box)

	_hud_timer_label = CACtrlLabel.new(8012, "03:00")
	_hud_timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CAOrigUI.style_label_title(_hud_timer_label, 24, Color(1.0, 0.90, 0.22))
	clock_box.add_child(_hud_timer_label)

	# Roster Card
	var roster_box := PanelContainer.new()
	CAOrigUI.style_inner_panel(roster_box)
	svb.add_child(roster_box)

	_hud_roster_label = CACtrlLabel.new(8013, "")
	_hud_roster_label.custom_minimum_size = Vector2(0.0, 128.0)
	_hud_roster_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CAOrigUI.style_label_body(_hud_roster_label, 11)
	roster_box.add_child(_hud_roster_label)

	# Player Stats & Mode Card
	var stats_box := PanelContainer.new()
	stats_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(stats_box)
	svb.add_child(stats_box)

	_hud_stats_label = CACtrlLabel.new(8014, "")
	_hud_stats_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CAOrigUI.style_label_body(_hud_stats_label, 12)
	stats_box.add_child(_hud_stats_label)

	# Ported G5 Battle Particle FX & UI FX Overlay (non-blocking, over playfield & HUD)
	_battle_fx_view = CABattleParticleFxView.new()
	_hud_layer.add_child(_battle_fx_view)

	_ui_fx_overlay = CAUiFxOverlayView.new()
	_hud_layer.add_child(_ui_fx_overlay)

	# Ported G3.4 RPG / Monster / SnowFight Skill Bar (shown dynamically for skill modes)
	_rpg_skill_bar = RpgSkillBarView.new()
	_rpg_skill_bar.position = Vector2(24.0, 494.0)
	_rpg_skill_bar.visible = false
	_rpg_skill_bar.skill_cast_requested.connect(_on_rpg_skill_cast)
	_hud_layer.add_child(_rpg_skill_bar)

	# Authentic Boom Online Result Dialog Overlay
	_result_backdrop = ColorRect.new()
	_result_backdrop.color = Color(0.02, 0.08, 0.20, 0.56)
	_result_backdrop.position = Vector2(20.0, 40.0)
	_result_backdrop.size = Vector2(600.0, 520.0)
	_result_backdrop.visible = false
	_hud_layer.add_child(_result_backdrop)

	_result_panel = PanelContainer.new()
	_result_panel.position = Vector2(85.0, 108.0)
	_result_panel.size = Vector2(430.0, 304.0)
	CAOrigUI.style_dialog_panel(_result_panel)
	_result_backdrop.add_child(_result_panel)

	var res_box := VBoxContainer.new()
	res_box.alignment = BoxContainer.ALIGNMENT_CENTER
	res_box.add_theme_constant_override("separation", 8)
	_result_panel.add_child(res_box)

	var hdr_bar := PanelContainer.new()
	hdr_bar.add_theme_stylebox_override("panel", CAOrigUI.make_box(CAOrigUI.COL_HEADER_BLUE, CAOrigUI.COL_FRAME_DARK, 8, 2, 10, 5, 1))
	res_box.add_child(hdr_bar)

	_result_header_label = CACtrlLabel.new(8015, "TỔNG KẾT TRẬN ĐẤU (CGameResultRewardDlg)")
	_result_header_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CAOrigUI.style_label_title(_result_header_label, 13, Color(1.0, 0.96, 0.78))
	hdr_bar.add_child(_result_header_label)

	_result_label = CACtrlLabel.new(8016, "")
	_result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CAOrigUI.style_label_title(_result_label, 28, Color(1.0, 0.90, 0.20))
	res_box.add_child(_result_label)

	_result_badge_label = CACtrlLabel.new(8017, "")
	_result_badge_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CAOrigUI.style_label_title(_result_badge_label, 12, Color(0.68, 0.96, 1.0))
	res_box.add_child(_result_badge_label)

	var sub_card := PanelContainer.new()
	sub_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(sub_card)
	res_box.add_child(sub_card)

	_result_sub_label = CACtrlLabel.new(8018, "")
	_result_sub_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_result_sub_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CAOrigUI.style_label_body(_result_sub_label, 13)
	sub_card.add_child(_result_sub_label)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 8)
	res_box.add_child(btn_row)

	var btn_again := CACtrlButton.new(8003)
	btn_again.bind_sprite(null, [], Vector2.ZERO, "CHƠI LẠI (F5)", Vector2(108.0, 32.0), "gold", false)
	btn_again.pressed.connect(func() -> void: restart_requested.emit())
	btn_row.add_child(btn_again)

	var btn_room := CACtrlButton.new(8004)
	btn_room.bind_sprite(null, [], Vector2.ZERO, "VỀ PHÒNG", Vector2(88.0, 32.0), "blue", false)
	btn_room.pressed.connect(func() -> void: return_to_prepare_requested.emit())
	btn_row.add_child(btn_room)

	var btn_detail := CACtrlButton.new(8005)
	btn_detail.bind_sprite(null, [], Vector2.ZERO, "CHI TIẾT", Vector2(82.0, 32.0), "green", false)
	btn_detail.pressed.connect(_open_detailed_result_dlg)
	btn_row.add_child(btn_detail)

	var btn_lobby := CACtrlButton.new(8006)
	btn_lobby.bind_sprite(null, [], Vector2.ZERO, "SẢNH CHỜ", Vector2(88.0, 32.0), "red", false)
	btn_lobby.pressed.connect(func() -> void: return_to_lobby_requested.emit())
	btn_row.add_child(btn_lobby)

	# Ported G3.5 Detailed Match Result, EXP & Bonus Reward Dialog
	_result_dlg_view = GameResultDlgView.new()
	_result_dlg_view.result_confirmed.connect(func() -> void: return_to_prepare_requested.emit())
	_result_dlg_view.replay_requested.connect(func() -> void:
		if _ui_fx_overlay != null:
			_ui_fx_overlay.spawn_banner("Đã lưu Replay trận đấu!", Color(0.62, 0.94, 1.0), 1.5)
	)
	_hud_layer.add_child(_result_dlg_view)


func bind_match(p_match: MatchController, p_catalog: CatalogDB) -> void:
	_close_result_uidialog()
	if _result_dlg_view != null:
		_result_dlg_view.close_result()
	match_ctrl = p_match
	catalog = p_catalog
	_img_lib = CAImageLib.new(catalog)
	if _result_panel != null:
		CAOrigUI.style_dialog_panel(_result_panel, catalog, "AIBattle/Dlg_Result_Back")
	if _hud_layer != null:
		CAUISkinRegistry.bind_tree_buttons(_hud_layer, _img_lib, {
			8001: "lobby_shop",
			8002: "game_exit",
			8003: "result_replay",
			8004: "prepare_leave",
			8005: "common_ok",
			8006: "result_finish",
		})
	if _ui_fx_overlay != null:
		_ui_fx_overlay.bind_image_lib(_img_lib)
		_ui_fx_overlay.clear_all_fx()
	if _rpg_skill_bar != null:
		_rpg_skill_bar.bind_image_lib(_img_lib)
	if _result_dlg_view != null:
		_result_dlg_view.bind_image_lib(_img_lib)
	_fx_seen_lucci_ids.clear()
	_fx_pet_save_was_active = false
	_fx_pet_trail_tick = 0
	_fx_hurry_30_shown = false
	_fx_hurry_10_shown = false
	_fx_result_banner_shown = false
	if _battle_fx_view != null:
		_battle_fx_view.clear_all()
		var map_low: String = match_ctrl.map_name.to_lower() if match_ctrl != null else ""
		var mode_id: int = match_ctrl.ctx.selected_game_mode if (match_ctrl != null and match_ctrl.ctx != null) else 0
		var use_snow: bool = ("ice" in map_low) or ("snow" in map_low) or mode_id == GameplayEnums.EGameMode.MODE_SNOWBALL_FIGHT
		_battle_fx_view.set_ambient_snow(use_snow, 32)
	if _rpg_skill_bar != null:
		var mode_id2: int = match_ctrl.ctx.selected_game_mode if (match_ctrl != null and match_ctrl.ctx != null) else 0
		var show_skill_bar: bool = (
			mode_id2 == GameplayEnums.EGameMode.MODE_RPG
			or mode_id2 == GameplayEnums.EGameMode.MODE_MONSTER
			or mode_id2 == GameplayEnums.EGameMode.MODE_MONSTER_SEASON2
			or mode_id2 == GameplayEnums.EGameMode.MODE_SNOWBALL_FIGHT
		)
		_rpg_skill_bar.visible = show_skill_bar
	if _ui_fx_overlay != null and match_ctrl != null:
		_ui_fx_overlay.spawn_banner("BẮT ĐẦU TRẬN ĐẤU!", Color(1.0, 0.92, 0.28), 1.35)
	_rebuild_scene_nodes()
	sync_from_sim(0)


func _open_result_uidialog() -> void:
	if _result_uidialog != null or match_ctrl == null or match_ctrl.ctx == null or match_ctrl.ctx.window_man == null:
		return
	if match_ctrl.ai_battle_result_dlg != null:
		_result_uidialog = match_ctrl.ai_battle_result_dlg
	elif match_ctrl.result_reward_dlg != null:
		_result_uidialog = match_ctrl.result_reward_dlg
	else:
		var fallback_dlg := GameResultRewardDlg.new()
		fallback_dlg.show_rewards(match_ctrl.game_stage.game_result, 0, 0, 1.0)
		_result_uidialog = fallback_dlg
	match_ctrl.ctx.window_man.push_dialog(_result_uidialog)


func _close_result_uidialog() -> void:
	if _result_uidialog != null and match_ctrl != null and match_ctrl.ctx != null and match_ctrl.ctx.window_man != null:
		_result_uidialog.close()
		match_ctrl.ctx.window_man.pop_dialog(_result_uidialog)
	_result_uidialog = null


static func _format_end_reason_vn(reason: String) -> String:
	match reason:
		"timeout":
			return "Hết giờ thi đấu (00:00)"
		"boss_clear":
			return "Đã tiêu diệt toàn bộ Boss & Quái!"
		"boss_fail":
			return "Người chơi bị hạ trước Boss"
		"mode_rule":
			return "Hoàn thành điều kiện chế độ"
		_:
			return "Phân thắng bại theo đội hình"


func _clear_children(node: Node) -> void:
	if node == null:
		return
	for ch: Node in node.get_children():
		ch.queue_free()


func _rebuild_scene_nodes() -> void:
	_clear_children(_ground_layer)
	_clear_children(_entity_layer)
	_clear_children(_overlay_layer)
	_object_sprites.clear()
	_object_tile_names.clear()
	_ground_nodes.clear()
	_ground_tile_names.clear()
	_bomber_views.clear()
	_bomber_bound_templates.clear()
	_bomb_views.clear()
	_flame_views.clear()
	_item_views.clear()
	_bubble_views.clear()
	_monster_views.clear()
	_fx_views.clear()
	_dart_views.clear()
	_trap_views.clear()
	_ship_views.clear()
	_clone_views.clear()
	_deco_views.clear()
	_pet_view = null

	if match_ctrl == null or match_ctrl.tile_grid == null:
		return

	if catalog != null:
		for pt_key in match_ctrl.passable_tiles.keys():
			var pt: GOTilePassable = match_ctrl.passable_tiles[pt_key] as GOTilePassable
			if pt != null and not pt.tile_name.is_empty():
				catalog.bind_game_object(pt, pt.tile_name)
		for lt_key in match_ctrl.lucci_tiles.keys():
			var lt: GOTileStaticLucci = match_ctrl.lucci_tiles[lt_key] as GOTileStaticLucci
			if lt != null and not lt.template_name.is_empty():
				catalog.bind_game_object(lt, lt.template_name)

	var grid: TileGrid = match_ctrl.tile_grid
	for r in range(grid.rows):
		for c in range(grid.cols):
			var idx: int = r * grid.cols + c
			var gid: int = grid.ground_ids[idx]
			var oid: int = grid.object_ids[idx]
			var ttype: int = grid.tile_types[idx]
			var gname: String = grid.get_ground_name(c, r)
			var oname: String = grid.get_object_name(c, r)
			var cp := Vector2i(c, r)

			var g_fallback: Color = Color(0.28, 0.64, 0.34) if ((c + r) % 2 == 0) else Color(0.24, 0.58, 0.30)
			if grid.is_ice_ground_tile(c, r):
				g_fallback = Color(0.68, 0.90, 0.98) if ((c + r) % 2 == 0) else Color(0.60, 0.85, 0.96)
			elif "hole" in gname.to_lower():
				g_fallback = Color(0.14, 0.16, 0.22)
			elif "pinground" in gname.to_lower():
				g_fallback = Color(0.32, 0.36, 0.42)
			var g_node: Node2D = _create_tile_visual(gid, c, r, g_fallback)
			_ground_layer.add_child(g_node)
			_ground_nodes[cp] = g_node
			_ground_tile_names[cp] = gname

			if oid >= 0 and ttype != MapEnums.ETileType.TILE_GROUND:
				var fallback_col: Color = Color(0.84, 0.56, 0.24)
				if ttype == MapEnums.ETileType.TILE_STATIC:
					var lower_s: String = oname.to_lower()
					if "pinpillar" in lower_s:
						fallback_col = Color(0.55, 0.28, 0.30)
					elif "lucci" in lower_s:
						fallback_col = Color(0.24, 0.44, 0.72)
					else:
						fallback_col = Color(0.36, 0.44, 0.58)
				elif ttype == MapEnums.ETileType.TILE_PASSABLE:
					var lower_on: String = oname.to_lower()
					if "tent" in lower_on or "bombproof" in lower_on or "building" in lower_on or "icehouse" in lower_on:
						fallback_col = Color(0.86, 0.46, 0.22, 0.92)
					elif "pintile" in lower_on:
						fallback_col = Color(0.58, 0.62, 0.68, 0.90)
					elif "pass_" in lower_on:
						fallback_col = Color(0.24, 0.72, 0.95, 0.88)
					else:
						fallback_col = Color(0.18, 0.72, 0.36, 0.88)
				var o_node: Node2D = _create_tile_visual(oid, c, r, fallback_col)
				o_node.z_index = (r * TILE_PX + 39) if ttype != MapEnums.ETileType.TILE_PASSABLE else 1800
				if ttype == MapEnums.ETileType.TILE_PASSABLE:
					_overlay_layer.add_child(o_node)
				else:
					_entity_layer.add_child(o_node)
				_object_sprites[cp] = o_node
				_object_tile_names[cp] = oname

	for bi in range(match_ctrl.bombers.size()):
		var b: GOBomber = match_ctrl.bombers[bi]
		if catalog != null and not b.template_name.is_empty():
			catalog.bind_game_object(b, b.template_name)
		_bomber_bound_templates[bi] = b.template_name
		var bv := GOBomberView.new()
		_entity_layer.add_child(bv)
		bv.bind_bomber(b, catalog)
		_bomber_views.append(bv)

	if match_ctrl.local_pet != null and match_ctrl.local_pet.is_valid:
		_ensure_pet_view()


func _create_tile_visual(oid: int, col: int, row: int, fallback_color: Color) -> Node2D:
	var vis: Dictionary = {}
	if catalog != null and oid >= 0:
		var entry: Dictionary = catalog.get_by_id("main", oid)
		var tname: String = str(entry.get("name", ""))
		if not tname.is_empty():
			vis = catalog.get_default_visual(tname, "Default")

	var anchor: Vector2i = TileGrid.grid_to_pixel_anchor(col, row)
	var tex: Texture2D = vis.get("texture", null) as Texture2D
	if tex != null:
		var spr := Sprite2D.new()
		spr.centered = false
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.texture = tex
		spr.offset = vis.get("offset", Vector2.ZERO) as Vector2
		spr.position = Vector2(anchor.x, anchor.y)
		return spr

	var rect_holder := Node2D.new()
	rect_holder.position = Vector2(col * TILE_PX, row * TILE_PX)
	var cr := ColorRect.new()
	cr.color = fallback_color
	cr.size = Vector2(TILE_PX - 1, TILE_PX - 1)
	rect_holder.add_child(cr)
	return rect_holder


func _ensure_pet_view() -> void:
	if match_ctrl == null or match_ctrl.local_pet == null:
		return
	var pet: GOPet = match_ctrl.local_pet
	if _pet_view == null:
		if catalog != null and not pet.template_name.is_empty():
			catalog.bind_game_object(pet, pet.template_name)
		_pet_view = GameObjectView.new()
		_entity_layer.add_child(_pet_view)
		_pet_view.bind(pet, catalog)


func _sync_object_view_pool(pool: Dictionary, objects: Array, elapsed_ms: int) -> void:
	var active_ids: Dictionary = {}
	for raw_obj in objects:
		var obj: GameObject = raw_obj as GameObject
		if obj == null or not obj.is_valid:
			continue
		var oid: int = obj.get_instance_id()
		active_ids[oid] = true
		if not pool.has(oid):
			if catalog != null and not obj.template_name.is_empty():
				catalog.bind_game_object(obj, obj.template_name)
			var gv := GameObjectView.new()
			_entity_layer.add_child(gv)
			gv.bind(obj, catalog)
			pool[oid] = gv
		(pool[oid] as GameObjectView).sync_from_sim(elapsed_ms)

	for oid in pool.keys():
		if not active_ids.has(oid):
			var old_v: GameObjectView = pool[oid] as GameObjectView
			if old_v != null:
				old_v.queue_free()
			pool.erase(oid)


func sync_from_sim(elapsed_ms: int) -> void:
	if match_ctrl == null:
		return

	var shake: Vector2i = match_ctrl.game_stage.shake_offset
	_board_root.position = BOARD_OFFSET + Vector2(shake.x, shake.y)

	# Apply movable box pushes: re-key sprites and smoothly slide them into destination cells.
	var grid: TileGrid = match_ctrl.tile_grid
	var moved_boxes: Array[Dictionary] = match_ctrl.drain_box_move_events()
	for mv: Dictionary in moved_boxes:
		var from_c: Vector2i = mv["from"] as Vector2i
		var to_c: Vector2i = mv["to"] as Vector2i
		var oid: int = int(mv.get("obj_id", -1))
		var box_node: Node2D = null
		if _object_sprites.has(from_c):
			box_node = _object_sprites[from_c] as Node2D
			_object_sprites.erase(from_c)
		if box_node == null:
			box_node = _create_tile_visual(oid, to_c.x, to_c.y, Color(0.84, 0.56, 0.24))
			_entity_layer.add_child(box_node)
		box_node.z_index = to_c.y * TILE_PX + 39
		box_node.visible = true
		_object_sprites[to_c] = box_node

	# Hide destroyed boxes and snap static boxes to their cell anchors.
	var sliding_targets: Dictionary = {}
	for bp: Dictionary in match_ctrl.active_box_pushes:
		sliding_targets[bp["to"] as Vector2i] = bp

	for cell_pos in _object_sprites.keys():
		var cp: Vector2i = cell_pos as Vector2i
		var node: Node2D = _object_sprites[cp] as Node2D
		if node != null:
			var ttype: int = grid.get_tile_type(cp.x, cp.y)
			node.visible = (ttype != MapEnums.ETileType.TILE_GROUND)
			if node.visible:
				if ttype == MapEnums.ETileType.TILE_PASSABLE:
					var pt: GOTilePassable = match_ctrl.passable_tiles.get(cp, null) as GOTilePassable
					node.modulate.a = 0.42 if match_ctrl.should_fade_passable_at(cp.x, cp.y) else 1.0
					if pt != null and catalog != null and not pt.tile_name.is_empty() and node is Sprite2D:
						var pvis: Dictionary = catalog.get_frame_visual(pt.tile_name, pt.state, pt.anim_index)
						if not pvis.is_empty() and pvis.get("texture", null) != null:
							(node as Sprite2D).texture = pvis.get("texture", null) as Texture2D
							(node as Sprite2D).offset = pvis.get("offset", Vector2.ZERO) as Vector2
				elif ttype == MapEnums.ETileType.TILE_STATIC and node is Sprite2D and catalog != null:
					var lt_tile: GOTileStaticLucci = match_ctrl.lucci_tiles.get(cp, null) as GOTileStaticLucci
					if lt_tile != null and not lt_tile.template_name.is_empty():
						var lvis: Dictionary = catalog.get_frame_visual(lt_tile.template_name, lt_tile.state, lt_tile.anim_index)
						if not lvis.is_empty() and lvis.get("texture", null) != null:
							(node as Sprite2D).texture = lvis.get("texture", null) as Texture2D
							(node as Sprite2D).offset = lvis.get("offset", Vector2.ZERO) as Vector2
					else:
						var shz: Dictionary = match_ctrl.get_spike_visual_info(cp.x, cp.y, "pin_pillar")
						if not shz.is_empty():
							var pvis2: Dictionary = catalog.get_frame_visual(str(shz["tile_name"]), 0, int(shz["frame_idx"]))
							if not pvis2.is_empty() and pvis2.get("texture", null) != null:
								(node as Sprite2D).texture = pvis2.get("texture", null) as Texture2D
								(node as Sprite2D).offset = pvis2.get("offset", Vector2.ZERO) as Vector2

				if sliding_targets.has(cp):
					var bp_d: Dictionary = sliding_targets[cp] as Dictionary
					var f_c: Vector2i = bp_d["from"] as Vector2i
					var t_c: Vector2i = bp_d["to"] as Vector2i
					var total_t: float = maxf(float(int(bp_d.get("total_ticks", 5))), 1.0)
					var prog: float = clampf(1.0 - float(int(bp_d.get("ticks_left", 0))) / total_t, 0.0, 1.0)
					if node is Sprite2D:
						var fa: Vector2i = TileGrid.grid_to_pixel_anchor(f_c.x, f_c.y)
						var ta: Vector2i = TileGrid.grid_to_pixel_anchor(t_c.x, t_c.y)
						node.position = Vector2(fa.x, fa.y).lerp(Vector2(ta.x, ta.y), prog)
					else:
						node.position = Vector2(f_c.x * TILE_PX, f_c.y * TILE_PX).lerp(Vector2(t_c.x * TILE_PX, t_c.y * TILE_PX), prog)
				else:
					if node is Sprite2D:
						var anc: Vector2i = TileGrid.grid_to_pixel_anchor(cp.x, cp.y)
						node.position = Vector2(anc.x, anc.y)
					else:
						node.position = Vector2(cp.x * TILE_PX, cp.y * TILE_PX)

	# Animate PinGround spike floor sprites if present.
	if catalog != null:
		for hz: Dictionary in match_ctrl.spike_hazards:
			if str(hz.get("kind", "")) != "pin_ground":
				continue
			var hp := Vector2i(int(hz["col"]), int(hz["row"]))
			var gnode: Node2D = _ground_nodes.get(hp, null) as Node2D
			if gnode is Sprite2D:
				var gvis: Dictionary = catalog.get_frame_visual(str(hz["tile_name"]), 0, int(hz["frame_idx"]))
				if not gvis.is_empty() and gvis.get("texture", null) != null:
					(gnode as Sprite2D).texture = gvis.get("texture", null) as Texture2D
					(gnode as Sprite2D).offset = gvis.get("offset", Vector2.ZERO) as Vector2

	# Sync bombers (including live template rebinding for Zombie Z01 / IamBoss B01 transforms).
	for i in range(mini(match_ctrl.bombers.size(), _bomber_views.size())):
		var b_sim: GOBomber = match_ctrl.bombers[i]
		if catalog != null and not b_sim.template_name.is_empty():
			if str(_bomber_bound_templates.get(i, "")) != b_sim.template_name:
				catalog.bind_game_object(b_sim, b_sim.template_name)
				_bomber_bound_templates[i] = b_sim.template_name
		var b_view: GOBomberView = _bomber_views[i]
		b_view.is_ally_of_local_viewer = match_ctrl.is_slot_ally_of_local_viewer(i)
		b_view.sync_from_sim(elapsed_ms)

	# Sync animated trapped water/ice bubbles via GOBubble / GOIceBubble (hidden under opaque cover).
	var active_bub_slots: Dictionary = {}
	for slot_key in match_ctrl.bubbles.keys():
		var slot: int = int(slot_key)
		var bub: GOBubble = match_ctrl.bubbles[slot_key] as GOBubble
		if bub == null or not bub.is_valid:
			continue
		active_bub_slots[slot] = true
		if not _bubble_views.has(slot):
			if catalog != null and not bub.template_name.is_empty():
				catalog.bind_game_object(bub, bub.template_name)
			var bview := GameObjectView.new()
			_entity_layer.add_child(bview)
			bview.bind(bub, catalog)
			_bubble_views[slot] = bview
		var bub_v: GameObjectView = _bubble_views[slot] as GameObjectView
		bub_v.sync_from_sim(elapsed_ms)
		if match_ctrl.is_bomber_hidden_from_local_viewer(slot):
			bub_v.visible = false
	for slot in _bubble_views.keys():
		if not active_bub_slots.has(slot):
			var old_bv: GameObjectView = _bubble_views[slot] as GameObjectView
			if old_bv != null:
				old_bv.queue_free()
			_bubble_views.erase(slot)

	# Sync active bombs (respecting bush/tent cover visibility and stealth owner/ally visibility).
	var active_ids: Dictionary = {}
	for bomb: GOBomb in match_ctrl.bombs:
		if not bomb.is_valid:
			continue
		var bid: int = bomb.get_instance_id()
		active_ids[bid] = true
		if not _bomb_views.has(bid):
			if catalog != null and not bomb.template_name.is_empty():
				catalog.bind_game_object(bomb, bomb.template_name)
			var bview := GOBombView.new()
			_entity_layer.add_child(bview)
			bview.bind_bomb(bomb, catalog)
			_bomb_views[bid] = bview
		var bv_node: GOBombView = _bomb_views[bid] as GOBombView
		var hidden_in_cover: bool = match_ctrl.is_cell_hidden_from_local_viewer(bomb.grid_col, bomb.grid_row)
		bv_node.is_local_or_ally_viewer = match_ctrl.is_slot_ally_of_local_viewer(bomb.owner_slot)
		bv_node.tile_allows_bomb = not hidden_in_cover
		bv_node.tile_has_shadow_suppression = hidden_in_cover
		bv_node.sync_from_sim(elapsed_ms)

	for bid in _bomb_views.keys():
		if not active_ids.has(bid):
			var old_view: GOBombView = _bomb_views[bid] as GOBombView
			if old_view != null:
				old_view.queue_free()
			_bomb_views.erase(bid)

	# Sync animated flames, field pickup items, monsters, active darts/traps, mounted ships, and one-shot effects.
	_sync_object_view_pool(_flame_views, match_ctrl.flames, elapsed_ms)
	_sync_object_view_pool(_item_views, match_ctrl.field_item_objs, elapsed_ms)
	for it_dict: Dictionary in match_ctrl.field_items:
		var it_o: GOItem = it_dict.get("obj", null) as GOItem
		if it_o != null and _item_views.has(it_o.get_instance_id()):
			if it_o.state != -1 and match_ctrl.is_cell_hidden_from_local_viewer(int(it_dict["col"]), int(it_dict["row"])):
				(_item_views[it_o.get_instance_id()] as GameObjectView).visible = false
	_sync_object_view_pool(_fx_views, match_ctrl.active_effects, elapsed_ms)
	var dart_objs: Array = []
	for d_rec: Dictionary in match_ctrl.active_darts:
		var dobj: GODart = d_rec.get("obj", null) as GODart
		if dobj != null and dobj.is_valid:
			dart_objs.append(dobj)
	_sync_object_view_pool(_dart_views, dart_objs, elapsed_ms)
	var trap_objs: Array = []
	for t_rec: Dictionary in match_ctrl.active_traps:
		var tobj: GOObstacleTrap = t_rec.get("obj", null) as GOObstacleTrap
		if tobj != null and tobj.is_valid:
			trap_objs.append(tobj)
	_sync_object_view_pool(_trap_views, trap_objs, elapsed_ms)
	for t_rec2: Dictionary in match_ctrl.active_traps:
		var tobj2: GOObstacleTrap = t_rec2.get("obj", null) as GOObstacleTrap
		if tobj2 != null and _trap_views.has(tobj2.get_instance_id()):
			if match_ctrl.is_cell_hidden_from_local_viewer(int(t_rec2["col"]), int(t_rec2["row"])):
				(_trap_views[tobj2.get_instance_id()] as GameObjectView).visible = false
	var ship_objs: Array = []
	for b_s: GOBomber in match_ctrl.bombers:
		if not b_s.is_dead and b_s.is_mounted_ship and b_s.ship != null and b_s.ship.is_valid:
			ship_objs.append(b_s.ship)
	_sync_object_view_pool(_ship_views, ship_objs, elapsed_ms)
	for s_idx in range(match_ctrl.bombers.size()):
		var b_s2: GOBomber = match_ctrl.bombers[s_idx]
		if match_ctrl.is_bomber_hidden_from_local_viewer(s_idx) and b_s2.is_mounted_ship and b_s2.ship != null:
			var sv_h: GameObjectView = _ship_views.get(b_s2.ship.get_instance_id(), null) as GameObjectView
			if sv_h != null:
				sv_h.visible = false
	_sync_object_view_pool(_clone_views, match_ctrl.clone_bombers, elapsed_ms)
	for cb_s: GOCloneBomber in match_ctrl.clone_bombers:
		if cb_s == null or not cb_s.is_valid:
			continue
		var cv: GameObjectView = _clone_views.get(cb_s.get_instance_id(), null) as GameObjectView
		if cv != null:
			var ccell: Vector2i = cb_s.get_grid_cell()
			if match_ctrl.is_cell_hidden_from_local_viewer(ccell.x, ccell.y):
				cv.visible = false
			else:
				cv.modulate = Color(0.88, 0.96, 1.0, 0.78)
	if match_ctrl.monster_component.enabled:
		_sync_object_view_pool(_monster_views, match_ctrl.monster_component.monsters, elapsed_ms)
	elif not _monster_views.is_empty():
		_sync_object_view_pool(_monster_views, [], elapsed_ms)

	# Sync CharDeco followers attached across all visible slots (P1, P2, etc.).
	var all_decos: Array = []
	var deco_owner_slot: Dictionary = {}
	if not match_ctrl.avatar_decos_by_slot.is_empty():
		for slot_key in match_ctrl.avatar_decos_by_slot.keys():
			var s_idx: int = int(slot_key)
			if s_idx < 0 or s_idx >= match_ctrl.bombers.size():
				continue
			var dset: GOCharDecoratorSet = match_ctrl.avatar_decos_by_slot[slot_key] as GOCharDecoratorSet
			if dset == null or dset.decorators.is_empty():
				continue
			for dec: GOCharDecorator in dset.decorators:
				if dec != null and dec.is_valid:
					all_decos.append(dec)
					deco_owner_slot[dec.get_instance_id()] = s_idx
	elif match_ctrl.local_avatar_decos != null and not match_ctrl.local_avatar_decos.decorators.is_empty():
		for dec0: GOCharDecorator in match_ctrl.local_avatar_decos.decorators:
			if dec0 != null and dec0.is_valid:
				all_decos.append(dec0)
				deco_owner_slot[dec0.get_instance_id()] = 0

	if not all_decos.is_empty():
		_sync_object_view_pool(_deco_views, all_decos, elapsed_ms)
		for oid_key in deco_owner_slot.keys():
			var s_owner: int = int(deco_owner_slot[oid_key])
			var dv: GameObjectView = _deco_views.get(oid_key, null) as GameObjectView
			if dv == null:
				continue
			if match_ctrl.is_bomber_hidden_from_local_viewer(s_owner):
				dv.visible = false
			elif s_owner >= 0 and s_owner < match_ctrl.bombers.size() and match_ctrl.bombers[s_owner].ghost_flag:
				dv.modulate.a = 0.42
			else:
				dv.modulate.a = 1.0
	elif not _deco_views.is_empty():
		_sync_object_view_pool(_deco_views, [], elapsed_ms)

	# Sync equipped local pet.
	if match_ctrl.local_pet != null and match_ctrl.local_pet.is_valid:
		_ensure_pet_view()
		if _pet_view != null:
			_pet_view.sync_from_sim(elapsed_ms)
			var pcell: Vector2i = TileGrid.pixel_to_grid(match_ctrl.local_pet.pos_x + 20, match_ctrl.local_pet.pos_y - 19)
			if match_ctrl.is_cell_hidden_from_local_viewer(pcell.x, pcell.y):
				_pet_view.visible = false
	elif _pet_view != null:
		_pet_view.visible = false

	if _dynamic_overlay_drawer != null:
		_dynamic_overlay_drawer.queue_redraw()
	_sync_fx_layers()
	_sync_hud()


func _draw_dynamic_overlays() -> void:
	if match_ctrl == null or _dynamic_overlay_drawer == null:
		return

	# Special tiles visual indicators: Holes, Spikes (PinGround/PinTile/PinPillar), and Conveyors (Pass_*).
	for hpos: Vector2i in match_ctrl.hole_cells:
		var hc := Vector2(hpos.x * TILE_PX + 20, hpos.y * TILE_PX + 20)
		_dynamic_overlay_drawer.draw_circle(hc, 13.0, Color(0.06, 0.08, 0.14, 0.85))
		_dynamic_overlay_drawer.draw_arc(hc, 14.0, 0.0, TAU, 20, Color(0.45, 0.65, 0.92, 0.72), 2.0)

	for hz: Dictionary in match_ctrl.spike_hazards:
		var active_hz: bool = match_ctrl.is_spike_hazard_active(hz)
		var kind_hz: String = str(hz.get("kind", ""))
		var charge_warn: bool = (not active_hz) and int(hz.get("cycle_len", 1)) > 1 and int(hz.get("cycle_tick", 0)) >= maxi(int(hz.get("active_start", 0)) - 12, 0)
		if kind_hz == "pin_ground":
			if match_ctrl.tile_grid.get_tile_type(int(hz["col"]), int(hz["row"])) != MapEnums.ETileType.TILE_GROUND:
				continue
		if active_hz or charge_warn:
			var tcells: Array[Vector2i] = match_ctrl.get_spike_hazard_cells(hz)
			for tc: Vector2i in tcells:
				var rect_s := Rect2(Vector2(tc.x * TILE_PX + 4, tc.y * TILE_PX + 4), Vector2(TILE_PX - 8, TILE_PX - 8))
				var s_col: Color = Color(0.96, 0.24, 0.20, 0.62) if active_hz else Color(1.0, 0.72, 0.18, 0.40)
				_dynamic_overlay_drawer.draw_rect(rect_s, s_col, active_hz, 2.0)
				if active_hz:
					for sx_i in [10, 20, 30]:
						var base_y: float = float(tc.y * TILE_PX + 28)
						var bx: float = float(tc.x * TILE_PX + sx_i)
						_dynamic_overlay_drawer.draw_colored_polygon(PackedVector2Array([Vector2(bx - 4.0, base_y), Vector2(bx + 4.0, base_y), Vector2(bx, base_y - 16.0)]), Color(0.92, 0.95, 1.0, 0.95))

	for pt_k in match_ctrl.passable_tiles.keys():
		var pt_c: Vector2i = pt_k as Vector2i
		var pt_obj: GOTilePassable = match_ctrl.passable_tiles[pt_c] as GOTilePassable
		if pt_obj == null:
			continue
		if pt_obj.is_conveyor_pass and pt_obj.conveyor_dir >= 0:
			var pc := Vector2(pt_c.x * TILE_PX + 20, pt_c.y * TILE_PX + 20)
			var dvec: Vector2i = GOBomb.BOMB_DIR_DELTAS[pt_obj.conveyor_dir]
			var tip := pc + Vector2(dvec.x, dvec.y) * 11.0
			_dynamic_overlay_drawer.draw_line(pc - Vector2(dvec.x, dvec.y) * 9.0, tip, Color(0.88, 0.98, 1.0, 0.95), 3.0)
			_dynamic_overlay_drawer.draw_circle(tip, 3.5, Color(1.0, 0.92, 0.25, 0.95))
		elif pt_obj.has_opaque_cover and match_ctrl.should_fade_passable_at(pt_c.x, pt_c.y):
			var c_rect := Rect2(Vector2(pt_c.x * TILE_PX + 2, pt_c.y * TILE_PX + 2), Vector2(TILE_PX - 4, TILE_PX - 4))
			_dynamic_overlay_drawer.draw_rect(c_rect, Color(0.55, 0.96, 0.65, 0.65), false, 1.5)

	# Draw Gold Flag capture cell if Gold Flag mode is active.
	if match_ctrl.gold_flag_component.enabled:
		var fc: Vector2i = match_ctrl.gold_flag_component.flag_cell
		var f_center := Vector2(fc.x * TILE_PX + 20, fc.y * TILE_PX + 20)
		_dynamic_overlay_drawer.draw_circle(f_center, 16.0, Color(1.0, 0.84, 0.12, 0.85))
		_dynamic_overlay_drawer.draw_arc(f_center, 18.0, 0.0, TAU, 24, Color(1.0, 1.0, 0.7, 0.95), 2.0)

	# Fallback Lucci fountain pedestals (skipped once Tile17_Static/Lucci00 Sprite2D texture is loaded).
	for lt_k in match_ctrl.lucci_tiles.keys():
		var lt_c: Vector2i = lt_k as Vector2i
		var lt_obj: GOTileStaticLucci = match_ctrl.lucci_tiles[lt_c] as GOTileStaticLucci
		if lt_obj == null or (_object_sprites.get(lt_c, null) is Sprite2D):
			continue
		var lt_center := Vector2(lt_c.x * TILE_PX + 20, lt_c.y * TILE_PX + 20)
		var is_drop: bool = (lt_obj.state == 2)
		var ring_col: Color = Color(1.0, 0.96, 0.45, 0.95) if is_drop else Color(1.0, 0.84, 0.22, 0.78)
		_dynamic_overlay_drawer.draw_circle(lt_center, 13.0 if is_drop else 11.0, Color(0.18, 0.34, 0.62, 0.9))
		_dynamic_overlay_drawer.draw_arc(lt_center, 14.0 if is_drop else 11.5, 0.0, TAU, 20, ring_col, 2.2)
		_draw_coin_or_pocket_fallback(lt_center, AssetEnums.EItemCode.ITEM_COIN_GOLD, float(match_ctrl.sim_tick_index + lt_c.x) * 0.28, 1.0)

	# Fallback pickup item icons (skipped automatically once real PNG sprite is loaded, and hidden inside bush/tent cover).
	for it: Dictionary in match_ctrl.field_items:
		var it_obj: GOItem = it.get("obj", null) as GOItem
		if it_obj != null:
			var iv: GameObjectView = _item_views.get(it_obj.get_instance_id(), null) as GameObjectView
			if iv != null and iv.texture != null:
				continue
		var c: int = int(it["col"])
		var r: int = int(it["row"])
		if (it_obj == null or it_obj.state != -1) and match_ctrl.is_cell_hidden_from_local_viewer(c, r):
			continue
		var code: int = int(it["item_code"])
		var alpha_norm: float = (float(it_obj.alpha) / 255.0) if it_obj != null else 1.0
		var center_pt: Vector2
		var rect: Rect2
		if it_obj != null and it_obj.state == -1:
			var apos: Vector2i = it_obj.get_arc_draw_pos()
			center_pt = Vector2(apos.x + 20, apos.y - 19)
			rect = Rect2(Vector2(apos.x + 6, apos.y - TILE_PX + 7), Vector2(TILE_PX - 12, TILE_PX - 12))
		else:
			center_pt = Vector2(c * TILE_PX + 20, r * TILE_PX + 20)
			rect = Rect2(Vector2(c * TILE_PX + 6, r * TILE_PX + 6), Vector2(TILE_PX - 12, TILE_PX - 12))
		if _draw_coin_or_pocket_fallback(center_pt, code, float(match_ctrl.sim_tick_index + c * 3 + r * 5) * 0.34, alpha_norm):
			continue
		var f_col: Color = _item_color(code)
		f_col.a *= alpha_norm
		_dynamic_overlay_drawer.draw_rect(rect, f_col, true)
		_dynamic_overlay_drawer.draw_rect(rect, Color(1.0, 1.0, 1.0, 0.92 * alpha_norm), false, 2.0)

	# Fallback directional water streams (skipped automatically once Bomb/Fire00 or Bomb/SnowFire PNGs are loaded).
	var textured_flame_cells: Dictionary = {}
	for fl: GOFlame in match_ctrl.flames:
		if not fl.is_valid:
			continue
		var fv: GameObjectView = _flame_views.get(fl.get_instance_id(), null) as GameObjectView
		if fv != null and fv.texture != null:
			textured_flame_cells[Vector2i(fl.grid_col, fl.grid_row)] = true

	for bl: Dictionary in match_ctrl.blasts:
		var c: int = int(bl.get("col", 0))
		var r: int = int(bl.get("row", 0))
		if textured_flame_cells.has(Vector2i(c, r)):
			continue
		var dir: int = int(bl.get("dir", -1))
		var is_end: bool = bool(bl.get("is_end", false))
		var is_center: bool = bool(bl.get("is_center", false))
		var is_snow_bl: bool = bool(bl.get("is_snow", false))
		var deco_id: int = int(bl.get("bomb_deco_id", 0))
		var rem_t: int = int(bl.get("remaining_ticks", 1))
		var ratio: float = clampf(float(rem_t) / float(MatchController.BLAST_DURATION_TICKS), 0.15, 1.0)
		var pulse: float = 0.86 + 0.14 * sin(float(match_ctrl.sim_tick_index) * 1.15)
		var rim_col: Color = Color(0.06, 0.36, 0.86, 0.90 * ratio)
		var outer_col: Color = Color(0.18, 0.72, 1.0, 0.90 * ratio)
		var inner_col: Color = Color(0.88, 0.98, 1.0, 0.96 * ratio)
		if is_snow_bl:
			rim_col = Color(0.32, 0.68, 0.96, 0.92 * ratio)
			outer_col = Color(0.66, 0.92, 1.0, 0.92 * ratio)
			inner_col = Color(0.96, 0.99, 1.0, 0.98 * ratio)
		elif deco_id > 0:
			var bspec: Dictionary = CosmeticRegistry.get_spec_by_bomb_deco_id(deco_id)
			var bc1: Color = bspec.get("primary_color", outer_col) as Color
			var bc2: Color = bspec.get("secondary_color", inner_col) as Color
			rim_col = Color(bc1.r * 0.55, bc1.g * 0.55, bc1.b * 0.55, 0.92 * ratio)
			outer_col = Color(bc1.r, bc1.g, bc1.b, 0.90 * ratio)
			inner_col = Color(bc2.r, bc2.g, bc2.b, 0.96 * ratio)
		var ox: float = float(c * TILE_PX)
		var oy: float = float(r * TILE_PX)
		var cx: float = ox + 20.0
		var cy: float = oy + 20.0
		var beam_half: float = (13.0 * pulse) * (0.65 + 0.35 * ratio)
		var core_half: float = beam_half * 0.46
		if is_center or dir < 0:
			var rad_out: float = (18.5 * pulse) * (0.72 + 0.28 * ratio)
			_dynamic_overlay_drawer.draw_circle(Vector2(cx, cy), rad_out + 2.0, rim_col)
			_dynamic_overlay_drawer.draw_circle(Vector2(cx, cy), rad_out, outer_col)
			_dynamic_overlay_drawer.draw_rect(Rect2(Vector2(ox + 2.0, cy - beam_half), Vector2(TILE_PX - 4.0, beam_half * 2.0)), outer_col, true)
			_dynamic_overlay_drawer.draw_rect(Rect2(Vector2(cx - beam_half, oy + 2.0), Vector2(beam_half * 2.0, TILE_PX - 4.0)), outer_col, true)
			_dynamic_overlay_drawer.draw_circle(Vector2(cx, cy), rad_out * 0.54, inner_col)
		elif dir == GOBomb.DIR_LEFT or dir == GOBomb.DIR_RIGHT:
			if is_end:
				var tip_x: float = (ox + 10.0) if dir == GOBomb.DIR_LEFT else (ox + TILE_PX - 10.0)
				var base_x: float = (ox + TILE_PX) if dir == GOBomb.DIR_LEFT else ox
				var rx0: float = minf(tip_x, base_x)
				var rw: float = absf(base_x - tip_x)
				_dynamic_overlay_drawer.draw_rect(Rect2(Vector2(rx0, cy - beam_half - 1.5), Vector2(rw, (beam_half + 1.5) * 2.0)), rim_col, true)
				_dynamic_overlay_drawer.draw_circle(Vector2(tip_x, cy), beam_half + 1.5, rim_col)
				_dynamic_overlay_drawer.draw_rect(Rect2(Vector2(rx0, cy - beam_half), Vector2(rw, beam_half * 2.0)), outer_col, true)
				_dynamic_overlay_drawer.draw_circle(Vector2(tip_x, cy), beam_half, outer_col)
				_dynamic_overlay_drawer.draw_rect(Rect2(Vector2(rx0, cy - core_half), Vector2(rw, core_half * 2.0)), inner_col, true)
				_dynamic_overlay_drawer.draw_circle(Vector2(tip_x, cy), core_half, inner_col)
			else:
				_dynamic_overlay_drawer.draw_rect(Rect2(Vector2(ox, cy - beam_half - 1.5), Vector2(TILE_PX, (beam_half + 1.5) * 2.0)), rim_col, true)
				_dynamic_overlay_drawer.draw_rect(Rect2(Vector2(ox, cy - beam_half), Vector2(TILE_PX, beam_half * 2.0)), outer_col, true)
				_dynamic_overlay_drawer.draw_rect(Rect2(Vector2(ox, cy - core_half), Vector2(TILE_PX, core_half * 2.0)), inner_col, true)
		else:
			if is_end:
				var tip_y: float = (oy + 10.0) if dir == GOBomb.DIR_UP else (oy + TILE_PX - 10.0)
				var base_y: float = (oy + TILE_PX) if dir == GOBomb.DIR_UP else oy
				var ry0: float = minf(tip_y, base_y)
				var rh: float = absf(base_y - tip_y)
				_dynamic_overlay_drawer.draw_rect(Rect2(Vector2(cx - beam_half - 1.5, ry0), Vector2((beam_half + 1.5) * 2.0, rh)), rim_col, true)
				_dynamic_overlay_drawer.draw_circle(Vector2(cx, tip_y), beam_half + 1.5, rim_col)
				_dynamic_overlay_drawer.draw_rect(Rect2(Vector2(cx - beam_half, ry0), Vector2(beam_half * 2.0, rh)), outer_col, true)
				_dynamic_overlay_drawer.draw_circle(Vector2(cx, tip_y), beam_half, outer_col)
				_dynamic_overlay_drawer.draw_rect(Rect2(Vector2(cx - core_half, ry0), Vector2(core_half * 2.0, rh)), inner_col, true)
				_dynamic_overlay_drawer.draw_circle(Vector2(cx, tip_y), core_half, inner_col)
			else:
				_dynamic_overlay_drawer.draw_rect(Rect2(Vector2(cx - beam_half - 1.5, oy), Vector2((beam_half + 1.5) * 2.0, TILE_PX)), rim_col, true)
				_dynamic_overlay_drawer.draw_rect(Rect2(Vector2(cx - beam_half, oy), Vector2(beam_half * 2.0, TILE_PX)), outer_col, true)
				_dynamic_overlay_drawer.draw_rect(Rect2(Vector2(cx - core_half, oy), Vector2(core_half * 2.0, TILE_PX)), inner_col, true)

	# Scanner Radar overlay: highlight boxes hiding cell_item_map rewards when scanner_ticks > 0.
	if match_ctrl.scanner_ticks > 0:
		for cell_k in match_ctrl.cell_item_map.keys():
			var sc: Vector2i = cell_k as Vector2i
			var s_rect := Rect2(Vector2(sc.x * TILE_PX + 3, sc.y * TILE_PX + 3), Vector2(TILE_PX - 6, TILE_PX - 6))
			_dynamic_overlay_drawer.draw_rect(s_rect, Color(0.18, 0.96, 1.0, 0.85), false, 2.5)

	# Fallback deployable traps (BondGround, TrapGround, BananaGround, PushpinGround).
	for t_rec: Dictionary in match_ctrl.active_traps:
		var tobj: GOObstacleTrap = t_rec.get("obj", null) as GOObstacleTrap
		if tobj == null or not tobj.is_valid:
			continue
		var tc_x: int = int(t_rec.get("col", 0))
		var tc_y: int = int(t_rec.get("row", 0))
		if match_ctrl.is_cell_hidden_from_local_viewer(tc_x, tc_y):
			continue
		var tv: GameObjectView = _trap_views.get(tobj.get_instance_id(), null) as GameObjectView
		if tv != null and tv.texture != null:
			continue
		var t_center := Vector2(tc_x * TILE_PX + 20, tc_y * TILE_PX + 22)
		var sub: int = int(t_rec.get("subtype", ActiveItemMan.TRAP_CLAMP_LOCK))
		if tobj.destroying_ticks > 0 or bool(t_rec.get("destroying", false)):
			var blow_a: float = clampf(float(tobj.destroying_ticks) / 13.0, 0.25, 1.0)
			_dynamic_overlay_drawer.draw_circle(t_center, 14.0 * (1.2 - blow_a * 0.3), Color(1.0, 0.45, 0.16, 0.45 * blow_a))
			_dynamic_overlay_drawer.draw_arc(t_center, 15.0, 0.0, TAU, 16, Color(1.0, 0.88, 0.28, 0.95 * blow_a), 2.0)
			continue
		if sub == ActiveItemMan.TRAP_BOND_SLOW:
			_dynamic_overlay_drawer.draw_circle(t_center, 13.0, Color(0.72, 0.28, 0.92, 0.55))
			for wi in range(6):
				var wa: float = float(wi) * (TAU / 6.0)
				_dynamic_overlay_drawer.draw_line(t_center, t_center + Vector2(cos(wa), sin(wa)) * 13.5, Color(0.96, 0.84, 1.0, 0.9), 1.4)
			_dynamic_overlay_drawer.draw_arc(t_center, 12.0, 0.0, TAU, 16, Color(0.95, 0.78, 1.0, 0.85), 1.3)
		elif sub == ActiveItemMan.TRAP_BANANA_SLIP:
			_dynamic_overlay_drawer.draw_arc(t_center + Vector2(0.0, -2.0), 10.0, 0.2, PI - 0.2, 12, Color(0.98, 0.86, 0.14, 0.95), 5.0)
			_dynamic_overlay_drawer.draw_circle(t_center + Vector2(-8.0, 1.0), 2.5, Color(0.45, 0.28, 0.08, 0.95))
		elif sub == ActiveItemMan.TRAP_PUSHPIN_POP:
			_dynamic_overlay_drawer.draw_circle(t_center + Vector2(0.0, 3.0), 9.0, Color(0.84, 0.88, 0.94, 0.92))
			_dynamic_overlay_drawer.draw_circle(t_center + Vector2(0.0, -3.0), 5.0, Color(0.98, 0.36, 0.16, 0.95))
			_dynamic_overlay_drawer.draw_arc(t_center + Vector2(0.0, 3.0), 9.5, 0.0, TAU, 14, Color(0.32, 0.36, 0.42, 0.9), 1.3)
		else:
			_dynamic_overlay_drawer.draw_circle(t_center, 11.5, Color(0.86, 0.22, 0.26, 0.85))
			_dynamic_overlay_drawer.draw_arc(t_center, 12.5, 0.0, TAU, 16, Color(0.96, 0.96, 0.98, 0.9), 1.8)
			_dynamic_overlay_drawer.draw_line(t_center + Vector2(-8.0, 0.0), t_center + Vector2(8.0, 0.0), Color(0.25, 0.10, 0.12, 0.9), 2.0)

	# Fallback flying darts & javelins.
	for d_rec: Dictionary in match_ctrl.active_darts:
		var dobj: GODart = d_rec.get("obj", null) as GODart
		if dobj == null or not dobj.is_valid:
			continue
		var dv: GameObjectView = _dart_views.get(dobj.get_instance_id(), null) as GameObjectView
		if dv != null and dv.texture != null:
			continue
		var d_center := Vector2(dobj.pos_x + 20, dobj.pos_y - 19)
		var is_p: bool = bool(d_rec.get("pierce", false))
		_dynamic_overlay_drawer.draw_circle(d_center, 7.0 if is_p else 5.0, Color(1.0, 0.85, 0.20) if is_p else Color(1.0, 0.32, 0.28))
		_dynamic_overlay_drawer.draw_arc(d_center, 8.0 if is_p else 6.0, 0.0, TAU, 12, Color(1.0, 1.0, 1.0, 0.95), 1.5)

	# MotionBlur trails & floor effects (Rainbow, Stripe, 19 patterns, FloorEffect 101/102) behind visible bombers.
	for i in range(mini(match_ctrl.bombers.size(), _bomber_views.size())):
		var b_mb: GOBomber = match_ctrl.bombers[i]
		if b_mb.is_dead or match_ctrl.is_bomber_hidden_from_local_viewer(i):
			continue
		_draw_motion_blur_for_bomber(b_mb)

	# Fallback visual markers + mount/buff/special-mode role rings for bombers (hidden if cover/enemy-ghost).
	for i in range(mini(match_ctrl.bombers.size(), _bomber_views.size())):
		var b: GOBomber = match_ctrl.bombers[i]
		if b.is_dead or match_ctrl.is_bomber_hidden_from_local_viewer(i):
			continue
		var jump_z: float = float(b.get_jump_z_offset())
		if jump_z > 0.0:
			var shadow_r: float = clampf(12.0 - jump_z * 0.08, 6.0, 12.0)
			_dynamic_overlay_drawer.draw_circle(Vector2(b.pos_x + 20, b.pos_y - 4), shadow_r, Color(0.0, 0.0, 0.0, 0.28))
		var center := Vector2(b.pos_x + 20, b.pos_y - 19 - jump_z)
		if b.is_mounted_ship and b.ship != null and b.ship.is_valid:
			var sv: GameObjectView = _ship_views.get(b.ship.get_instance_id(), null) as GameObjectView
			if sv == null or sv.texture == null:
				_dynamic_overlay_drawer.draw_circle(center + Vector2(0.0, 7.0), 17.0, Color(0.22, 0.68, 0.88, 0.65))
				_dynamic_overlay_drawer.draw_arc(center + Vector2(0.0, 7.0), 18.0, 0.0, TAU, 20, Color(0.95, 0.98, 1.0, 0.9), 2.0)
		var bv: GOBomberView = _bomber_views[i]
		if bv.texture == null:
			var ghost_a: float = 0.42 if b.ghost_flag else 1.0
			var col: Color = CAOrigUI.get_char_accent_color(b.char_id)
			col.a *= ghost_a
			_dynamic_overlay_drawer.draw_circle(center, 15.0, col)
			_dynamic_overlay_drawer.draw_circle(center + Vector2(0.0, 2.0), 10.5, Color(1.0, 0.90, 0.78, ghost_a))
			_dynamic_overlay_drawer.draw_arc(center, 15.5, 0.0, TAU, 20, Color(1.0, 1.0, 1.0, 0.95 * ghost_a) if i == 0 else Color(0.08, 0.22, 0.48, 0.9 * ghost_a), 2.0)
		if i < match_ctrl.bomber_stats.size() and int(match_ctrl.bomber_stats[i].get("ginseng_ticks", 0)) > 0:
			_dynamic_overlay_drawer.draw_arc(center, 22.0, 0.0, TAU, 24, Color(1.0, 0.88, 0.18, 0.95), 3.0)
		if int(b.buff_timers.get("superman", 0)) > 0:
			_dynamic_overlay_drawer.draw_arc(center, 23.0, 0.0, TAU, 24, Color(1.0, 0.84, 0.18, 0.95), 3.0)
		if int(b.buff_timers.get("superstar", 0)) > 0:
			var ss_phase: float = float(b.anim_tick) * 0.25
			_dynamic_overlay_drawer.draw_arc(center, 24.5, 0.0, TAU, 24, Color(1.0, 0.95, 0.42, 0.94), 2.5)
			_draw_blur_glyph("bigstar", center + Vector2(0.0, -24.0 + sin(ss_phase) * 2.5), 6.5, Color(1.0, 0.88, 0.16, 0.95), Color(1.0, 1.0, 0.85, 0.95), ss_phase)
		if int(b.buff_timers.get("red_devil", 0)) > 0:
			_dynamic_overlay_drawer.draw_arc(center, 21.0, 0.0, TAU, 24, Color(0.98, 0.22, 0.20, 0.92), 2.5)
		if int(b.buff_timers.get("shield", 0)) > 0 or int(b.buff_timers.get("team_shield", 0)) > 0:
			_dynamic_overlay_drawer.draw_arc(center, 20.0, 0.0, TAU, 24, Color(0.32, 0.96, 0.62, 0.92), 2.5)
		if i < match_ctrl.bomber_stats.size() and int(match_ctrl.bomber_stats[i].get("fast_cast_ticks", 0)) > 0:
			var fc_phase: float = float(b.anim_tick) * 0.22
			for seg in range(4):
				var a0: float = fc_phase + float(seg) * (TAU * 0.25)
				_dynamic_overlay_drawer.draw_arc(center, 22.5, a0, a0 + 0.85, 6, Color(0.18, 0.96, 1.0, 0.92), 2.2)
		if b.speed_boost_active or int(b.buff_timers.get("speed_boost", 0)) > 0:
			var sb_phase: float = sin(float(b.anim_tick) * 0.35) * 2.0
			_dynamic_overlay_drawer.draw_arc(center, 20.5 + sb_phase * 0.4, -0.5, 0.5, 6, Color(1.0, 0.64, 0.16, 0.92), 2.5)
			_dynamic_overlay_drawer.draw_arc(center, 20.5 + sb_phase * 0.4, PI - 0.5, PI + 0.5, 6, Color(0.24, 0.94, 1.0, 0.92), 2.5)
		if int(b.buff_timers.get("moonwalk", 0)) > 0:
			_dynamic_overlay_drawer.draw_arc(center, 17.5, 0.0, TAU, 18, Color(0.98, 0.38, 0.84, 0.94), 2.2)
		if int(b.buff_timers.get("no_bomb_curse", 0)) > 0 or int(b.buff_timers.get("min_power_curse", 0)) > 0:
			_dynamic_overlay_drawer.draw_arc(center, 19.5, 0.0, TAU, 18, Color(0.76, 0.72, 0.56, 0.92), 2.2)
			var skull_pos := center + Vector2(13.0, -18.0)
			_dynamic_overlay_drawer.draw_circle(skull_pos, 4.5, Color(0.22, 0.20, 0.24, 0.92))
			_dynamic_overlay_drawer.draw_line(skull_pos + Vector2(-2.5, -2.5), skull_pos + Vector2(2.5, 2.5), Color(1.0, 0.35, 0.25, 0.95), 1.5)
			_dynamic_overlay_drawer.draw_line(skull_pos + Vector2(-2.5, 2.5), skull_pos + Vector2(2.5, -2.5), Color(1.0, 0.35, 0.25, 0.95), 1.5)
		if i < match_ctrl.bomber_stats.size() and (int(match_ctrl.bomber_stats[i].get("oxygen_ticks", 0)) > 0 or bool(match_ctrl.bomber_stats[i].get("trap_oxygen_bonus", false))):
			_dynamic_overlay_drawer.draw_arc(center, 23.5, 0.0, TAU, 24, Color(0.45, 0.88, 1.0, 0.75), 1.8)
			var o2_pos := center + Vector2(-15.0, -16.0 + sin(float(b.anim_tick) * 0.18) * 2.0)
			_dynamic_overlay_drawer.draw_circle(o2_pos, 4.0, Color(0.32, 0.84, 1.0, 0.82))
			_dynamic_overlay_drawer.draw_arc(o2_pos, 4.0, 0.0, TAU, 10, Color(1.0, 1.0, 1.0, 0.9), 1.0)
		if b.black_devil_ticks > 0:
			_dynamic_overlay_drawer.draw_arc(center, 18.5, 0.0, TAU, 20, Color(0.66, 0.20, 0.96, 0.95), 2.8)
		elif b.is_reverse_control_curse():
			_dynamic_overlay_drawer.draw_arc(center, 18.5, 0.0, TAU, 20, Color(0.24, 0.92, 0.36, 0.95), 2.5)
		elif b.slow_curse_active:
			_dynamic_overlay_drawer.draw_arc(center, 18.0, 0.0, TAU, 18, Color(0.76, 0.30, 0.98, 0.92), 2.5)
		if match_ctrl.zombie_component.enabled and match_ctrl.zombie_component.is_zombie(i):
			_dynamic_overlay_drawer.draw_arc(center, 19.0, 0.0, TAU, 24, Color(0.25, 0.95, 0.28, 0.95), 3.0)
		elif match_ctrl.iam_boss_component.enabled and match_ctrl.iam_boss_component.boss_slot == i:
			_dynamic_overlay_drawer.draw_arc(center, 21.0, 0.0, TAU, 24, Color(0.92, 0.20, 0.95, 0.95), 3.5)
		elif match_ctrl.captain_component.enabled and (match_ctrl.captain_component.red_captain_slot == i or match_ctrl.captain_component.blue_captain_slot == i):
			_dynamic_overlay_drawer.draw_arc(center, 19.0, 0.0, TAU, 24, Color(1.0, 0.86, 0.15, 0.95), 3.0)
		var bub_view: GameObjectView = _bubble_views.get(i, null) as GameObjectView
		if b.is_trapped and (bub_view == null or bub_view.texture == null):
			_dynamic_overlay_drawer.draw_circle(center, 20.0, Color(0.35, 0.82, 1.0, 0.55))
			_dynamic_overlay_drawer.draw_arc(center, 20.0, 0.0, TAU, 24, Color(0.88, 0.97, 1.0, 0.92), 2.0)

		# Overhead 1P / 2P badge in local 2-player mode so both players track their character effortlessly.
		if match_ctrl.is_two_player_match() and (i == 0 or i == 1):
			var tag_pos := Vector2(center.x - 13.0, center.y - 36.0)
			var tag_bg: Color = Color(0.92, 0.24, 0.16, 0.92) if i == 0 else Color(0.12, 0.48, 0.94, 0.92)
			var tag_brd: Color = Color(1.0, 0.92, 0.30, 0.98) if i == 0 else Color(0.70, 0.94, 1.0, 0.98)
			var tag_rect := Rect2(tag_pos, Vector2(26.0, 14.0))
			_dynamic_overlay_drawer.draw_rect(tag_rect, tag_bg, true)
			_dynamic_overlay_drawer.draw_rect(tag_rect, tag_brd, false, 1.5)
			var fnt: Font = ThemeDB.fallback_font
			if fnt != null:
				_dynamic_overlay_drawer.draw_string(
					fnt,
					Vector2(tag_pos.x + 5.0, tag_pos.y + 11.0),
					"1P" if i == 0 else "2P",
					HORIZONTAL_ALIGNMENT_LEFT,
					-1,
					10,
					Color(1.0, 1.0, 1.0)
				)

	# CloneBomber decoys: fallback silhouette + cyan mirage ring when sprite PNG is unavailable.
	for cb_d: GOCloneBomber in match_ctrl.clone_bombers:
		if cb_d == null or not cb_d.is_valid:
			continue
		var ccell_d: Vector2i = cb_d.get_grid_cell()
		if match_ctrl.is_cell_hidden_from_local_viewer(ccell_d.x, ccell_d.y):
			continue
		var c_center := Vector2(cb_d.pos_x + 20, cb_d.pos_y - 19)
		var cv_d: GameObjectView = _clone_views.get(cb_d.get_instance_id(), null) as GameObjectView
		if cv_d == null or cv_d.texture == null:
			var c_col: Color = CAOrigUI.get_char_accent_color(cb_d.char_id)
			c_col.a = 0.72
			_dynamic_overlay_drawer.draw_circle(c_center, 14.5, c_col)
			_dynamic_overlay_drawer.draw_circle(c_center + Vector2(0.0, 2.0), 10.0, Color(0.92, 0.96, 1.0, 0.72))
		_dynamic_overlay_drawer.draw_arc(c_center, 17.0, 0.0, TAU, 18, Color(0.35, 0.92, 1.0, 0.78), 2.0)

	# Fallback local pet circle (skipped once Pet/Pet_001 PNGs are loaded) + rescue flash.
	if match_ctrl.local_pet != null and match_ctrl.local_pet.is_valid and (_pet_view == null or _pet_view.texture == null):
		var pet_cell: Vector2i = TileGrid.pixel_to_grid(match_ctrl.local_pet.pos_x + 20, match_ctrl.local_pet.pos_y - 19)
		if not match_ctrl.is_cell_hidden_from_local_viewer(pet_cell.x, pet_cell.y):
			var pet_center := Vector2(match_ctrl.local_pet.pos_x + 20, match_ctrl.local_pet.pos_y - 14)
			_dynamic_overlay_drawer.draw_circle(pet_center, 9.0, Color(1.0, 0.82, 0.28, 0.95))
			_dynamic_overlay_drawer.draw_arc(pet_center, 10.0, 0.0, TAU, 16, Color(1.0, 1.0, 1.0, 0.9), 1.5)
	if match_ctrl.local_pet_save_fx.is_valid:
		var pfx := Vector2(match_ctrl.local_pet_save_fx.pos_x + 20, match_ctrl.local_pet_save_fx.pos_y - 19)
		_dynamic_overlay_drawer.draw_arc(pfx, 26.0, 0.0, TAU, 24, Color(1.0, 0.92, 0.35, 0.95), 3.0)

	for bomb: GOBomb in match_ctrl.bombs:
		if not bomb.is_valid:
			continue
		if match_ctrl.is_cell_hidden_from_local_viewer(bomb.grid_col, bomb.grid_row):
			continue
		var render_y: int = bomb.compute_throw_render_y() if bomb.is_thrown_arc != 0 else (bomb.pos_y + bomb.throw_z_offset)
		var lift_px: float = maxf(0.0, float(bomb.pos_y - render_y))
		var center := Vector2(bomb.pos_x + 20, render_y - 19)
		var bid: int = bomb.get_instance_id()
		var bv: GOBombView = _bomb_views.get(bid, null) as GOBombView
		if lift_px > 0.0 and (bv == null or bv.texture == null):
			_dynamic_overlay_drawer.draw_circle(Vector2(bomb.pos_x + 20, bomb.pos_y - 6), clampf(11.0 - lift_px * 0.06, 5.0, 11.0), Color(0.0, 0.0, 0.0, 0.28))
		var bomb_alpha: float = clampf(float(bomb.get_draw_alpha(match_ctrl.is_slot_ally_of_local_viewer(bomb.owner_slot))) / 255.0, 0.0, 1.0)
		if bv == null or bv.texture == null:
			var bcol: Color = Color(0.95, 0.25, 0.20, bomb_alpha) if (bomb.bomb_flags & GOBomb.FLAG_REMOTE) != 0 else (
				Color(0.92, 0.58, 0.14, bomb_alpha) if (bomb.bomb_flags & GOBomb.FLAG_EXTRA_32) != 0 else (
					Color(0.18, 0.52, 0.96, bomb_alpha) if (bomb.bomb_flags & GOBomb.FLAG_STEALTH) != 0 else (
						Color(0.68, 0.90, 1.0, bomb_alpha) if bomb.snow_flag != 0 else Color(0.12, 0.56, 0.98, bomb_alpha)
					)
				)
			)
			_dynamic_overlay_drawer.draw_circle(center, 14.0, bcol)
			_dynamic_overlay_drawer.draw_circle(center + Vector2(-4.0, -5.0), 4.0, Color(0.82, 0.96, 1.0, 0.9 * bomb_alpha))
			_dynamic_overlay_drawer.draw_arc(center, 14.0, 0.0, TAU, 20, Color(0.05, 0.25, 0.62, bomb_alpha), 2.0)
		elif (bomb.bomb_flags & GOBomb.FLAG_REMOTE) != 0:
			_dynamic_overlay_drawer.draw_arc(center, 16.0, 0.0, TAU, 18, Color(1.0, 0.30, 0.24, 0.92 * bomb_alpha), 2.0)
		elif (bomb.bomb_flags & GOBomb.FLAG_EXTRA_32) != 0:
			_dynamic_overlay_drawer.draw_arc(center, 16.0, 0.0, TAU, 18, Color(1.0, 0.72, 0.18, 0.92 * bomb_alpha), 2.0)

	# Draw fallback PvE monsters (circle skipped when real monster sprite PNG is loaded) + freeze ring + HP bar + stones.
	if match_ctrl.monster_component.enabled:
		for mon: GONpcObject in match_ctrl.monster_component.monsters:
			if mon == null or not mon.is_valid or mon.hp <= 0:
				continue
			var m_center := Vector2(mon.pos_x + 20, mon.pos_y - 19)
			var m_rad: float = 22.0 if mon.is_boss else 14.0
			var mv: GameObjectView = _monster_views.get(mon.get_instance_id(), null) as GameObjectView
			if mv == null or mv.texture == null:
				var m_col: Color = Color(0.85, 0.18, 0.72) if mon.is_boss else Color(0.95, 0.48, 0.14)
				_dynamic_overlay_drawer.draw_circle(m_center, m_rad, m_col)
				_dynamic_overlay_drawer.draw_arc(m_center, m_rad, 0.0, TAU, 20, Color(1.0, 0.95, 0.8, 0.9), 2.0)
			if match_ctrl.monster_stop_ticks > 0:
				_dynamic_overlay_drawer.draw_arc(m_center, m_rad + 4.5, 0.0, TAU, 20, Color(0.42, 0.92, 1.0, 0.92), 2.5)
				for fi in range(4):
					var fang: float = float(fi) * (TAU * 0.25)
					var fp := m_center + Vector2(cos(fang), sin(fang)) * (m_rad + 5.0)
					_dynamic_overlay_drawer.draw_circle(fp, 2.5, Color(0.88, 0.98, 1.0, 0.95))
			if mon.max_hp > 1:
				var hp_ratio: float = clampf(float(mon.hp) / float(mon.max_hp), 0.0, 1.0)
				_dynamic_overlay_drawer.draw_rect(Rect2(m_center + Vector2(-18.0, -m_rad - 8.0), Vector2(36.0, 5.0)), Color(0.15, 0.15, 0.15, 0.9), true)
				_dynamic_overlay_drawer.draw_rect(Rect2(m_center + Vector2(-18.0, -m_rad - 8.0), Vector2(36.0 * hp_ratio, 5.0)), Color(0.95, 0.22, 0.22, 0.95), true)
		for st: GOGolemStone in match_ctrl.monster_component.golem_stones:
			if st != null and st.is_valid:
				_dynamic_overlay_drawer.draw_circle(Vector2(st.pos_x + 20, st.pos_y - 19), 9.0, Color(0.55, 0.45, 0.35, 0.95))

	# Procedural fallback rendering for active GOSimpleShowEffect instances when PNG sprites are unavailable.
	for fx: GOSimpleShowEffect in match_ctrl.active_effects:
		if fx == null or not fx.is_valid:
			continue
		var fv: GameObjectView = _fx_views.get(fx.get_instance_id(), null) as GameObjectView
		if fv != null and fv.texture != null:
			continue
		_draw_simple_fx_fallback(fx)

	# Rising coin + "+Lucci" feedback from GOMovingLucciEffect when picking up coins/bags.
	var lucci_font: Font = ThemeDB.fallback_font
	for mlfx: GOMovingLucciEffect in match_ctrl.moving_lucci_effects:
		if mlfx == null or not mlfx.is_valid:
			continue
		var prog_m: float = clampf(float(mlfx.elapsed_ticks) / float(maxi(mlfx.duration_ticks, 1)), 0.0, 1.0)
		var alpha_m: float = clampf(1.0 - maxf(prog_m - 0.55, 0.0) / 0.45, 0.0, 1.0)
		var m_center := Vector2(mlfx.pos_x + 20, mlfx.pos_y - 26)
		_draw_coin_or_pocket_fallback(m_center - Vector2(14.0, 0.0), AssetEnums.EItemCode.ITEM_COIN_GOLD, float(mlfx.elapsed_ticks) * 0.5, alpha_m)
		if lucci_font != null and mlfx.lucci_amount > 0:
			var label_txt: String = "+%d" % mlfx.lucci_amount
			var txt_pos := m_center + Vector2(-4.0, 5.0)
			_dynamic_overlay_drawer.draw_string(lucci_font, txt_pos + Vector2(1.0, 1.0), label_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.08, 0.05, 0.02, 0.9 * alpha_m))
			_dynamic_overlay_drawer.draw_string(lucci_font, txt_pos, label_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1.0, 0.92, 0.24, alpha_m))


func _draw_coin_or_pocket_fallback(center: Vector2, code: int, phase: float, alpha_norm: float) -> bool:
	if _dynamic_overlay_drawer == null:
		return false
	var is_coin: bool = false
	var is_pocket: bool = false
	var fill_col := Color(1.0, 0.84, 0.18, alpha_norm)
	var rim_col := Color(0.86, 0.56, 0.06, alpha_norm)
	var glint_col := Color(1.0, 0.98, 0.72, alpha_norm)
	var badge_char: String = "$"

	match code:
		AssetEnums.EItemCode.ITEM_COIN_BRONZE, AssetEnums.EItemCode.ITEM_COIN_BRONZE_TreasureBronze:
			is_coin = true
			fill_col = Color(0.86, 0.48, 0.20, alpha_norm)
			rim_col = Color(0.54, 0.24, 0.06, alpha_norm)
			glint_col = Color(1.0, 0.78, 0.50, alpha_norm)
		AssetEnums.EItemCode.ITEM_COIN_SILVER, AssetEnums.EItemCode.ITEM_COIN_SILVER_TreasureSilver:
			is_coin = true
			fill_col = Color(0.82, 0.88, 0.95, alpha_norm)
			rim_col = Color(0.42, 0.50, 0.62, alpha_norm)
			glint_col = Color(1.0, 1.0, 1.0, alpha_norm)
		AssetEnums.EItemCode.ITEM_COIN_GOLD, AssetEnums.EItemCode.ITEM_COIN_GOLD_TreasureGold:
			is_coin = true
			fill_col = Color(1.0, 0.84, 0.16, alpha_norm)
			rim_col = Color(0.76, 0.48, 0.04, alpha_norm)
			glint_col = Color(1.0, 0.98, 0.68, alpha_norm)
		AssetEnums.EItemCode.ITEM_COIN_POCKET_BRONZE, AssetEnums.EItemCode.ITEM_COIN_POCKET_BRONZE_TreasurePocketBronze:
			is_pocket = true
			fill_col = Color(0.82, 0.44, 0.18, alpha_norm)
			rim_col = Color(0.46, 0.20, 0.05, alpha_norm)
			glint_col = Color(1.0, 0.78, 0.42, alpha_norm)
		AssetEnums.EItemCode.ITEM_COIN_POCKET_SILVER, AssetEnums.EItemCode.ITEM_COIN_POCKET_SILVER_TreasurePocketSilver:
			is_pocket = true
			fill_col = Color(0.76, 0.84, 0.94, alpha_norm)
			rim_col = Color(0.36, 0.46, 0.60, alpha_norm)
			glint_col = Color(0.96, 0.99, 1.0, alpha_norm)
		AssetEnums.EItemCode.ITEM_COIN_POCKET_GOLD, AssetEnums.EItemCode.ITEM_COIN_POCKET_GOLD_EX, AssetEnums.EItemCode.ITEM_COIN_POCKET_GOLD_XMAS, AssetEnums.EItemCode.ITEM_COIN_POCKET_GOLD_TreasurePocketGold, AssetEnums.EItemCode.ITEM_COIN_POCKET_GOLD_SPECIAL, AssetEnums.EItemCode.ITEM_COIN_POCKET_GOLD_SPECIAL_LucciPocketSpecial, AssetEnums.EItemCode.ITEM_COIN_POCKET_RANDOM:
			is_pocket = true
			fill_col = Color(0.98, 0.78, 0.14, alpha_norm)
			rim_col = Color(0.68, 0.40, 0.04, alpha_norm)
			glint_col = Color(1.0, 0.96, 0.62, alpha_norm)
			badge_char = "?" if code == AssetEnums.EItemCode.ITEM_COIN_POCKET_RANDOM else "$"
		AssetEnums.EItemCode.ITEM_COIN_SNOW_RANDOM:
			is_pocket = true
			fill_col = Color(0.46, 0.84, 1.0, alpha_norm)
			rim_col = Color(0.16, 0.48, 0.78, alpha_norm)
			glint_col = Color(0.94, 0.99, 1.0, alpha_norm)
			badge_char = "?"
		AssetEnums.EItemCode.ITEM_CAPOINT_POCKET:
			is_pocket = true
			fill_col = Color(0.96, 0.42, 0.56, alpha_norm)
			rim_col = Color(0.58, 0.14, 0.28, alpha_norm)
			glint_col = Color(1.0, 0.88, 0.50, alpha_norm)
			badge_char = "C"

	if is_coin:
		var bob: float = sin(phase * 0.7) * 2.0
		var cpos := center + Vector2(0.0, bob)
		var spin_x: float = maxf(absf(cos(phase)) * 10.5, 3.2)
		var ry: float = 11.0
		var outer := PackedVector2Array()
		var inner := PackedVector2Array()
		for si in range(14):
			var ang: float = float(si) * (TAU / 14.0)
			outer.append(cpos + Vector2(cos(ang) * spin_x, sin(ang) * ry))
			inner.append(cpos + Vector2(cos(ang) * maxf(spin_x - 2.4, 1.6), sin(ang) * (ry - 2.6)))
		_dynamic_overlay_drawer.draw_colored_polygon(outer, rim_col)
		_dynamic_overlay_drawer.draw_colored_polygon(inner, fill_col)
		_dynamic_overlay_drawer.draw_line(cpos + Vector2(0.0, -4.5), cpos + Vector2(0.0, 4.5), glint_col, 2.0)
		return true

	if is_pocket:
		var bob_p: float = sin(phase * 0.55) * 1.5
		var ppos := center + Vector2(0.0, bob_p)
		# Money-bag silhouette: flared top, tied ribbon neck, rounded bottom pouch.
		var bag_pts := PackedVector2Array([
			ppos + Vector2(-6.0, -12.0),
			ppos + Vector2(0.0, -9.5),
			ppos + Vector2(6.0, -12.0),
			ppos + Vector2(3.8, -5.5),
			ppos + Vector2(11.5, 2.5),
			ppos + Vector2(10.0, 11.0),
			ppos + Vector2(0.0, 13.0),
			ppos + Vector2(-10.0, 11.0),
			ppos + Vector2(-11.5, 2.5),
			ppos + Vector2(-3.8, -5.5),
		])
		_dynamic_overlay_drawer.draw_colored_polygon(bag_pts, fill_col)
		var bag_outline := bag_pts.duplicate()
		bag_outline.append(bag_pts[0])
		_dynamic_overlay_drawer.draw_polyline(bag_outline, rim_col, 1.8)
		# Drawstring tie at the neck.
		_dynamic_overlay_drawer.draw_line(ppos + Vector2(-4.5, -5.5), ppos + Vector2(4.5, -5.5), Color(0.95, 0.24, 0.18, alpha_norm), 2.4)
		var fnt: Font = ThemeDB.fallback_font
		if fnt != null:
			_dynamic_overlay_drawer.draw_string(fnt, ppos + Vector2(-3.5, 7.5), badge_char, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, glint_col)
		return true

	return false


static func _item_color(code: int) -> Color:
	match code:
		AssetEnums.EItemCode.ITEM_BOMB:
			return Color(0.20, 0.52, 0.98)
		AssetEnums.EItemCode.ITEM_FIRE:
			return Color(0.15, 0.85, 0.95)
		AssetEnums.EItemCode.ITEM_MAX_POWER:
			return Color(0.08, 0.64, 0.98)
		AssetEnums.EItemCode.ITEM_ROLLER, AssetEnums.EItemCode.ITEM_SKATE, AssetEnums.EItemCode.ITEM_SHOE:
			return Color(0.98, 0.78, 0.18)
		AssetEnums.EItemCode.ITEM_PUNCH:
			return Color(0.98, 0.48, 0.14)
		AssetEnums.EItemCode.ITEM_RED_DEVIL:
			return Color(0.96, 0.18, 0.18)
		AssetEnums.EItemCode.ITEM_GREEN_DEVIL:
			return Color(0.22, 0.88, 0.34)
		AssetEnums.EItemCode.ITEM_BLACK_DEVIL:
			return Color(0.58, 0.18, 0.88)
		AssetEnums.EItemCode.ITEM_SKELETON0, AssetEnums.EItemCode.ITEM_SKELETON1:
			return Color(0.68, 0.68, 0.72)
		AssetEnums.EItemCode.ITEM_HOLLOW, AssetEnums.EItemCode.ITEM_MASK:
			return Color(0.70, 0.86, 0.98)
		AssetEnums.EItemCode.ITEM_SUPER_MAN, AssetEnums.EItemCode.ITEM_SUPER_STAR:
			return Color(1.0, 0.86, 0.20)
		AssetEnums.EItemCode.ITEM_CLONE_BOMBER:
			return Color(0.32, 0.88, 0.98)
		AssetEnums.EItemCode.ITEM_NIDDLE:
			return Color(0.95, 0.30, 0.45)
		AssetEnums.EItemCode.ITEM_SHIELD:
			return Color(0.38, 0.92, 0.48)
		AssetEnums.EItemCode.ITEM_COIN_BRONZE, AssetEnums.EItemCode.ITEM_COIN_BRONZE_TreasureBronze, AssetEnums.EItemCode.ITEM_COIN_POCKET_BRONZE, AssetEnums.EItemCode.ITEM_COIN_POCKET_BRONZE_TreasurePocketBronze:
			return Color(0.84, 0.48, 0.20)
		AssetEnums.EItemCode.ITEM_COIN_SILVER, AssetEnums.EItemCode.ITEM_COIN_SILVER_TreasureSilver, AssetEnums.EItemCode.ITEM_COIN_POCKET_SILVER, AssetEnums.EItemCode.ITEM_COIN_POCKET_SILVER_TreasurePocketSilver:
			return Color(0.80, 0.86, 0.94)
		AssetEnums.EItemCode.ITEM_COIN_GOLD, AssetEnums.EItemCode.ITEM_COIN_GOLD_TreasureGold, AssetEnums.EItemCode.ITEM_COIN_POCKET_GOLD, AssetEnums.EItemCode.ITEM_COIN_POCKET_GOLD_EX, AssetEnums.EItemCode.ITEM_COIN_POCKET_GOLD_XMAS, AssetEnums.EItemCode.ITEM_COIN_POCKET_GOLD_TreasurePocketGold, AssetEnums.EItemCode.ITEM_COIN_POCKET_GOLD_SPECIAL, AssetEnums.EItemCode.ITEM_COIN_POCKET_GOLD_SPECIAL_LucciPocketSpecial, AssetEnums.EItemCode.ITEM_COIN_POCKET_RANDOM:
			return Color(1.0, 0.84, 0.16)
		AssetEnums.EItemCode.ITEM_COIN_SNOW_RANDOM:
			return Color(0.48, 0.86, 1.0)
		AssetEnums.EItemCode.ITEM_CAPOINT_POCKET:
			return Color(0.96, 0.42, 0.56)
		_:
			return Color(0.86, 0.42, 0.95)


static func mode_name(mode_id: int) -> String:
	return CAOrigUI.get_mode_vn_name(mode_id)


func _resolve_blur_visual(tpl: String, st_idx: int, frame_idx: int) -> Dictionary:
	if catalog == null or tpl.is_empty():
		return {}
	var vis: Dictionary = catalog.get_frame_visual(tpl, st_idx, frame_idx)
	if not vis.is_empty() and vis.get("texture", null) != null:
		return vis
	var direct: Dictionary = catalog.get_sprite_frame_direct(tpl, frame_idx)
	if not direct.is_empty() and direct.get("texture", null) != null:
		return direct
	return {}


func _draw_motion_blur_for_bomber(b: GOBomber) -> void:
	if b == null or _dynamic_overlay_drawer == null:
		return
	var ghost_a: float = 0.42 if b.ghost_flag else 1.0
	# 1. Floor footprints / stars (101 / 102)
	for mb: GOMotionBlur in b.floor_blur_effects:
		if mb == null or not mb.is_valid:
			continue
		var a_norm: float = mb.get_alpha_normalized() * ghost_a
		if a_norm <= 0.02:
			continue
		var fpos := Vector2(mb.pos_x + 20, mb.pos_y - 10)
		var drew_tex: bool = false
		if catalog != null and not mb.template_name.is_empty():
			var vis: Dictionary = _resolve_blur_visual(mb.template_name, mb.state, mb.anim_index)
			var tex: Texture2D = vis.get("texture", null) as Texture2D
			if tex != null:
				var off: Vector2 = vis.get("offset", Vector2.ZERO) as Vector2
				_dynamic_overlay_drawer.draw_texture(tex, Vector2(mb.pos_x, mb.pos_y) + off, Color(1.0, 1.0, 1.0, a_norm))
				drew_tex = true
		if not drew_tex:
			var info: Dictionary = GOMotionBlur.get_blur_style_info(b.blur_type)
			var c1: Color = info.get("c1", Color(0.32, 0.76, 0.98)) as Color
			var c2: Color = info.get("c2", Color(0.95, 0.98, 1.0)) as Color
			c1.a = 0.72 * a_norm
			c2.a = 0.85 * a_norm
			if b.blur_type == GOMotionBlur.BLUR_FLOOR_SHINING_STAR:
				_draw_blur_glyph("bigstar", fpos, 9.0, c1, c2, float(b.anim_tick) * 0.15)
			else:
				_dynamic_overlay_drawer.draw_circle(fpos + Vector2(-4.0, 0.0), 3.4, c1)
				_dynamic_overlay_drawer.draw_circle(fpos + Vector2(4.0, -3.0), 3.4, c1)
				_dynamic_overlay_drawer.draw_arc(fpos + Vector2(-4.0, 0.0), 3.8, 0.0, TAU, 10, c2, 1.0)

	# 2. Speed-gated behind-body blur trails (speed >= 6; 3/4 normal vs 10/12 AdvMotionBlur)
	var eff_spd: int = b.last_eff_speed
	var trail_count: int = b.get_motion_blur_trail_count(eff_spd)
	if trail_count <= 0:
		return
	var trail_pts: Array[Vector2i] = b.get_recent_trail_positions(trail_count)
	if trail_pts.is_empty():
		return

	var binfo: Dictionary = GOMotionBlur.get_blur_style_info(b.blur_type)
	var shape_name: String = str(binfo.get("shape", "spark"))
	var base_c1: Color = binfo.get("c1", Color(0.42, 0.86, 1.0)) as Color
	var base_c2: Color = binfo.get("c2", Color(0.95, 0.98, 1.0)) as Color
	var fdir: int = b.get_facing_dir()
	var part_tpl: String = GOMotionBlur.get_manifest_template(b.blur_type, fdir, b.adv_motion_blur, eff_spd)

	for idx in range(trail_pts.size()):
		var pt: Vector2i = trail_pts[idx]
		var decay: float = 1.0 - float(idx) / float(maxi(trail_pts.size(), 1))
		var alpha: float = clampf(0.18 + 0.62 * decay, 0.12, 0.82) * ghost_a
		var tpos := Vector2(pt.x + 20, pt.y - 19)

		if b.blur_type == GOMotionBlur.BLUR_RAINBOW:
			var drew_rb: bool = false
			if catalog != null:
				for rb_tpl: String in ["MotionBlur/RainbowBlur", "MotionBlur/RainbowBlurAdjust", "MotionBlur/RainbowBlurStatic"]:
					var rvis: Dictionary = _resolve_blur_visual(rb_tpl, 0, (idx + int(b.anim_tick / 2)) % 8)
					var rtex: Texture2D = rvis.get("texture", null) as Texture2D
					if rtex != null:
						var roff: Vector2 = rvis.get("offset", Vector2.ZERO) as Vector2
						_dynamic_overlay_drawer.draw_texture(rtex, Vector2(pt.x, pt.y) + roff, Color(1.0, 1.0, 1.0, alpha))
						drew_rb = true
						break
			if not drew_rb:
				var rcol: Color = GOMotionBlur.RAINBOW_COLORS[(idx + int(b.anim_tick / 2)) % GOMotionBlur.RAINBOW_COLORS.size()]
				rcol.a = alpha
				_dynamic_overlay_drawer.draw_circle(tpos, 13.5 * (0.72 + 0.28 * decay), rcol)
				if b.adv_motion_blur:
					_dynamic_overlay_drawer.draw_arc(tpos, 14.5 * (0.72 + 0.28 * decay), 0.0, TAU, 16, Color(1.0, 1.0, 1.0, alpha * 0.7), 1.4)
			continue
		if b.blur_type == GOMotionBlur.BLUR_STRIPE:
			var drew_st: bool = false
			if catalog != null:
				for st_tpl: String in ["MotionBlur/StripeBlur", "MotionBlur/StripeBlurAdjust", "MotionBlur/StripeBlurStatic"]:
					var svis: Dictionary = _resolve_blur_visual(st_tpl, 0, idx % 6)
					var stex: Texture2D = svis.get("texture", null) as Texture2D
					if stex != null:
						var soff: Vector2 = svis.get("offset", Vector2.ZERO) as Vector2
						_dynamic_overlay_drawer.draw_texture(stex, Vector2(pt.x, pt.y) + soff, Color(1.0, 1.0, 1.0, alpha))
						drew_st = true
						break
			if not drew_st:
				var scol: Color = GOMotionBlur.STRIPE_COLORS[idx % GOMotionBlur.STRIPE_COLORS.size()]
				scol.a = alpha
				_dynamic_overlay_drawer.draw_rect(Rect2(tpos - Vector2(10.0, 12.0), Vector2(20.0, 24.0)), scol, true)
				_dynamic_overlay_drawer.draw_line(tpos + Vector2(-12.0, -4.0), tpos + Vector2(12.0, -4.0), Color(1.0, 1.0, 1.0, alpha), 1.5)
				_dynamic_overlay_drawer.draw_line(tpos + Vector2(-10.0, 4.0), tpos + Vector2(10.0, 4.0), Color(0.8, 0.94, 1.0, alpha * 0.8), 1.2)
			continue

		if catalog != null and not part_tpl.is_empty():
			var pvis: Dictionary = _resolve_blur_visual(part_tpl, 0, idx % 4)
			var ptex: Texture2D = pvis.get("texture", null) as Texture2D
			if ptex != null:
				var poff: Vector2 = pvis.get("offset", Vector2.ZERO) as Vector2
				_dynamic_overlay_drawer.draw_texture(ptex, Vector2(pt.x, pt.y) + poff, Color(1.0, 1.0, 1.0, alpha))
				continue

		var c1 := Color(base_c1.r, base_c1.g, base_c1.b, alpha)
		var c2 := Color(base_c2.r, base_c2.g, base_c2.b, alpha * 0.95)
		var rad: float = (8.5 if b.adv_motion_blur else 6.5) * (0.55 + 0.45 * decay)
		_draw_blur_glyph(shape_name, tpos, rad, c1, c2, float(b.anim_tick + idx * 3) * 0.25)


func _draw_blur_glyph(shape: String, center: Vector2, rad: float, c1: Color, c2: Color, phase: float) -> void:
	if _dynamic_overlay_drawer == null:
		return
	match shape:
		"heart":
			_dynamic_overlay_drawer.draw_circle(center + Vector2(-rad * 0.35, -rad * 0.15), rad * 0.42, c1)
			_dynamic_overlay_drawer.draw_circle(center + Vector2(rad * 0.35, -rad * 0.15), rad * 0.42, c1)
			var tri := PackedVector2Array([
				center + Vector2(-rad * 0.72, 0.0),
				center + Vector2(rad * 0.72, 0.0),
				center + Vector2(0.0, rad * 0.78),
			])
			_dynamic_overlay_drawer.draw_colored_polygon(tri, c1)
		"star", "bigstar", "spark":
			var pts := PackedVector2Array()
			var spikes: int = 5 if shape != "spark" else 4
			for si in range(spikes * 2):
				var ang: float = phase + float(si) * PI / float(spikes)
				var rr: float = rad if (si % 2 == 0) else (rad * 0.44)
				pts.append(center + Vector2(cos(ang), sin(ang)) * rr)
			_dynamic_overlay_drawer.draw_colored_polygon(pts, c1)
			_dynamic_overlay_drawer.draw_circle(center, rad * 0.32, c2)
		"clover":
			for ci in range(4):
				var ang: float = phase + float(ci) * (TAU * 0.25)
				_dynamic_overlay_drawer.draw_circle(center + Vector2(cos(ang), sin(ang)) * (rad * 0.42), rad * 0.42, c1)
			_dynamic_overlay_drawer.draw_circle(center, rad * 0.24, c2)
		"flame":
			var fpts := PackedVector2Array([
				center + Vector2(0.0, -rad * 1.1),
				center + Vector2(rad * 0.7, rad * 0.35),
				center + Vector2(0.0, rad * 0.85),
				center + Vector2(-rad * 0.7, rad * 0.35),
			])
			_dynamic_overlay_drawer.draw_colored_polygon(fpts, c1)
			_dynamic_overlay_drawer.draw_circle(center + Vector2(0.0, rad * 0.15), rad * 0.36, c2)
		"snow":
			for si in range(3):
				var a: float = phase + float(si) * (PI / 3.0)
				var d := Vector2(cos(a), sin(a)) * rad
				_dynamic_overlay_drawer.draw_line(center - d, center + d, c1, 1.8)
			_dynamic_overlay_drawer.draw_circle(center, rad * 0.25, c2)
		"bubble":
			_dynamic_overlay_drawer.draw_circle(center, rad * 0.85, Color(c1.r, c1.g, c1.b, c1.a * 0.55))
			_dynamic_overlay_drawer.draw_arc(center, rad * 0.85, 0.0, TAU, 14, c2, 1.4)
		"ring":
			_dynamic_overlay_drawer.draw_arc(center, rad * 0.9, 0.0, TAU, 16, c1, 2.0)
			_dynamic_overlay_drawer.draw_arc(center, rad * 0.45, 0.0, TAU, 12, c2, 1.3)
		"pixel":
			_dynamic_overlay_drawer.draw_rect(Rect2(center - Vector2(rad * 0.6, rad * 0.6), Vector2(rad * 1.2, rad * 1.2)), c1, true)
			_dynamic_overlay_drawer.draw_rect(Rect2(center - Vector2(rad * 0.25, rad * 0.25), Vector2(rad * 0.5, rad * 0.5)), c2, true)
		"flower":
			for fi in range(5):
				var ang: float = phase + float(fi) * (TAU / 5.0)
				_dynamic_overlay_drawer.draw_circle(center + Vector2(cos(ang), sin(ang)) * (rad * 0.48), rad * 0.36, c1)
			_dynamic_overlay_drawer.draw_circle(center, rad * 0.3, c2)
		_:
			_dynamic_overlay_drawer.draw_circle(center, rad * 0.78, c1)
			_dynamic_overlay_drawer.draw_circle(center + Vector2(rad * 0.2, -rad * 0.2), rad * 0.32, c2)


func _draw_simple_fx_fallback(fx: GOSimpleShowEffect) -> void:
	if fx == null or _dynamic_overlay_drawer == null:
		return
	var center := Vector2(fx.pos_x + 20, fx.pos_y - 19)
	var life: float = clampf(float(fx.remaining_ticks) / 20.0, 0.12, 1.0)
	var prog: float = 1.0 - life
	var rad: float = 12.0 + prog * 18.0
	var ename: String = fx.effect_name
	match ename:
		"Item/RedSpark":
			var c1 := Color(1.0, 0.32, 0.16, 0.92 * life)
			var c2 := Color(1.0, 0.90, 0.30, 0.95 * life)
			for ri in range(8):
				var ang: float = float(ri) * (TAU / 8.0) + prog * 0.4
				_dynamic_overlay_drawer.draw_line(center + Vector2(cos(ang), sin(ang)) * 5.0, center + Vector2(cos(ang), sin(ang)) * rad, c1, 2.2)
			_dynamic_overlay_drawer.draw_circle(center, 6.0 * life, c2)
		"Item/BlueSpark":
			var c1b := Color(0.24, 0.78, 1.0, 0.92 * life)
			var c2b := Color(0.88, 0.98, 1.0, 0.95 * life)
			_draw_blur_glyph("star", center, rad * 0.72, c1b, c2b, prog * 2.0)
		"Item/SuperStarEffect":
			if fx.state == 1:
				var c1d := Color(0.45, 0.78, 1.0, 0.90 * life)
				var c2d := Color(0.98, 0.84, 0.45, 0.88 * life)
				_dynamic_overlay_drawer.draw_arc(center, maxf(28.0 - prog * 16.0, 6.0), 0.0, TAU, 22, c1d, 2.4)
				_draw_blur_glyph("star", center + Vector2(0.0, prog * 10.0), 8.5 * life, c2d, c1d, -prog * 3.0)
			else:
				var c1s := Color(1.0, 0.86, 0.18, 0.95 * life)
				var c2s := Color(1.0, 0.98, 0.75, 0.95 * life)
				_dynamic_overlay_drawer.draw_arc(center, rad, 0.0, TAU, 24, c1s, 2.5)
				_draw_blur_glyph("bigstar", center + Vector2(0.0, -prog * 14.0), 10.0, c1s, c2s, prog * 3.0)
		"Item/GinsengEffect":
			var c1g := Color(1.0, 0.82, 0.12, 0.92 * life)
			var c2g := Color(0.95, 1.0, 0.48, 0.95 * life)
			_dynamic_overlay_drawer.draw_arc(center, rad * 0.95, 0.0, TAU, 24, c1g, 3.0)
			_dynamic_overlay_drawer.draw_arc(center + Vector2(0.0, -prog * 12.0), rad * 0.65, 0.0, TAU, 18, c2g, 2.0)
		"Item/EatCloverEffect":
			_draw_blur_glyph("clover", center + Vector2(0.0, -prog * 10.0), 11.0, Color(0.22, 0.92, 0.40, 0.92 * life), Color(0.82, 1.0, 0.75, life), prog * 2.0)
		"Item/LiquidMedicine":
			var lc := Color(0.32, 0.96, 0.65, 0.92 * life)
			var up_c := center + Vector2(0.0, -prog * 14.0)
			_dynamic_overlay_drawer.draw_rect(Rect2(up_c - Vector2(2.0, 7.0), Vector2(4.0, 14.0)), lc, true)
			_dynamic_overlay_drawer.draw_rect(Rect2(up_c - Vector2(7.0, 2.0), Vector2(14.0, 4.0)), lc, true)
			_dynamic_overlay_drawer.draw_arc(center, rad * 0.8, 0.0, TAU, 18, lc, 1.8)
		"Item/MonsterStopEffect":
			var mc := Color(0.38, 0.90, 1.0, 0.92 * life)
			_draw_blur_glyph("snow", center, rad * 0.75, mc, Color(0.92, 0.99, 1.0, life), prog * 1.5)
			_dynamic_overlay_drawer.draw_arc(center, rad, 0.0, TAU, 20, mc, 2.0)
		"Item/ShieldOn", "Item/TeamShieldOn", "Item/ShieldFlash":
			var sc: Color = Color(1.0, 0.92, 0.45, 0.95 * life) if ename == "Item/TeamShieldOn" else (Color(0.92, 0.98, 1.0, 0.98 * life) if ename == "Item/ShieldFlash" else Color(0.30, 0.92, 1.0, 0.92 * life))
			_dynamic_overlay_drawer.draw_circle(center, rad * 0.85, Color(sc.r, sc.g, sc.b, 0.28 * life))
			_dynamic_overlay_drawer.draw_arc(center, rad * 0.95, 0.0, TAU, 24, sc, 2.6)
		"Item/BlackDevilEffect":
			var vc := Color(0.68, 0.20, 0.98, 0.92 * life)
			_dynamic_overlay_drawer.draw_arc(center, rad * 0.85, 0.0, TAU, 20, vc, 2.5)
			_dynamic_overlay_drawer.draw_circle(center + Vector2(-7.0, -10.0 - prog * 8.0), 4.0 * life, vc)
			_dynamic_overlay_drawer.draw_circle(center + Vector2(7.0, -10.0 - prog * 8.0), 4.0 * life, vc)
		"Item/ResurrectionCardEffect":
			var rc := Color(1.0, 0.92, 0.34, 0.96 * life)
			_dynamic_overlay_drawer.draw_arc(center, rad * 1.05, 0.0, TAU, 24, rc, 3.0)
			_draw_blur_glyph("bigstar", center + Vector2(0.0, -prog * 16.0), 12.0, rc, Color(1.0, 1.0, 1.0, life), prog * 2.5)
		"Item/RescueCoinEffect":
			var rcc := Color(1.0, 0.84, 0.16, 0.95 * life)
			_dynamic_overlay_drawer.draw_circle(center + Vector2(0.0, -prog * 14.0), 9.0, rcc)
			_dynamic_overlay_drawer.draw_arc(center + Vector2(0.0, -prog * 14.0), 9.5, 0.0, TAU, 16, Color(1.0, 0.98, 0.78, life), 1.8)
		"Effect/SnowDust":
			var sdc := Color(0.84, 0.95, 1.0, 0.85 * life)
			for di in range(4):
				var ang: float = float(di) * (TAU * 0.25) + prog * 1.2
				_dynamic_overlay_drawer.draw_circle(center + Vector2(cos(ang), sin(ang)) * (rad * 0.55), 5.0 * life, sdc)
		"Effect/BubbleEffect":
			var bbc := Color(0.32, 0.84, 1.0, 0.82 * life)
			for bi in range(4):
				var ang: float = float(bi) * (TAU * 0.25) + 0.4
				_dynamic_overlay_drawer.draw_circle(center + Vector2(cos(ang), sin(ang)) * (rad * 0.65), 4.2 * life, bbc)
				_dynamic_overlay_drawer.draw_arc(center + Vector2(cos(ang), sin(ang)) * (rad * 0.65), 4.2 * life, 0.0, TAU, 10, Color(0.95, 1.0, 1.0, life), 1.0)
		"Game/RPG_SkillHitStun":
			_draw_blur_glyph("star", center, rad * 0.85, Color(1.0, 0.78, 0.16, 0.95 * life), Color(1.0, 0.28, 0.18, life), prog * 3.0)
		"RPG/ContinueSkillEffect":
			_dynamic_overlay_drawer.draw_arc(center, rad, 0.0, TAU, 20, Color(0.74, 0.42, 1.0, 0.95 * life), 3.0)
			_dynamic_overlay_drawer.draw_arc(center, rad * 0.6, 0.0, TAU, 16, Color(1.0, 0.88, 0.30, 0.92 * life), 2.0)
		"Monster2nd/Effect_MonExplosion00":
			_dynamic_overlay_drawer.draw_circle(center, rad * 0.85, Color(1.0, 0.42, 0.12, 0.45 * life))
			_dynamic_overlay_drawer.draw_arc(center, rad * 1.05, 0.0, TAU, 24, Color(1.0, 0.22, 0.12, 0.95 * life), 3.0)
		"Bomb/BombExplosion001", "Bomb/BombExplosion002", "Bomb/BombExplosion003", "Bomb/BombExplosion004", "Bomb/SnowBallEx1":
			var ec1 := Color(0.24, 0.80, 1.0, 0.92 * life)
			var ec2 := Color(0.92, 0.99, 1.0, 0.95 * life)
			if ename == "Bomb/SnowBallEx1":
				ec1 = Color(0.62, 0.92, 1.0, 0.94 * life)
				ec2 = Color(1.0, 1.0, 1.0, 0.98 * life)
			elif fx.state > 0:
				var bspec_fx: Dictionary = CosmeticRegistry.get_spec_by_bomb_deco_id(fx.state)
				var pc: Color = bspec_fx.get("primary_color", ec1) as Color
				var sc2: Color = bspec_fx.get("secondary_color", ec2) as Color
				ec1 = Color(pc.r, pc.g, pc.b, 0.92 * life)
				ec2 = Color(sc2.r, sc2.g, sc2.b, 0.95 * life)
			elif ename == "Bomb/BombExplosion004":
				ec1 = Color(1.0, 0.42, 0.16, 0.94 * life)
				ec2 = Color(1.0, 0.92, 0.45, 0.96 * life)
			_dynamic_overlay_drawer.draw_arc(center, rad * 1.25, 0.0, TAU, 24, ec1, 2.8 * life)
			_dynamic_overlay_drawer.draw_circle(center, rad * 0.45, Color(ec2.r, ec2.g, ec2.b, 0.45 * life))
			for si in range(6):
				var sang: float = float(si) * (TAU / 6.0) + prog * 1.4
				var sp_pos: Vector2 = center + Vector2(cos(sang), sin(sang)) * (rad * 1.1)
				_dynamic_overlay_drawer.draw_circle(sp_pos, 3.6 * life, ec2)
				_dynamic_overlay_drawer.draw_arc(sp_pos, 4.0 * life, 0.0, TAU, 10, ec1, 1.2)
		_:
			_dynamic_overlay_drawer.draw_arc(center, rad * 0.85, 0.0, TAU, 18, Color(1.0, 0.96, 0.65, 0.85 * life), 2.0)


func _build_mode_status_line() -> String:
	var freeze_tag: String = (" | ĐóngBăngQuái:%ds" % maxi(int((match_ctrl.monster_stop_ticks + 32) / 33), 1)) if match_ctrl.monster_stop_ticks > 0 else ""
	if match_ctrl.monster_component.enabled:
		return "Quái vật còn: %d%s" % [match_ctrl.monster_component.get_alive_monster_count(), freeze_tag]
	if match_ctrl.zombie_component.enabled:
		return "Chế độ Zombie (S:%d Z:%d)%s" % [match_ctrl.zombie_component.display.human_count, match_ctrl.zombie_component.display.zombie_count, freeze_tag]
	if match_ctrl.iam_boss_component.enabled:
		return "Boss P%d (HP %d/%d)" % [match_ctrl.iam_boss_component.boss_slot + 1, match_ctrl.iam_boss_component.display.boss_hp, match_ctrl.iam_boss_component.display.boss_max_hp]
	if match_ctrl.captain_component.enabled:
		return "Đội trưởng (Đ:P%d - X:P%d)" % [match_ctrl.captain_component.red_captain_slot + 1, match_ctrl.captain_component.blue_captain_slot + 1]
	if match_ctrl._timebomb_active:
		var tb_h: int = match_ctrl.timebomb_component.get_holder_slot()
		return "Bom hẹn giờ (%s)" % (("P%d giữ bom" % (tb_h + 1)) if tb_h >= 0 else "Đang quay")
	if match_ctrl.survival_component.enabled:
		return "Sinh tồn (Còn %d)" % match_ctrl.survival_component.headcount.alive_players
	if match_ctrl.gold_flag_component.enabled:
		var hold: int = int(match_ctrl.gold_flag_component.hold_ticks_by_slot.get(0, 0))
		return "Cờ Vàng: %d/%d" % [hold, match_ctrl.gold_flag_component.target_hold_ticks]
	if match_ctrl.snowball_component.enabled:
		return "Tuyết: Đ%d - X%d" % [match_ctrl.snowball_component.red_score, match_ctrl.snowball_component.blue_score]
	if match_ctrl.hedgehog_component.enabled:
		return "Nổ bóng: Đ%d - X%d" % [match_ctrl.hedgehog_component.red_pops, match_ctrl.hedgehog_component.blue_pops]
	return "Đấu Cổ Điển" + freeze_tag


func _format_compact_player_block(tag: String, b: GOBomber, st: Dictionary) -> String:
	var status_str: String = "THUA" if b.is_dead else ("NHỐT!" if b.is_trapped else "SỐNG")
	var mount_s: String = ""
	if b.is_mounted_ship and b.ship != null and b.ship.is_valid:
		mount_s = " • " + str(ActiveItemMan.get_ship_spec(b.ship.ship_id).get("name_vn", "Thú"))
	var fx_parts: Array[String] = []
	var g_ticks: int = int(st.get("ginseng_ticks", 0))
	if g_ticks > 0:
		fx_parts.append("Sâm %ds" % maxi(int((g_ticks + 32) / 33), 1))
	var sm_ticks: int = int(b.buff_timers.get("superman", 0))
	if sm_ticks > 0:
		fx_parts.append("SiêuNhân %ds" % maxi(int((sm_ticks + 32) / 33), 1))
	var ss_ticks: int = int(b.buff_timers.get("superstar", 0))
	if ss_ticks > 0:
		fx_parts.append("SiêuSao %ds" % maxi(int((ss_ticks + 32) / 33), 1))
	if int(b.buff_timers.get("clone_bomber", 0)) > 0:
		fx_parts.append("PhânThân")
	if b.ghost_flag or int(b.buff_timers.get("ghost_cloak", 0)) > 0:
		fx_parts.append("TàngHình")
	if int(b.buff_timers.get("red_devil", 0)) > 0:
		fx_parts.append("QuỷĐỏ")
	if b.black_devil_ticks > 0:
		fx_parts.append("QuỷTím")
	if b.slow_curse_active:
		fx_parts.append("Chậm")
	if maxi(int(b.buff_timers.get("shield", 0)), int(b.buff_timers.get("team_shield", 0))) > 0:
		fx_parts.append("Khiên")
	if int(st.get("fast_cast_ticks", 0)) > 0:
		fx_parts.append("NhanhTay")
	if b.speed_boost_active or int(b.buff_timers.get("speed_boost", 0)) > 0:
		fx_parts.append("TăngTốc")
	if int(b.buff_timers.get("moonwalk", 0)) > 0:
		fx_parts.append("ĐiNgược")
	if int(b.buff_timers.get("no_bomb_curse", 0)) > 0:
		fx_parts.append("CấmBom")
	if int(b.buff_timers.get("min_power_curse", 0)) > 0:
		fx_parts.append("Tia1")
	if int(st.get("oxygen_ticks", 0)) > 0 or bool(st.get("trap_oxygen_bonus", false)):
		fx_parts.append("Oxy")
	if match_ctrl.monster_stop_ticks > 0:
		fx_parts.append("ĐóngBăng")
	var fx_str: String = (" | " + ",".join(fx_parts)) if not fx_parts.is_empty() else ""
	return "%s (%s) [%s]\nB:%d T:%d Spd:%d Kim:%d%s%s" % [
		tag,
		CAOrigUI.get_char_vn_name(b.char_id).split(" ")[0],
		status_str,
		int(st.get("max_bombs", 1)),
		int(st.get("bomb_power", 1)),
		b.get_base_speed(false),
		int(st.get("needles", 0)),
		mount_s,
		fx_str,
	]


func _sync_hud() -> void:
	if match_ctrl == null:
		return
	var is_2p: bool = match_ctrl.is_two_player_match()
	var rem_sec: int = match_ctrl.game_wnd.remaining_seconds
	var mins: int = int(rem_sec / 60)
	var secs: int = rem_sec % 60
	_hud_timer_label.text = "%02d:%02d" % [mins, secs]

	var minfo: Dictionary = CAOrigUI.get_map_vn_info(match_ctrl.map_name)
	var banner: String = match_ctrl.game_wnd.notice_banner
	var banner_suffix: String = ("  •  %s" % banner) if not banner.is_empty() else ""
	var p_tag: String = "2P" if is_2p else "1P"
	_hud_top_label.text = "[%s • %s]  %s (%s)  |  Sống: %d/%d%s" % [
		p_tag,
		CAOrigUI.get_mode_vn_name(match_ctrl.ctx.selected_game_mode),
		str(minfo["name_vn"]),
		str(minfo["theme_vn"]),
		match_ctrl.get_alive_count(),
		match_ctrl.bombers.size(),
		banner_suffix,
	]

	# Roster mini-list (explicitly marks P1 & P2 in 2P mode instead of BOT1)
	var r_lines: Array[String] = ["ĐỘI HÌNH (%s):" % p_tag]
	for i in range(match_ctrl.bombers.size()):
		var b: GOBomber = match_ctrl.bombers[i]
		var dname: String = match_ctrl.get_slot_display_name(i)
		var pname: String = ("[P1] %s" % dname) if (is_2p and i == 0) else (("[P2] %s" % dname) if (is_2p and i == 1) else (dname if i == 0 else ("%s (%s)" % [dname, CAOrigUI.get_char_vn_name(b.char_id).split(" ")[0]])))
		var st_s: String = "THUA" if b.is_dead else ("NHỐT!" if b.is_trapped else "SỐNG")
		r_lines.append("%d. %s [%s]" % [i + 1, pname, st_s])
	_hud_roster_label.text = "\n".join(r_lines)

	var player: GOBomber = match_ctrl.get_local_bomber()
	var st: Dictionary = match_ctrl.get_local_stats()
	var belt0: ActiveItemMan = match_ctrl.get_belt(0)

	if is_2p:
		var p2: GOBomber = match_ctrl.get_p2_bomber()
		var st2: Dictionary = match_ctrl.get_p2_stats()
		var belt1: ActiveItemMan = match_ctrl.get_belt(1)
		_hud_bottom_label.add_theme_font_size_override("font_size", 10)
		var p1_belt_s: String = belt0.format_belt_compact(["1", "2", "3", "4", "5", "6"]) if belt0 != null else "(Trống)"
		var p2_belt_s: String = belt1.format_belt_compact(["7", "8", "9", "0", "-", "="]) if belt1 != null else "(Trống)"
		_hud_bottom_label.text = "P1 [WASD|Space|LCtrl]: %s\nP2 [↑↓←→|Enter|RCtrl]: %s" % [p1_belt_s, p2_belt_s]

		_hud_stats_label.add_theme_font_size_override("font_size", 10)
		if player != null and p2 != null:
			var b1: String = _format_compact_player_block("★ P1 " + match_ctrl.ctx.player_name, player, st)
			var b2: String = _format_compact_player_block("★ P2 " + match_ctrl.ctx.player2_name, p2, st2)
			_hud_stats_label.text = "%s\n──────────\n%s\n──────────\n%s\nF5: Chơi lại | F6: Đổi map" % [
				b1,
				b2,
				_build_mode_status_line(),
			]
	else:
		_hud_bottom_label.add_theme_font_size_override("font_size", 12)
		if belt0 != null:
			_hud_bottom_label.text = belt0.format_belt_summary()
		_hud_stats_label.add_theme_font_size_override("font_size", 12)
		if player != null:
			var status_str: String = "THUA" if player.is_dead else ("BỊ NHỐT!" if player.is_trapped else "SỐNG")
			var shield_ticks: int = maxi(int(player.buff_timers.get("shield", 0)), int(player.buff_timers.get("team_shield", 0)))
			var pet_str: String = "Đang theo" if match_ctrl.local_pet != null else "Không"
			var lan_peers: int = match_ctrl.ctx.udp_peer_man.get_peer_count() if match_ctrl.ctx.udp_peer_man != null else 0
			var kick_str: String = "CÓ" if bool(st.get("can_kick", false)) else "Không"
			var mount_str: String = "Không"
			if player.is_mounted_ship and player.ship != null and player.ship.is_valid:
				mount_str = str(ActiveItemMan.get_ship_spec(player.ship.ship_id).get("name_vn", "Thú cưỡi"))
			var buff_parts: Array[String] = []
			var g_ticks: int = int(st.get("ginseng_ticks", 0))
			if g_ticks > 0:
				buff_parts.append("Sâm %ds" % maxi(int((g_ticks + 32) / 33), 1))
			var sm_ticks: int = int(player.buff_timers.get("superman", 0))
			if sm_ticks > 0:
				buff_parts.append("Siêu nhân %ds" % maxi(int((sm_ticks + 32) / 33), 1))
			var ss_ticks: int = int(player.buff_timers.get("superstar", 0))
			if ss_ticks > 0:
				buff_parts.append("Siêu sao %ds" % maxi(int((ss_ticks + 32) / 33), 1))
			if int(player.buff_timers.get("clone_bomber", 0)) > 0:
				buff_parts.append("Phân thân")
			if player.ghost_flag or int(player.buff_timers.get("ghost_cloak", 0)) > 0:
				buff_parts.append("Tàng hình")
			if int(player.buff_timers.get("red_devil", 0)) > 0:
				buff_parts.append("Quỷ Đỏ")
			if player.black_devil_ticks > 0:
				buff_parts.append("Quỷ Tím")
			if player.slow_curse_active:
				buff_parts.append("Chậm")
			if match_ctrl.scanner_ticks > 0:
				buff_parts.append("Radar")
			var fc_ticks: int = int(st.get("fast_cast_ticks", 0))
			if fc_ticks > 0:
				buff_parts.append("NhanhTay(%ds)" % maxi(int((fc_ticks + 32) / 33), 1))
			if player.speed_boost_active or int(player.buff_timers.get("speed_boost", 0)) > 0:
				buff_parts.append("TăngTốc")
			if int(player.buff_timers.get("moonwalk", 0)) > 0:
				buff_parts.append("ĐiNgược")
			if int(player.buff_timers.get("no_bomb_curse", 0)) > 0:
				buff_parts.append("CấmBom")
			if int(player.buff_timers.get("min_power_curse", 0)) > 0:
				buff_parts.append("Tia1")
			if int(st.get("oxygen_ticks", 0)) > 0 or bool(st.get("trap_oxygen_bonus", false)):
				buff_parts.append("Oxy")
			if match_ctrl.monster_stop_ticks > 0:
				buff_parts.append("ĐóngBăngQuái")
			var buff_line: String = "Hiệu ứng: %s" % (", ".join(buff_parts) if not buff_parts.is_empty() else "Không")
			_hud_stats_label.text = "CHỈ SỐ (%s)\nTrạng thái: %s\nBóng nước: %d  |  Tia: %d\nTốc độ: %d  |  Đá bóng: %s\nThú cưỡi: %s\nKim (E): %d  |  Khiên: %s\n%s\nSP (Q): %d/%d  |  Pet: %s\n%s\nLucci: %d  |  LAN: %d" % [
				CAOrigUI.get_char_vn_name(player.char_id),
				status_str,
				int(st.get("max_bombs", 1)),
				int(st.get("bomb_power", 1)),
				player.get_base_speed(false),
				kick_str,
				mount_str,
				int(st.get("needles", 0)),
				"BẬT" if shield_ticks > 0 else "Tắt",
				buff_line,
				match_ctrl.local_skill_char.sp_current,
				match_ctrl.local_skill_char.sp_max,
				pet_str,
				_build_mode_status_line(),
				match_ctrl.ctx.item_inventory.lucci_balance,
				lan_peers,
			]

	if match_ctrl.game_stage.round_state == StageEnums.EGameRoundState.ROUND_RESULT:
		_result_backdrop.visible = true
		_open_result_uidialog()
		var res_code: int = match_ctrl.game_stage.game_result
		var reason_vn: String = _format_end_reason_vn(match_ctrl.match_end_reason)
		var notice: String = match_ctrl.game_wnd.notice_banner
		if is_2p:
			if res_code == GameplayEnums.EGameResult.RESULT_DRAW:
				_result_label.text = "HÒA NHAU!"
				CAOrigUI.style_label_title(_result_label, 26, Color(0.88, 0.96, 1.0))
			elif match_ctrl.match_winner_slot == 0:
				_result_label.text = "TỔ ĐỘI 2P THẮNG!" if (match_ctrl.bombers[0].team_color == match_ctrl.bombers[1].team_color or match_ctrl.monster_component.enabled) else ("P1 CHIẾN THẮNG!")
				CAOrigUI.style_label_title(_result_label, 26, Color(1.0, 0.90, 0.20))
			elif match_ctrl.match_winner_slot == 1:
				_result_label.text = "P2 CHIẾN THẮNG!"
				CAOrigUI.style_label_title(_result_label, 26, Color(0.45, 0.90, 1.0))
			else:
				_result_label.text = "THẤT BẠI!"
				CAOrigUI.style_label_title(_result_label, 26, Color(1.0, 0.56, 0.52))
		else:
			match res_code:
				GameplayEnums.EGameResult.RESULT_WIN:
					_result_label.text = "PERFECT WIN!" if notice == "PERFECT!" else "CHIẾN THẮNG!"
					CAOrigUI.style_label_title(_result_label, 28, Color(1.0, 0.90, 0.20))
				GameplayEnums.EGameResult.RESULT_LOSE:
					_result_label.text = "THẤT BẠI!"
					CAOrigUI.style_label_title(_result_label, 28, Color(1.0, 0.56, 0.52))
				_:
					_result_label.text = "HÒA NHAU!"
					CAOrigUI.style_label_title(_result_label, 28, Color(0.88, 0.96, 1.0))

		var summary: Dictionary = match_ctrl.last_reward_summary
		var cur_lucci: int = match_ctrl.ctx.item_inventory.lucci_balance
		var p2_kills_line: String = ""
		if is_2p:
			var s1: GameSessionSlot = match_ctrl.game_context.get_slot(0)
			var s2: GameSessionSlot = match_ctrl.game_context.get_slot(1)
			p2_kills_line = "Người thắng: %s\nP1 (%s): %d hạ  |  P2 (%s): %d hạ\n" % [
				match_ctrl.match_winner_label,
				match_ctrl.ctx.player_name,
				s1.kills if s1 != null else 0,
				match_ctrl.ctx.player2_name,
				s2.kills if s2 != null else 0,
			]
		var priv_tags: Array = summary.get("privilege_tags", []) as Array
		var priv_line: String = ("\nĐặc quyền: %s" % ", ".join(priv_tags)) if not priv_tags.is_empty() else ""
		if match_ctrl.ai_battle_result_dlg != null:
			var aidlg: DlgAIBattleResult = match_ctrl.ai_battle_result_dlg
			var ai_sum: Dictionary = aidlg.get_summary()
			_result_header_label.text = "KẾT QUẢ AI BATTLE (CDlgAIBattleResult)"
			if aidlg.leveled_up:
				_result_badge_label.text = "THĂNG CẤP AI LÊN LV.%d!  |  %s" % [int(summary.get("next_tier", aidlg.achieved_tier)), reason_vn]
				CAOrigUI.style_label_title(_result_badge_label, 12, Color(1.0, 0.92, 0.30))
			else:
				_result_badge_label.text = "Cấp AI: Lv.%d (%s)  |  %s" % [aidlg.achieved_tier, str(ai_sum.get("tier_label", "")), reason_vn]
				CAOrigUI.style_label_title(_result_badge_label, 12, Color(0.72, 0.96, 1.0))
			_result_sub_label.text = "%sHạ gục: %d  |  Chuỗi thắng AI: %d/%d\nThưởng Lucci AI: +%d Lucci  |  EXP: +%d%s\nTổng Lucci hiện có: %d Lucci" % [
				p2_kills_line,
				aidlg.kill_count,
				match_ctrl.ai_battle_component.player_wins,
				match_ctrl.ai_battle_component.total_rounds_played,
				aidlg.reward_lucci,
				int(summary.get("total_exp", 0)),
				priv_line,
				cur_lucci,
			]
		elif match_ctrl.result_reward_dlg != null:
			var rdlg: GameResultRewardDlg = match_ctrl.result_reward_dlg
			var rtot: Dictionary = rdlg.get_totals()
			_result_header_label.text = "TỔNG KẾT TRẬN ĐẤU 2P" if is_2p else "TỔNG KẾT TRẬN ĐẤU (CGameResultRewardDlg)"
			_result_badge_label.text = "%s" % reason_vn
			CAOrigUI.style_label_title(_result_badge_label, 12, Color(1.0, 0.86, 0.42) if match_ctrl.match_end_reason == "timeout" else Color(0.72, 0.96, 1.0))
			_result_sub_label.text = "%sHạ gục P1: %d  |  Giải cứu: %d\nEXP: +%d  |  Lucci: +%d%s\nTổng Lucci hiện có: %d Lucci" % [
				p2_kills_line,
				rdlg.kill_count,
				rdlg.rescue_count,
				int(rtot.get("total_exp", 0)),
				int(rtot.get("total_lucci", 0)),
				priv_line,
				cur_lucci,
			]
		else:
			_result_header_label.text = "TỔNG KẾT TRẬN ĐẤU"
			_result_badge_label.text = reason_vn
			_result_sub_label.text = "%sTổng Lucci hiện có: %d Lucci%s" % [p2_kills_line, cur_lucci, priv_line]
		if not _fx_result_banner_shown and _ui_fx_overlay != null:
			_fx_result_banner_shown = true
			if res_code == GameplayEnums.EGameResult.RESULT_WIN:
				_ui_fx_overlay.spawn_banner("CHIẾN THẮNG!", Color(1.0, 0.90, 0.22), 1.8)
			elif res_code == GameplayEnums.EGameResult.RESULT_DRAW:
				_ui_fx_overlay.spawn_banner("HÒA NHAU!", Color(0.74, 0.94, 1.0), 1.6)
			else:
				_ui_fx_overlay.spawn_banner("THẤT BẠI!", Color(1.0, 0.44, 0.38), 1.6)
	else:
		_result_backdrop.visible = false
		_close_result_uidialog()
		if _result_dlg_view != null and _result_dlg_view.visible:
			_result_dlg_view.close_result()


func _sync_fx_layers() -> void:
	if match_ctrl == null:
		return
	if _battle_fx_view != null:
		# Spawn golden bursts for newly collected Lucci coins
		for mlfx: GOMovingLucciEffect in match_ctrl.moving_lucci_effects:
			if mlfx == null:
				continue
			var fid: int = mlfx.get_instance_id()
			if not _fx_seen_lucci_ids.has(fid):
				_fx_seen_lucci_ids[fid] = true
				var p_screen := BOARD_OFFSET + Vector2(mlfx.pos_x + 20, mlfx.pos_y - 19)
				_battle_fx_view.spawn_lucci_burst(p_screen, 8)
				if _ui_fx_overlay != null:
					_ui_fx_overlay.spawn_lucci_or_exp(p_screen + Vector2(0.0, -10.0), "+Lucci")
		# Pet shield & trail particles
		if match_ctrl.local_pet_save_fx != null and match_ctrl.local_pet_save_fx.is_valid:
			if not _fx_pet_save_was_active:
				_fx_pet_save_was_active = true
				var s_pos := BOARD_OFFSET + Vector2(match_ctrl.local_pet_save_fx.pos_x + 20, match_ctrl.local_pet_save_fx.pos_y - 19)
				_battle_fx_view.spawn_pet_shield(s_pos, 1.4)
				if _ui_fx_overlay != null:
					_ui_fx_overlay.spawn_banner("PET CỨU CHỦ!", Color(0.45, 0.94, 1.0), 1.2)
		else:
			_fx_pet_save_was_active = false
		if match_ctrl.local_pet != null and match_ctrl.local_pet.is_valid:
			_fx_pet_trail_tick += 1
			if _fx_pet_trail_tick % 14 == 0:
				var pt_pos := BOARD_OFFSET + Vector2(match_ctrl.local_pet.pos_x + 20, match_ctrl.local_pet.pos_y - 12)
				_battle_fx_view.spawn_pet_trail(pt_pos)
	if _ui_fx_overlay != null and match_ctrl.game_stage.round_state == StageEnums.EGameRoundState.ROUND_PLAYING:
		var rem_sec: int = match_ctrl.game_wnd.remaining_seconds
		if rem_sec <= 30 and rem_sec > 10 and not _fx_hurry_30_shown:
			_fx_hurry_30_shown = true
			_ui_fx_overlay.spawn_banner("HURRY UP! CÒN 30 GIÂY!", Color(1.0, 0.78, 0.22), 1.6)
		elif rem_sec <= 10 and rem_sec > 0 and not _fx_hurry_10_shown:
			_fx_hurry_10_shown = true
			_ui_fx_overlay.spawn_banner("10 GIÂY CUỐI!", Color(1.0, 0.32, 0.22), 1.5)


func _on_rpg_skill_cast(skill_id: String, level: int) -> void:
	if match_ctrl == null:
		return
	var player: GOBomber = match_ctrl.get_local_bomber()
	if player != null and not player.is_dead and match_ctrl.local_skill_char != null:
		var skill_idx: int = 0 if skill_id in ["power_up", "dodge", "big_snowball"] else 1
		match_ctrl.local_skill_char.use_skill_with_sp(skill_idx, 20, player)
		if player is GORPGBomber:
			(player as GORPGBomber).use_rpg_skill(skill_idx, 20, 3000)
	if _ui_fx_overlay != null:
		var center: Vector2 = BOARD_OFFSET + (Vector2(player.pos_x + 20, player.pos_y - 19) if player != null else Vector2(300.0, 260.0))
		_ui_fx_overlay.spawn_burst(center, Color(1.0, 0.84, 0.22), 54.0)
		_ui_fx_overlay.spawn_banner("SKILL: %s (Lv.%d)!" % [skill_id.to_upper(), level], Color(1.0, 0.90, 0.28), 1.15)


func _open_detailed_result_dlg() -> void:
	if _result_dlg_view == null or match_ctrl == null:
		return
	var res_code: int = match_ctrl.game_stage.game_result
	var outcome: String = "DRAW"
	if res_code == GameplayEnums.EGameResult.RESULT_WIN:
		outcome = "WIN"
	elif res_code == GameplayEnums.EGameResult.RESULT_LOSE:
		outcome = "LOSE"
	var summary: Dictionary = match_ctrl.last_reward_summary
	var exp_gain: int = int(summary.get("total_exp", 0))
	var lucci_gain: int = int(summary.get("total_lucci", 0))
	var leveled_up: bool = false
	var mode_enum: int = GameResultDlgView.EResultMode.MODE_NORMAL
	if match_ctrl.ai_battle_result_dlg != null:
		mode_enum = GameResultDlgView.EResultMode.MODE_AI_BATTLE
		lucci_gain = match_ctrl.ai_battle_result_dlg.reward_lucci
		leveled_up = match_ctrl.ai_battle_result_dlg.leveled_up
	elif match_ctrl.ctx != null:
		match match_ctrl.ctx.selected_game_mode:
			GameplayEnums.EGameMode.MODE_SNOWBALL_FIGHT:
				mode_enum = GameResultDlgView.EResultMode.MODE_ANTARCTIC
			GameplayEnums.EGameMode.MODE_MONSTER, GameplayEnums.EGameMode.MODE_MONSTER_SEASON2:
				mode_enum = GameResultDlgView.EResultMode.MODE_MONSTER2
			_:
				mode_enum = GameResultDlgView.EResultMode.MODE_NORMAL
	if match_ctrl.result_reward_dlg != null:
		var rtot: Dictionary = match_ctrl.result_reward_dlg.get_totals()
		exp_gain = maxi(exp_gain, int(rtot.get("total_exp", 0)))
		lucci_gain = maxi(lucci_gain, int(rtot.get("total_lucci", 0)))
	var rows: Array = []
	for i in range(match_ctrl.bombers.size()):
		var sl: GameSessionSlot = match_ctrl.game_context.get_slot(i)
		var pname: String = match_ctrl.get_slot_display_name(i)
		rows.append({
			"name": pname,
			"is_self": (i == 0),
			"kills": sl.kills if sl != null else 0,
			"exp": exp_gain if i == 0 else maxi(20, int(exp_gain / 2)),
			"lucci": lucci_gain if i == 0 else maxi(30, int(lucci_gain / 2)),
		})
	var cur_lv: int = match_ctrl.ctx.profile_mgr.level if (match_ctrl.ctx != null and match_ctrl.ctx.profile_mgr != null) else 1
	var mode_title: String = CAOrigUI.get_mode_vn_name(match_ctrl.ctx.selected_game_mode) if match_ctrl.ctx != null else "Classic Battle"
	_result_dlg_view.open_result({
		"mode": mode_enum,
		"outcome": outcome,
		"mode_title": mode_title,
		"exp_gain": exp_gain,
		"lucci_gain": lucci_gain,
		"exp_ratio": clampf(float(exp_gain % 100) / 100.0, 0.15, 0.95),
		"leveled_up": leveled_up,
		"new_level": cur_lv,
		"bonus_reward_tier": 1 if outcome == "WIN" else 0,
		"rows": rows,
	})
