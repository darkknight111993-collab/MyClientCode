# @orig_class: CGameStage, CNormalGameStrategy, CPortraitWnd
# @orig_source: ca_part1.c (sub_700F05, sub_70D6BE, sub_7E9613, sub_7E979D, sub_7E9A90, sub_7EA6C9, sub_7EAAA1, sub_7EAE1D, sub_7382DE, sub_7383B0, sub_7386C0)
class_name GameStageView
extends Node2D

signal restart_requested
signal return_to_prepare_requested
signal exit_button_pressed
signal return_to_lobby_requested
signal open_meta_overlay_requested

# CGameStage board origin: sub_78BB75(20, 40) (ca_part1.c:744346, 745021)
const BOARD_OFFSET: Vector2 = Vector2(20.0, 40.0)
const TILE_PX: int = TileGrid.TILE_SIZE

# CNormalGameStrategy::CreateCtrl button IDs (sub_7EA6C9 ca_part1.c:829470-829500)
const CTRL_ID_EXIT: int = 4002       # Game/BtExit @ (647, 561), click sound 16 (Bt_c_Out)
const CTRL_ID_MESSENGER: int = 4003  # GlobalUI/BtMessenger @ (764, 5), click sound Bt_c_Pop

# CNormalGameStrategy::InitLayout 8-slot CPortraitWnd coordinates (sub_7E979D ca_part1.c:828851-828866)
const PORTRAIT_SLOT_POS: Array[Vector2] = [
	Vector2(661.0, 103.0),
	Vector2(661.0, 146.0),
	Vector2(661.0, 189.0),
	Vector2(661.0, 232.0),
	Vector2(661.0, 275.0),
	Vector2(661.0, 318.0),
	Vector2(661.0, 361.0),
	Vector2(661.0, 404.0),
]

const PORTRAIT_NICK_OFFSET: Vector2 = Vector2(45.0, 17.0) # sub_7383B0 (ca_part1.c:669954)
const PORTRAIT_LEVEL_OFFSET: Vector2 = Vector2(71.0, 0.0) # sub_7382DE -> sub_94336A (ca_part2.c:212217, 212229)
const PORTRAIT_LEVEL_ICON_OFFSET: Vector2 = Vector2(76.0, 2.0) # sub_7382DE -> sub_94336A Etc/LevelIcons origin
const PORTRAIT_AVATAR_OFFSET: Vector2 = Vector2(1.0, 1.0) # Portrait/PortraitDie 1:1 anchor inside CPortraitWnd slot (CGameStage_spec.md GS-10)
const QUICK_SLOT_COUNT: int = 6
const QUICK_SLOT_STEP_X: float = 40.0                     # sub_7E979D this[557]=40 (ca_part1.c:828819)
const ACTIVE_ITEM_BOX_POS: Vector2 = Vector2(648.0, 468.0) # sub_7E979D (ca_part1.c:828812)

const COL_NICK_SELF: Color = Color(1.0, 0.92, 0.25)       # dword_EEEBE0
const COL_NICK_ALIVE: Color = Color(1.0, 1.0, 1.0)        # dword_EEEBD8
const COL_NICK_DEAD: Color = Color(0.56, 0.60, 0.66)      # dword_EEEBE4
const COL_COUNT_GOLD: Color = Color(1.0, 0.77, 0.0)       # sub_7EAE1D RGB(255,196,0)
const COL_COUNT_OUTLINE: Color = Color(0.0, 0.235, 0.537) # sub_7EAE1D RGB(0,60,137)

# Exact C multi-glyph banner coordinates (CGOStartGlyph 0x58D084, CGOLoseGlyph 0x584EC1, CGODrawGlyph 0x5851FE, CGOPerfectGlyph 0x5854EE, CGOHurryUpGlyph 0x586C2C)
const GLYPH_POS_START: Array[Vector2] = [
	Vector2(140.0, 249.0),
	Vector2(185.0, 249.0),
	Vector2(231.0, 249.0),
	Vector2(291.0, 249.0),
	Vector2(345.0, 249.0),
	Vector2(397.0, 249.0),
	Vector2(463.0, 249.0),
]
const GLYPH_POS_LOSE: Array[Vector2] = [
	Vector2(90.0, 249.0),
	Vector2(132.0, 249.0),
	Vector2(181.0, 249.0),
	Vector2(244.0, 249.0),
	Vector2(295.0, 249.0),
	Vector2(349.0, 249.0),
	Vector2(404.0, 249.0),
	Vector2(462.0, 249.0),
]
const GLYPH_POS_DRAW: Array[Vector2] = [
	Vector2(178.0, 249.0),
	Vector2(244.0, 249.0),
	Vector2(309.0, 249.0),
	Vector2(374.0, 249.0),
]
const GLYPH_POS_PERFECT: Array[Vector2] = [
	Vector2(91.0, 249.0),
	Vector2(141.0, 249.0),
	Vector2(194.0, 249.0),
	Vector2(243.0, 249.0),
	Vector2(307.0, 249.0),
	Vector2(357.0, 249.0),
	Vector2(405.0, 249.0),
	Vector2(470.0, 249.0),
]
const GLYPH_POS_HURRY_UP: Array[Vector2] = [
	Vector2(162.0, 253.0),
	Vector2(202.0, 253.0),
	Vector2(241.0, 253.0),
	Vector2(281.0, 253.0),
	Vector2(321.0, 253.0),
	Vector2(371.0, 253.0),
	Vector2(403.0, 253.0),
	Vector2(437.0, 253.0),
	Vector2(485.0, 253.0),
]

var game_stage: GameStage = null
var match_ctrl: MatchController = null
var catalog: CatalogDB = null

var _stage_bg_sprite: Sprite2D = null
var _board_root: Node2D = null
var _ground_layer: Node2D = null
var _entity_layer: Node2D = null
var _overlay_layer: Node2D = null
var _dynamic_overlay_drawer: Node2D = null
var _bomber_trail_drawers: Array[Node2D] = []
var _foreground_fx_drawer: Node2D = null
var _hud_layer: CanvasLayer = null

# CGameStage / CNormalGameStrategy authentic HUD nodes
var _map_icon_sprite: Sprite2D = null           # sub_70D6BE @ (23, 5), Game/GameStage_Type_icon (0x6E3AFE)
var _map_theme_sprite: Sprite2D = null          # sub_70D6BE @ (46, 7), Theme/<ThemeKey>
var _map_title_label: Label = null              # sub_70D6BE @ (64, 8)
var _notice_ticker_label: Label = null          # sub_700F05 @ (647, 38, 140, 12)
var _btn_messenger: CACtrlButton = null         # sub_7EA6C9 ID 4003 @ (764, 5)
var _btn_exit: CACtrlButton = null              # sub_7EA6C9 ID 4002 @ (647, 561)

# Match countdown timer sprites (Game/Timer: sub_7E979D, sub_7E8FC9)
var _timer_digits: Array[Sprite2D] = []         # [min_tens, min_ones, sec_tens, sec_ones]
var _timer_colon: Sprite2D = null               # SuperFighter colon frame 10 @ (731, 62)
var _timer_fallback_label: Label = null         # Text-only fallback when Game/Timer PNG absent
var _timer_res: CAImageResource = null

# 8 CPortraitWnd sidebar slots (sub_7382DE, sub_7383B0, sub_738630, sub_7386C0, sub_73A747)
var _portrait_slots: Array[Dictionary] = []
var _portrait_hand_res: CAImageResource = null  # Etc/PortraitHandle (0x73A747)
var _portrait_heart_res: CAImageResource = null # Game/HeartMark (0x73A747)
var _portrait_dead_res: CAImageResource = null  # ConfusedFight/PortraitDieSkelton (0x73A747)
var _level_icons_res: CAImageResource = null    # Etc/LevelIcons (sub_7382DE -> sub_94336A)

# Active Item Box (Game/ItemBox00/01 @ (648, 468), Game/UserItemBox00, Game/UserItemkey00, Game/ItemCount)
var _active_box_bg: Sprite2D = null
var _active_slot_frames: Array[Sprite2D] = []   # [P1, P2] blink highlight Game/UserItemBox00
var _active_slot_icons: Array[Sprite2D] = []    # [P1, P2] centered=false @ (674,548)/(667,549)/(731,549)
var _active_key_bgs: Array[Sprite2D] = []       # [P1, P2] Game/UserItemkey00 frame 3
var _active_key_labels: Array[Sprite2D] = []    # [P1, P2] Game/UserItemkey00 frame 0/1/2
var _active_count_x: Array[Sprite2D] = []       # [P1, P2] Game/ItemCount frame 12 ('x')
var _active_count_digits: Array[Array] = []     # [[tens, ones], [tens, ones]]
var _active_count_fallback: Array[Label] = []   # text-only when Game/ItemCount absent
var _active_blink_ticks: Array[int] = [0, 0]    # sub_7EB1CB this[492 + pidx] = 100, blink (v6/20)%2 == 0
var _last_active_item_sig: Array[String] = ["", ""]
var _last_blink_sim_tick: int = -1
var _item_box_1p_res: CAImageResource = null
var _item_box_2p_res: CAImageResource = null
var _user_item_box_res: CAImageResource = null
var _user_item_key_res: CAImageResource = null
var _item_count_res: CAImageResource = null
# Floating Etc/ItemBox popup toggled with Alt (sub_5B8997 / sub_5B7676 / sub_5B8A8B)
var _popup_item_box_res: CAImageResource = null
var _popup_item_cursor_res: CAImageResource = null
var _popup_item_box_roots: Array[Node2D] = []
var _popup_item_box_bgs: Array[Sprite2D] = []
var _popup_item_box_cursors: Array[Sprite2D] = []
var _popup_item_box_icons: Array[Array] = []

# Bottom Quick-Item Bar (Game/GameStageItem: sub_7EB0F3 bg frames 0/1/2 + sub_7EAE1D keys 1~6)
var _quick_bar_bg_p1: Sprite2D = null           # 1P frame 0 @ (153, 564); 2P frame 1 @ (24, 564)
var _quick_bar_bg_p2: Sprite2D = null           # 2P frame 2 @ (324, 564)
var _quick_slots_p1: Array[Dictionary] = []     # 6 slots
var _quick_slots_p2: Array[Dictionary] = []     # 6 slots (visible in 2P)
var _quick_key_res: CAImageResource = null      # Game/GameStageItem (0xC6BD98)
var _coin_eff_res: CAImageResource = null       # Game/CoinEffImg (CGOCoinEffect sub_57F047/sub_589E96)

# In-game transparent chat overlay (sub_700F05 @ (25, 463, 442, 66))
var _chat_log_label: Label = null

# Authentic in-game stage event banner (Game/Start, Game/HurryUp, Game/Win, Game/Lose, Game/Draw, Game/Perfect)
var _event_banner_holder: Node2D = null
var _stage_clear_holder: Node2D = null
var _stage_clear_timer: float = 0.0
var _stage_glyph_entries: Array[Dictionary] = []
var _stage_glyph_accum: float = 0.0
var _event_banner_glyphs: Array[Sprite2D] = []
var _event_banner_base_pos: Array[Vector2] = []
var _event_banner_res: CAImageResource = null
var _event_banner_timer: float = 0.0
var _event_banner_duration: float = 0.0

var _img_lib: CAImageLib = null
var _static_hud_skins_lib: CAImageLib = null
var _ui_fx_overlay: CAUiFxOverlayView = null
var _rpg_skill_bar: RpgSkillBarView = null
var _result_dlg_view: GameResultDlgView = null
var _antarctic_result_view: AntarcticResultDlgView = null
var _horde_challenge_popup: HordeChallengePopupView = null
var _tracking_arrows_drawer: Node2D = null
var _monster_gage_drawer: Node2D = null
var _boss_hp_hud_drawer: Node2D = null
var _arrow_res_cache: Dictionary = {}
var _gage_res_cache: Dictionary = {}
var _boss_hp_res_cache: Dictionary = {}
var _result_uidialog: UIDialog = null

const RESULT_AUTO_RETURN_SEC: float = 10.0  # Video WWe5SvG6-gI 03:31 -> 03:41 (~2s open + 8s countdown)

var _fx_hurry_30_shown: bool = false
var _fx_hurry_10_shown: bool = false
var _fx_result_banner_shown: bool = false
var _result_dlg_opened: bool = false
var _result_auto_return_timer: float = -1.0
var _deferred_bgm_track: String = ""

var _object_sprites: Dictionary = {}            # Vector2i -> Node2D
var _object_tile_names: Dictionary = {}         # Vector2i -> String
var _ground_nodes: Dictionary = {}              # Vector2i -> Node2D
var _ground_tile_names: Dictionary = {}         # Vector2i -> String
var _bomber_views: Array[GOBomberView] = []
var _bomber_bound_templates: Dictionary = {}    # slot -> String
var _bomb_views: Dictionary = {}                # instance_id -> GOBombView
var _flame_views: Dictionary = {}               # instance_id -> GameObjectView
var _bomb_explosion_views: Dictionary = {}      # instance_id -> GameObjectView
var _item_views: Dictionary = {}                # instance_id -> GameObjectView
var _monster_views: Dictionary = {}             # instance_id -> GameObjectView
var _fx_views: Dictionary = {}                  # instance_id -> GameObjectView
var _kicked_fx_views: Dictionary = {}           # instance_id -> GameObjectView
var _ship_fx_views: Dictionary = {}             # instance_id -> GameObjectView
var _dart_views: Dictionary = {}                # instance_id -> GameObjectView
var _trap_views: Dictionary = {}                # instance_id -> GameObjectView
var _clone_views: Dictionary = {}               # instance_id -> GameObjectView
var _box_views: Dictionary = {}                 # instance_id -> GameObjectView
var _box_peek_sprites: Dictionary = {}          # instance_id -> Sprite2D (scanner preview icon)
var _decorator_views: Dictionary = {}           # instance_id -> GameObjectView
var _ground_anim_keys: Dictionary = {}          # Vector2i -> Vector2i(state, anim_index)
var _static_anim_keys: Dictionary = {}          # Vector2i -> Vector2i(state, anim_index)
var _pet_view: GameObjectView = null
var _scene_built: bool = false


func _ready() -> void:
	_ensure_scene_built()


func _ensure_scene_built() -> void:
	if _scene_built:
		return
	_scene_built = true

	# 1. Stage background sprite (Game/CAStage at 0,0 behind playfield)
	_stage_bg_sprite = Sprite2D.new()
	_stage_bg_sprite.centered = false
	_stage_bg_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_stage_bg_sprite.position = Vector2.ZERO
	_stage_bg_sprite.z_index = -200
	add_child(_stage_bg_sprite)

	# 2. Board root at CGameStage origin (20, 40)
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

	_foreground_fx_drawer = Node2D.new()
	_foreground_fx_drawer.z_index = 2002 # Attached to _board_root so _clear_children(_overlay_layer) never frees it!
	_foreground_fx_drawer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_foreground_fx_drawer.draw.connect(_draw_foreground_fx)
	_board_root.add_child(_foreground_fx_drawer)

	_dynamic_overlay_drawer = Node2D.new()
	_dynamic_overlay_drawer.z_index = -10 # Above ground (-100), behind entities (>= 0)
	_dynamic_overlay_drawer.draw.connect(_draw_dynamic_overlays)
	_board_root.add_child(_dynamic_overlay_drawer)

	# Overhead monster/boss gagebar drawer (0x0075DD0D: Monster/BM00_gagebar, Monster/mon_gagebar)
	_monster_gage_drawer = Node2D.new()
	_monster_gage_drawer.z_index = 2004
	_monster_gage_drawer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_monster_gage_drawer.draw.connect(_draw_monster_gage_bars)
	_board_root.add_child(_monster_gage_drawer)

	# Tracking arrows drawer (sub_7569A4 / sub_7DB8A1: RPG/RPG_ArrowMyTeam, RPG_ArrowSM01, RPG_ArrowBM01)
	_tracking_arrows_drawer = Node2D.new()
	_tracking_arrows_drawer.z_index = 2005
	_tracking_arrows_drawer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_tracking_arrows_drawer.draw.connect(_draw_tracking_arrows)
	_board_root.add_child(_tracking_arrows_drawer)

	# 3. Authentic CGameStage HUD overlay layer
	_build_hud()


func _process(delta: float) -> void:
	if not visible:
		return
	if _stage_clear_holder != null and _stage_clear_holder.visible:
		if not _stage_glyph_entries.is_empty():
			_step_active_stage_glyphs(delta)
		elif _stage_clear_timer > 0.0:
			_stage_clear_timer -= delta
			if _stage_clear_timer <= 0.0:
				_stage_clear_holder.visible = false
	if _result_auto_return_timer > 0.0:
		_result_auto_return_timer -= delta
		if _result_auto_return_timer <= 0.0:
			_result_auto_return_timer = -1.0
			return_to_prepare_requested.emit()
	if _event_banner_holder != null and _event_banner_holder.visible and _event_banner_res != null:
		_event_banner_timer += delta
		for gi in range(_event_banner_glyphs.size()):
			var spr: Sprite2D = _event_banner_glyphs[gi]
			if not spr.visible or gi >= _event_banner_base_pos.size():
				continue
			var base_p: Vector2 = _event_banner_base_pos[gi]
			var local_t: float = _event_banner_timer - float(gi) * 0.035
			var dy: float = 0.0
			if local_t > 0.0 and local_t < 0.24:
				dy = -sin((local_t / 0.24) * PI) * 8.0
			spr.position = Vector2(base_p.x, base_p.y + dy)
		if _event_banner_duration > 0.0 and _event_banner_timer >= _event_banner_duration:
			_event_banner_holder.visible = false


func set_view_active(active: bool) -> void:
	visible = active
	if _hud_layer != null:
		_hud_layer.visible = active
	if not active:
		_close_result_uidialog()
		_result_dlg_opened = false
		_result_auto_return_timer = -1.0
		_deferred_bgm_track = ""
		_stage_glyph_entries.clear()
		if _stage_clear_holder != null:
			_stage_clear_holder.visible = false
		if match_ctrl != null and match_ctrl.game_stage != null:
			match_ctrl.game_stage.match_paused = false
		if _result_dlg_view != null:
			_result_dlg_view.close_result()
		if _event_banner_holder != null:
			_event_banner_holder.visible = false
		if _ui_fx_overlay != null:
			_ui_fx_overlay.clear_all_fx()


func _style_hud_label(lbl: Label, font_size: int, col: Color, outline_col: Color = Color(0.02, 0.14, 0.34), outline_px: int = 2) -> void:
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", col)
	lbl.add_theme_color_override("font_outline_color", outline_col)
	lbl.add_theme_constant_override("outline_size", outline_px)


func _build_hud() -> void:
	_hud_layer = CanvasLayer.new()
	add_child(_hud_layer)

	# --- Top-Left Map Header (CGameStage::DrawMapTitle sub_70D6BE @ L634150-634227) ---
	_map_icon_sprite = Sprite2D.new()
	_map_icon_sprite.centered = false
	_map_icon_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_map_icon_sprite.position = Vector2(23.0, 5.0)
	_hud_layer.add_child(_map_icon_sprite)

	_map_theme_sprite = Sprite2D.new()
	_map_theme_sprite.centered = false
	_map_theme_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_map_theme_sprite.position = Vector2(46.0, 7.0)
	_hud_layer.add_child(_map_theme_sprite)

	_map_title_label = Label.new()
	_map_title_label.position = Vector2(64.0, 8.0)
	_map_title_label.size = Vector2(540.0, 22.0)
	_map_title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_style_hud_label(_map_title_label, 12, Color(1.0, 1.0, 1.0))
	_hud_layer.add_child(_map_title_label)

	# --- Top-Right Notice Strip (sub_700F05 @ L623441: 647, 38, 140, 12) ---
	_notice_ticker_label = Label.new()
	_notice_ticker_label.position = Vector2(647.0, 38.0)
	_notice_ticker_label.size = Vector2(140.0, 18.0)
	_notice_ticker_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_notice_ticker_label.clip_text = true
	_notice_ticker_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_style_hud_label(_notice_ticker_label, 11, Color(1.0, 0.94, 0.56))
	_hud_layer.add_child(_notice_ticker_label)

	# --- Top-Right Messenger Button (sub_7EA6C9 ID 4003 @ (764, 5), GlobalUI/BtMessenger) ---
	_btn_messenger = CACtrlButton.new(CTRL_ID_MESSENGER, Vector2(764.0, 5.0))
	_btn_messenger.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
	_btn_messenger.no_fallback_draw = true
	_btn_messenger.fixed_hitbox_size = Vector2(30.0, 26.0)
	_btn_messenger.hover_sound_wave = "Bt_r_Default"
	_btn_messenger.click_sound_wave = "Bt_c_Pop"
	_btn_messenger.tooltip_text = "Tin nhắn / Bạn bè"
	_btn_messenger.pressed.connect(func() -> void: open_meta_overlay_requested.emit())
	_hud_layer.add_child(_btn_messenger)

	# --- Bottom-Right Exit Button (sub_7EA6C9 ID 4002 @ (647, 561), Game/BtExit, sound 16 = Bt_c_Out) ---
	_btn_exit = CACtrlButton.new(CTRL_ID_EXIT, Vector2(647.0, 561.0))
	_btn_exit.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
	_btn_exit.no_fallback_draw = true
	_btn_exit.fixed_hitbox_size = Vector2(140.0, 32.0)
	_btn_exit.hover_sound_wave = "Bt_r_Default"
	_btn_exit.click_sound_wave = "Bt_c_Out"
	_btn_exit.tooltip_text = "Thoát về phòng chờ"
	_btn_exit.pressed.connect(func() -> void: exit_button_pressed.emit())
	_hud_layer.add_child(_btn_exit)

	# --- Countdown Timer Digits (sub_7E979D @ L828800-828811: Game/Timer) ---
	_timer_digits.clear()
	var norm_timer_pos: Array[Vector2] = [
		Vector2(715.0, 77.0),
		Vector2(729.0, 77.0),
		Vector2(747.0, 77.0),
		Vector2(761.0, 77.0),
	]
	for ti in range(4):
		var dspr := Sprite2D.new()
		dspr.centered = false
		dspr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		dspr.position = norm_timer_pos[ti]
		dspr.visible = false
		_hud_layer.add_child(dspr)
		_timer_digits.append(dspr)

	_timer_colon = Sprite2D.new()
	_timer_colon.centered = false
	_timer_colon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_timer_colon.position = Vector2(731.0, 62.0)
	_timer_colon.visible = false
	_hud_layer.add_child(_timer_colon)

	_timer_fallback_label = Label.new()
	_timer_fallback_label.position = Vector2(704.0, 72.0)
	_timer_fallback_label.size = Vector2(76.0, 22.0)
	_timer_fallback_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_timer_fallback_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_style_hud_label(_timer_fallback_label, 16, Color(1.0, 0.92, 0.28))
	_hud_layer.add_child(_timer_fallback_label)

	# --- 8 Right-Sidebar CPortraitWnd Slots (sub_7E979D @ L828851, CPortraitWnd @ L669839-671830) ---
	_portrait_slots.clear()
	for pi in range(PORTRAIT_SLOT_POS.size()):
		var ppos: Vector2 = PORTRAIT_SLOT_POS[pi]
		var holder := Node2D.new()
		holder.position = ppos
		holder.visible = false
		_hud_layer.add_child(holder)

		var spr_static := Sprite2D.new()
		spr_static.centered = false
		spr_static.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr_static.position = PORTRAIT_AVATAR_OFFSET
		holder.add_child(spr_static)

		var spr_adjust := Sprite2D.new()
		spr_adjust.centered = false
		spr_adjust.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr_adjust.position = PORTRAIT_AVATAR_OFFSET
		holder.add_child(spr_adjust)

		var parts_static: Array[Sprite2D] = [spr_static]
		var parts_adjust: Array[Sprite2D] = [spr_adjust]
		for _part_i in range(1, 3):
			var p_s := Sprite2D.new()
			p_s.centered = false
			p_s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			p_s.position = PORTRAIT_AVATAR_OFFSET
			p_s.visible = false
			holder.add_child(p_s)
			parts_static.append(p_s)

			var p_a := Sprite2D.new()
			p_a.centered = false
			p_a.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			p_a.position = PORTRAIT_AVATAR_OFFSET
			p_a.visible = false
			holder.add_child(p_a)
			parts_adjust.append(p_a)

		var spr_heart := Sprite2D.new()
		spr_heart.centered = false
		spr_heart.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr_heart.position = Vector2(-1.0, -1.0) # sub_73849B @ (x-1, y-1)
		spr_heart.visible = false
		holder.add_child(spr_heart)

		var spr_hand := Sprite2D.new()
		spr_hand.centered = false
		spr_hand.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr_hand.visible = false
		holder.add_child(spr_hand)

		var spr_dead := Sprite2D.new()
		spr_dead.centered = false
		spr_dead.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr_dead.position = Vector2(-5.0, -3.0) # sub_7386C0 @ (x-5, y-3)
		spr_dead.visible = false
		holder.add_child(spr_dead)

		var level_sprites: Array[Sprite2D] = []
		for _li in range(3):
			var lspr := Sprite2D.new()
			lspr.centered = false
			lspr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			lspr.position = PORTRAIT_LEVEL_ICON_OFFSET
			lspr.visible = false
			holder.add_child(lspr)
			level_sprites.append(lspr)

		var nick := Label.new()
		nick.position = ppos + PORTRAIT_NICK_OFFSET
		nick.size = Vector2(72.0, 16.0)
		nick.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nick.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		nick.clip_text = true
		nick.mouse_filter = Control.MOUSE_FILTER_IGNORE
		nick.visible = false
		_style_hud_label(nick, 11, COL_NICK_ALIVE, Color(0.0, 0.0, 0.0), 2)
		_hud_layer.add_child(nick)

		# sub_7382DE -> sub_94336A (ca_part2.c:212217, 212229): player level/rank at (slot_x + 71, slot_y + 0)
		var level_lbl := Label.new()
		level_lbl.position = ppos + PORTRAIT_LEVEL_OFFSET
		level_lbl.size = Vector2(45.0, 16.0)
		level_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		level_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		level_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		level_lbl.visible = false
		_style_hud_label(level_lbl, 10, COL_NICK_ALIVE, Color(0.0, 0.0, 0.0), 2)
		_hud_layer.add_child(level_lbl)

		_portrait_slots.append({
			"holder": holder,
			"static": spr_static,
			"adjust": spr_adjust,
			"parts_static": parts_static,
			"parts_adjust": parts_adjust,
			"level_sprites": level_sprites,
			"heart": spr_heart,
			"hand": spr_hand,
			"dead": spr_dead,
			"nick": nick,
			"level": level_lbl,
		})

	# --- Active Item Box (sub_7E979D @ L828812, sub_7EAAA1 @ L829624, sub_7EB1F2 @ L830096) ---
	_active_box_bg = Sprite2D.new()
	_active_box_bg.centered = false
	_active_box_bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_active_box_bg.position = ACTIVE_ITEM_BOX_POS
	_hud_layer.add_child(_active_box_bg)

	_active_slot_frames.clear()
	_active_slot_icons.clear()
	_active_key_bgs.clear()
	_active_key_labels.clear()
	_active_count_x.clear()
	_active_count_digits.clear()
	_active_count_fallback.clear()

	for pidx in range(2):
		# sub_7EAAA1 draw order: ItemBox -> UserItemBox00 (blink) -> Icon + ItemCount (sub_7EB1F2) -> UserItemkey00 (blink)
		var f_spr := Sprite2D.new()
		f_spr.centered = false
		f_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		f_spr.visible = false
		_hud_layer.add_child(f_spr)
		_active_slot_frames.append(f_spr)

		var i_spr := Sprite2D.new()
		i_spr.centered = false # sub_7EB1F2 @ L830096: sub_A26F80(a2, v6, v7, v30, 0) with native sprite offset
		i_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		i_spr.visible = false
		_hud_layer.add_child(i_spr)
		_active_slot_icons.append(i_spr)

		var cx_spr := Sprite2D.new()
		cx_spr.centered = false
		cx_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		cx_spr.visible = false
		_hud_layer.add_child(cx_spr)
		_active_count_x.append(cx_spr)

		var cd_pair: Array[Sprite2D] = []
		for _di in range(2):
			var cd := Sprite2D.new()
			cd.centered = false
			cd.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			cd.visible = false
			_hud_layer.add_child(cd)
			cd_pair.append(cd)
		_active_count_digits.append(cd_pair)

		var c_lbl := Label.new()
		c_lbl.size = Vector2(36.0, 16.0)
		c_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		c_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c_lbl.visible = false
		_style_hud_label(c_lbl, 11, COL_COUNT_GOLD, COL_COUNT_OUTLINE, 2)
		_hud_layer.add_child(c_lbl)
		_active_count_fallback.append(c_lbl)

		var k_bg := Sprite2D.new()
		k_bg.centered = false
		k_bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		k_bg.visible = false
		_hud_layer.add_child(k_bg)
		_active_key_bgs.append(k_bg)

		var k_lbl := Sprite2D.new()
		k_lbl.centered = false
		k_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		k_lbl.visible = false
		_hud_layer.add_child(k_lbl)
		_active_key_labels.append(k_lbl)

	# --- Bottom Quick-Item Bar (sub_7EB0F3 @ L829950 bg frames 0/1/2 BEFORE sub_7EAE1D 6 slots) ---
	_quick_bar_bg_p1 = Sprite2D.new()
	_quick_bar_bg_p1.centered = false
	_quick_bar_bg_p1.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_quick_bar_bg_p1.visible = false
	_hud_layer.add_child(_quick_bar_bg_p1)

	_quick_bar_bg_p2 = Sprite2D.new()
	_quick_bar_bg_p2.centered = false
	_quick_bar_bg_p2.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_quick_bar_bg_p2.visible = false
	_hud_layer.add_child(_quick_bar_bg_p2)

	_quick_slots_p1.clear()
	_quick_slots_p2.clear()
	for qi in range(QUICK_SLOT_COUNT):
		_quick_slots_p1.append(_create_quick_slot_widgets(0, qi))
		_quick_slots_p2.append(_create_quick_slot_widgets(1, qi))

	# --- In-Game Transparent Chat Log (sub_700F05 @ L623440: 25, 463, 442, 66) ---
	_chat_log_label = Label.new()
	_chat_log_label.position = Vector2(25.0, 463.0)
	_chat_log_label.size = Vector2(442.0, 66.0)
	_chat_log_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_chat_log_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_chat_log_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chat_log_label.visible = false
	_style_hud_label(_chat_log_label, 11, Color(1.0, 1.0, 1.0))
	_hud_layer.add_child(_chat_log_label)

	# --- Authentic Sprite UI FX Overlay ---
	_ui_fx_overlay = CAUiFxOverlayView.new()
	_hud_layer.add_child(_ui_fx_overlay)

	# --- Authentic Stage Event Banner (Game/Start, Game/HurryUp, Game/Win, Game/Lose, Game/Draw, Game/Perfect) ---
	_event_banner_holder = Node2D.new()
	_event_banner_holder.visible = false
	_hud_layer.add_child(_event_banner_holder)

	_stage_clear_holder = Node2D.new()
	_stage_clear_holder.visible = false
	_hud_layer.add_child(_stage_clear_holder)

	# --- RPG / Monster / SnowFight Skill Bar ---
	_rpg_skill_bar = RpgSkillBarView.new()
	_rpg_skill_bar.position = Vector2(24.0, 494.0)
	_rpg_skill_bar.visible = false
	_rpg_skill_bar.skill_cast_requested.connect(_on_rpg_skill_cast)
	_hud_layer.add_child(_rpg_skill_bar)

	# --- Authentic Match Result Dialog (CGameResultRewardDlg / CDlgAIBattleResult / CMonSeason2ResultDlg) ---
	_result_dlg_view = GameResultDlgView.new()
	_result_dlg_view.result_confirmed.connect(func() -> void: return_to_prepare_requested.emit())
	_result_dlg_view.replay_requested.connect(func() -> void: restart_requested.emit())
	_hud_layer.add_child(_result_dlg_view)

	# --- Monster Season 2 Boss HP HUD (CMonSeasonBossHP: icon (208,50), bar (291,81) width 280px) ---
	_boss_hp_hud_drawer = Node2D.new()
	_boss_hp_hud_drawer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_boss_hp_hud_drawer.draw.connect(_draw_boss_hp_hud)
	_hud_layer.add_child(_boss_hp_hud_drawer)

	# --- Antarctic Result & Daily Record Dialogs (CDlgAntarcticResult + CDlgAntarcticDailyRecord, sub_75718C) ---
	_antarctic_result_view = AntarcticResultDlgView.new()
	_antarctic_result_view.confirm_requested.connect(func() -> void: return_to_prepare_requested.emit())
	_hud_layer.add_child(_antarctic_result_view)

	# --- Horde Event Challenge Next Stage Popup (sub_7190C6, Packet 184) ---
	_horde_challenge_popup = HordeChallengePopupView.new()
	_horde_challenge_popup.choice_selected.connect(_on_horde_challenge_choice)
	_hud_layer.add_child(_horde_challenge_popup)


func _create_quick_slot_widgets(player_idx: int, slot_idx: int) -> Dictionary:
	var icon_spr := Sprite2D.new()
	icon_spr.centered = true
	icon_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon_spr.visible = false
	_hud_layer.add_child(icon_spr)

	var key_spr := Sprite2D.new()
	key_spr.centered = false
	key_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	key_spr.visible = false
	_hud_layer.add_child(key_spr)

	var count_lbl := Label.new()
	count_lbl.size = Vector2(24.0, 14.0)
	count_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	count_lbl.visible = false
	_style_hud_label(count_lbl, 10, COL_COUNT_GOLD, COL_COUNT_OUTLINE, 2)
	_hud_layer.add_child(count_lbl)

	var hit_btn := CACtrlButton.new(8200 + player_idx * 10 + slot_idx, Vector2.ZERO)
	hit_btn.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
	hit_btn.no_fallback_draw = true
	hit_btn.fixed_hitbox_size = Vector2(36.0, 32.0)
	hit_btn.hover_sound_wave = "Bt_r_Default"
	hit_btn.click_sound_wave = "Bt_p_Default"
	hit_btn.flat = true
	hit_btn.visible = false
	hit_btn.pressed.connect(func() -> void:
		if match_ctrl != null:
			match_ctrl.use_belt_slot(player_idx, slot_idx)
	)
	_hud_layer.add_child(hit_btn)

	return {
		"icon": icon_spr,
		"key": key_spr,
		"count": count_lbl,
		"btn": hit_btn,
	}


func _load_stage_hud_skins() -> void:
	if _img_lib == null:
		return

	# 1. Stage background (sub_7E9A90 @ L828906, sub_7E6D57 @ L826467)
	var mode_id: int = match_ctrl.ctx.selected_game_mode if (match_ctrl != null and match_ctrl.ctx != null) else 0
	var is_sf: bool = (match_ctrl != null and ("superfighter" in match_ctrl.map_name.to_lower()))
	var bg_cands: Array[String] = ["Game/CAStage"]
	if mode_id == GameplayEnums.EGameMode.MODE_RPG:
		bg_cands = ["RPG/CAStage", "Game/CAStage"]
	elif mode_id == GameplayEnums.EGameMode.MODE_MONSTER_SEASON2:
		bg_cands = ["Game/CAStage_M2", "Game/CAStage"]
	elif is_sf:
		bg_cands = ["Game/CAStage_SuperFighter", "Game/CAStage"]

	var bg_res: CAImageResource = _img_lib.load_sprite_candidates(bg_cands)
	if _stage_bg_sprite != null:
		if bg_res != null and bg_res.is_valid():
			_stage_bg_sprite.texture = bg_res.get_frame_texture(0)
			_stage_bg_sprite.offset = bg_res.get_frame_offset(0)
			_stage_bg_sprite.visible = true
		else:
			_stage_bg_sprite.texture = null
			_stage_bg_sprite.visible = false

	# 2. Authentic CCtrlButton skins (sub_7EA6C9) + 3. Invariant Timer, Portrait overlays, Active Item Box, Quick-Item Keys
	if _static_hud_skins_lib != _img_lib:
		_static_hud_skins_lib = _img_lib
		if _btn_messenger != null:
			_btn_messenger.bind_sprite(_img_lib, ["GlobalUI/BtMessenger", "Game/BtMessenger"], Vector2(764.0, 5.0), "", Vector2(30.0, 26.0), "blue", true)
		if _btn_exit != null:
			_btn_exit.bind_sprite(_img_lib, ["Game/BtExit", "GlobalUI/BtExit"], Vector2(647.0, 561.0), "Thoát", Vector2(140.0, 32.0), "red", true)

		_timer_res = _img_lib.load_sprite_candidates(["Game/Timer"])
		_portrait_hand_res = _img_lib.load_sprite_candidates(["Etc/PortraitHandle"]) # 0x73A747 (0xC57088)
		_portrait_heart_res = _img_lib.load_sprite_candidates(["Game/HeartMark"])    # 0x73A747
		_portrait_dead_res = _img_lib.load_sprite_candidates(["ConfusedFight/PortraitDieSkelton"]) # 0x73A747 (0xC57038)
		_level_icons_res = _img_lib.load_sprite_candidates([LevelIconDrawer.get_sprite_key()])

		_item_box_1p_res = _img_lib.load_sprite_candidates(["Game/ItemBox00"])
		_item_box_2p_res = _img_lib.load_sprite_candidates(["Game/ItemBox01", "Game/ItemBox00"])
		_user_item_box_res = _img_lib.load_sprite_candidates(["Game/UserItemBox00"])
		_user_item_key_res = _img_lib.load_sprite_candidates(["Game/UserItemkey00"]) # 0x7EA6C9 (ca_part1.c:829542)
		_item_count_res = _img_lib.load_sprite_candidates(["Game/ItemCount"])
		_popup_item_box_res = _img_lib.load_sprite_candidates(["Etc/ItemBox"])
		_popup_item_cursor_res = _img_lib.load_sprite_candidates(["Etc/ItemBoxCursor"])
		_quick_key_res = _img_lib.load_sprite_candidates(["Game/GameStageItem"])     # 0x7E979D (0xC6BD98)
		_coin_eff_res = _img_lib.load_sprite_candidates([GOMovingLucciEffect.NUMBER_SPRITE_TPL]) # 0x57F047 Game/CoinEffImg

	# 4. Top-left map mode & theme icons (sub_6E3AFE @ L597483, CGameStage::DrawMapTitle sub_70D6BE @ 0x70D740-0x70D85E)
	var is_monster_hdr: bool = (mode_id == GameplayEnums.EGameMode.MODE_MONSTER or mode_id == GameplayEnums.EGameMode.MODE_MONSTER_SEASON2)
	if _map_icon_sprite != null:
		var m_icon_res: CAImageResource = _img_lib.load_sprite_candidates(["Game/GameStage_Type_icon"])
		if m_icon_res != null and m_icon_res.is_valid():
			var m_frame: int = _resolve_map_type_icon_frame(mode_id)
			m_frame = clampi(m_frame, 0, maxi(m_icon_res.get_frame_count() - 1, 0))
			_map_icon_sprite.texture = m_icon_res.get_frame_texture(m_frame)
			_map_icon_sprite.offset = m_icon_res.get_frame_offset(m_frame)
			_map_icon_sprite.position = Vector2(23.0, 5.0)
			_map_icon_sprite.visible = (_map_icon_sprite.texture != null)
		else:
			_map_icon_sprite.texture = null
			_map_icon_sprite.visible = false

	if _map_theme_sprite != null:
		var map_str: String = match_ctrl.map_name if match_ctrl != null else ""
		var theme_cands: Array[String] = _build_theme_icon_candidates(map_str)
		var t_res: CAImageResource = _img_lib.load_sprite_candidates(theme_cands) if not theme_cands.is_empty() else null
		if not is_monster_hdr and t_res != null and t_res.is_valid():
			var tf: int = 1 if t_res.get_frame_count() > 1 else 0
			_map_theme_sprite.texture = t_res.get_frame_texture(tf)
			_map_theme_sprite.offset = t_res.get_frame_offset(tf)
			_map_theme_sprite.position = Vector2(46.0, 7.0)
			_map_theme_sprite.visible = (_map_theme_sprite.texture != null)
		else:
			_map_theme_sprite.texture = null
			_map_theme_sprite.visible = false


func _resolve_map_type_icon_frame(mode_id: int) -> int:
	# Exact C mapping from sub_6E3AFE (ca_part1.c:597489-597535):
	# default 1; 10->2, 11->3, 12->4, 13->5, 16/32->6, 18/21/25->7
	match mode_id:
		10:
			return 2
		11:
			return 3
		12:
			return 4
		13:
			return 5
		16, 32:
			return 6
		18, 21, 25:
			return 7
		_:
			return 1


func _build_theme_icon_candidates(map_str: String) -> Array[String]:
	var cands: Array[String] = []
	if not map_str.is_empty():
		var minfo: Dictionary = CAOrigUI.get_map_vn_info(map_str)
		var tkey: String = str(minfo.get("theme_key", "")).strip_edges()
		if not tkey.is_empty():
			cands.append("Theme/%s" % tkey)
			var tcap: String = tkey.capitalize()
			if tcap != tkey:
				cands.append("Theme/%s" % tcap)
		var preview: String = str(minfo.get("preview", "")).strip_edges()
		if preview.begins_with("Theme/") and not cands.has(preview):
			cands.append(preview)
	if not cands.has("Theme/ThemeDefault"):
		cands.append("Theme/ThemeDefault")
	return cands


func _resolve_event_banner_positions(cands: Array[String], res: CAImageResource) -> Array[Vector2]:
	var fcnt: int = res.get_frame_count()
	if fcnt <= 1:
		var single_pos: Array[Vector2] = [Vector2(320.0, 280.0)]
		return single_pos
	var primary_key: String = res.resource_path if not res.resource_path.is_empty() else (cands[0] if not cands.is_empty() else "")
	if primary_key == "Game/Start" and fcnt == GLYPH_POS_START.size():
		return GLYPH_POS_START
	if primary_key == "Game/Lose" and fcnt == GLYPH_POS_LOSE.size():
		return GLYPH_POS_LOSE
	if (primary_key == "Game/Draw" or primary_key == "Game/Tie") and fcnt == GLYPH_POS_DRAW.size():
		return GLYPH_POS_DRAW
	if primary_key == "Game/Perfect" and fcnt == GLYPH_POS_PERFECT.size():
		return GLYPH_POS_PERFECT
	if primary_key == "Game/HurryUp" and fcnt == GLYPH_POS_HURRY_UP.size():
		return GLYPH_POS_HURRY_UP
	# Horizontal centered layout fallback for multi-glyph banners (e.g. Game/Win)
	var gap: float = 4.0
	var total_w: float = 0.0
	for i in range(fcnt):
		var t: Texture2D = res.get_frame_texture(i)
		total_w += float(t.get_width()) if t != null else 42.0
		if i > 0:
			total_w += gap
	var out_pos: Array[Vector2] = []
	var cur_x: float = 320.0 - total_w * 0.5
	for i in range(fcnt):
		var t: Texture2D = res.get_frame_texture(i)
		var w: float = float(t.get_width()) if t != null else 42.0
		out_pos.append(Vector2(cur_x, 249.0))
		cur_x += w + gap
	return out_pos


func _load_stage_glyph_sprite(sprite_key: String) -> CAImageResource:
	if _img_lib == null or sprite_key.is_empty():
		return null
	var cands: Array[String] = [sprite_key]
	if sprite_key == "Effect/StartGame":
		cands.append("StageClear/Start")
	var base_name: String = sprite_key.get_file()
	if not base_name.is_empty():
		cands.append("StageClear/%s" % base_name)
	return _img_lib.load_sprite_candidates(cands)


# Authentic C++ glyph renderer for CGOStageClearGlyph / CGOAllClearGlyph / CGOStageStartGlyph / CGOStageChangeGlyph / CStartReady*Image
func play_stage_glyphs(objs: Array[GameObject]) -> void:
	if _stage_clear_holder == null or _img_lib == null:
		return
	for ch: Node in _stage_clear_holder.get_children():
		ch.queue_free()
	_stage_glyph_entries.clear()
	_stage_glyph_accum = 0.0
	if _event_banner_holder != null:
		_event_banner_holder.visible = false

	for obj: GameObject in objs:
		if obj == null:
			continue
		var sprites: Array[Sprite2D] = []
		if obj is GOStageClearGlyph or obj is GOAllClearGlyph or obj is GOStageStartGlyph:
			var slots: Array[Dictionary] = obj.child_slots
			for slot: Dictionary in slots:
				var spr := Sprite2D.new()
				spr.centered = false
				spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				var res: CAImageResource = _load_stage_glyph_sprite(str(slot.get("sprite", "")))
				if res != null and res.is_valid():
					var fi: int = clampi(int(slot.get("frame", 0)), 0, maxi(res.get_frame_count() - 1, 0))
					spr.texture = res.get_frame_texture(fi)
					spr.offset = res.get_frame_offset(fi)
				spr.position = Vector2(float(slot.get("x", 0)) + 20.0, float(slot.get("y", 0)) + 41.0)
				spr.visible = bool(slot.get("active", false))
				_stage_clear_holder.add_child(spr)
				sprites.append(spr)
		elif obj is GOStageChangeGlyph:
			var chg: GOStageChangeGlyph = obj as GOStageChangeGlyph
			# Freeze clock/monsters and defer BGM until CHUẨN BỊ ends (video 01:03->01:05).
			if match_ctrl != null and match_ctrl.game_stage != null:
				match_ctrl.game_stage.match_paused = true
			if match_ctrl != null and match_ctrl.ctx != null and match_ctrl.ctx.sound_man != null:
				if not match_ctrl.ctx.sound_man.bgm_track.is_empty():
					_deferred_bgm_track = match_ctrl.ctx.sound_man.bgm_track
				match_ctrl.ctx.sound_man.stop_bgm()
			var spr := Sprite2D.new()
			spr.centered = false
			spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			var res: CAImageResource = _load_stage_glyph_sprite(chg.sprite_key)
			if res != null and res.is_valid():
				spr.texture = res.get_frame_texture(0)
				spr.offset = res.get_frame_offset(0)
			spr.position = Vector2(float(chg.child_x) + 20.0, float(chg.child_y) + 41.0)
			_stage_clear_holder.add_child(spr)
			sprites.append(spr)
		elif obj is StartReadyImage:
			var rdy: StartReadyImage = obj as StartReadyImage
			var spr := Sprite2D.new()
			spr.centered = false
			spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			var res: CAImageResource = _load_stage_glyph_sprite(rdy.sprite_key)
			if res != null and res.is_valid():
				spr.texture = res.get_frame_texture(0)
				spr.offset = res.get_frame_offset(0)
			spr.position = Vector2(float(rdy.draw_x), float(rdy.draw_y))
			spr.modulate.a = rdy.compute_alpha()
			_stage_clear_holder.add_child(spr)
			sprites.append(spr)
			if rdy.sound_id != -1:
				_emit_stage_glyph_sfx(rdy.sound_id, false)
			_release_stage_intro_pause()
		_stage_glyph_entries.append({"obj": obj, "sprites": sprites, "sfx_played": (obj is StartReadyImage and (obj as StartReadyImage).sound_id != -1)})

	_stage_clear_timer = 0.0
	_stage_clear_holder.position = Vector2.ZERO
	_center_stage_clear_holder_x()
	_stage_clear_holder.visible = not _stage_glyph_entries.is_empty()


func _center_stage_clear_holder_x() -> void:
	if _stage_clear_holder == null or _stage_glyph_entries.is_empty():
		return
	var min_x: float = INF
	var max_x: float = -INF
	for entry: Dictionary in _stage_glyph_entries:
		var sprites: Array[Sprite2D] = entry["sprites"] as Array[Sprite2D]
		for spr: Sprite2D in sprites:
			if spr == null or spr.texture == null:
				continue
			# Ignore off-screen sentinel slots (e.g. CGOStageStartGlyph x=3000)
			if spr.position.x > 1000.0:
				continue
			var left: float = spr.position.x + spr.offset.x
			var right: float = left + float(spr.texture.get_width())
			if left < min_x:
				min_x = left
			if right > max_x:
				max_x = right
	if min_x < max_x:
		# Center within the 600px playfield arena (BOARD_OFFSET.x + 300), not the 800px window with sidebar.
		var arena_center_x: float = BOARD_OFFSET.x + 300.0
		_stage_clear_holder.position.x = roundf(arena_center_x - (min_x + max_x) * 0.5)


func _emit_stage_glyph_sfx(sound_id: int, stop_bgm_first: bool = false) -> void:
	if match_ctrl == null or match_ctrl.ctx == null:
		return
	if stop_bgm_first and match_ctrl.ctx.sound_man != null:
		match_ctrl.ctx.sound_man.stop_bgm()
	if sound_id >= 0:
		match_ctrl.ctx.emit_sound(sound_id)


func _release_stage_intro_pause() -> void:
	if match_ctrl == null or not visible:
		return
	if match_ctrl.game_stage != null and match_ctrl.game_stage.match_paused:
		match_ctrl.game_stage.match_paused = false
	if not _deferred_bgm_track.is_empty() and match_ctrl.ctx != null:
		var bgm_to_play: String = _deferred_bgm_track
		_deferred_bgm_track = ""
		match_ctrl.ctx.request_stage_bgm(bgm_to_play)


func _step_active_stage_glyphs(delta: float) -> void:
	_stage_glyph_accum += delta
	const TICK_SEC: float = 1.0 / 30.0
	while _stage_glyph_accum >= TICK_SEC:
		_stage_glyph_accum -= TICK_SEC
		var any_alive: bool = false
		for entry: Dictionary in _stage_glyph_entries:
			var obj: GameObject = entry["obj"] as GameObject
			var sprites: Array[Sprite2D] = entry["sprites"] as Array[Sprite2D]
			if obj == null or not obj.is_valid:
				for s: Sprite2D in sprites:
					s.visible = false
				continue
			if obj is GOStageClearGlyph or obj is GOAllClearGlyph or obj is GOStageStartGlyph:
				obj.step_glyph()
				# Unpause immediately when "BẮT ĐẦU !!" appears (glyph_state == 5) instead of after it flies off.
				if obj is GOStageStartGlyph and (obj as GOStageStartGlyph).glyph_state >= 5:
					_release_stage_intro_pause()
				if (obj is GOStageClearGlyph or obj is GOAllClearGlyph) and obj.sound_played and not bool(entry["sfx_played"]):
					entry["sfx_played"] = true
					_emit_stage_glyph_sfx(GOStageClearGlyph.SOUND_CLEAR_SFX, true)
				var slots: Array[Dictionary] = obj.child_slots
				for i: int in range(mini(sprites.size(), slots.size())):
					sprites[i].position = Vector2(float(slots[i]["x"]) + 20.0, float(slots[i]["y"]) + 41.0)
					sprites[i].visible = obj.is_valid and bool(slots[i]["active"])
			elif obj is GOStageChangeGlyph:
				var chg: GOStageChangeGlyph = obj as GOStageChangeGlyph
				chg.step_glyph()
				if chg.sound_played and not bool(entry["sfx_played"]):
					entry["sfx_played"] = true
					_emit_stage_glyph_sfx(GOStageChangeGlyph.SOUND_CHANGE_SFX, false)
				if not sprites.is_empty():
					sprites[0].position = Vector2(float(chg.child_x) + 20.0, float(chg.child_y) + 41.0)
					sprites[0].visible = chg.is_valid
			elif obj is StartReadyImage:
				var rdy: StartReadyImage = obj as StartReadyImage
				rdy.step_ready()
				if not sprites.is_empty():
					sprites[0].modulate.a = rdy.compute_alpha()
					sprites[0].visible = rdy.is_valid
			if obj.is_valid:
				any_alive = true
		if not any_alive:
			var was_stage_change: bool = false
			var was_stage_start: bool = false
			for entry: Dictionary in _stage_glyph_entries:
				if entry["obj"] is GOStageChangeGlyph:
					was_stage_change = true
				elif entry["obj"] is GOStageStartGlyph or entry["obj"] is StartReadyImage:
					was_stage_start = true
			_stage_glyph_entries.clear()
			_stage_clear_holder.visible = false
			if was_stage_change and visible and match_ctrl != null:
				if match_ctrl.monster_component == match_ctrl.stage_clear_component and match_ctrl.stage_clear_component != null:
					play_stage_glyphs(match_ctrl.stage_clear_component.spawn_stage_start_glyphs(match_ctrl.match_map_theme_id))
					return
				was_stage_start = true
			if was_stage_start and visible and match_ctrl != null:
				_release_stage_intro_pause()
				return
			break


# Thin wrapper kept for callers; delegates to authentic C++ glyph objects (sub_58772A / sub_5872E6 / sub_586F9B)
func show_stage_clear_banner(is_end: bool, stage_num: int, effect_sprite: String = "", _duration_sec: float = 1.6) -> void:
	var objs: Array[GameObject] = []
	if is_end:
		if match_ctrl != null and match_ctrl.stage_clear_component != null and match_ctrl.stage_clear_component.is_final_stage:
			var ac := GOAllClearGlyph.new()
			ac.play_all_clear()
			objs.append(ac)
		else:
			var cl := GOStageClearGlyph.new(maxi(stage_num - 1, 0))
			cl.play_stage_clear(stage_num)
			objs.append(cl)
	else:
		if not effect_sprite.is_empty():
			var chg := GOStageChangeGlyph.new()
			chg.init_for_map(match_ctrl.match_map_theme_id if match_ctrl != null else 0)
			objs.append(chg)
		else:
			var st := GOStageStartGlyph.new(maxi(stage_num - 1, 0), 0, 0)
			st.play_stage_start(stage_num)
			objs.append(st)
	play_stage_glyphs(objs)


func _play_event_banner(cands: Array[String], duration_sec: float = 1.6) -> void:
	if _event_banner_holder == null or _img_lib == null:
		return
	var res: CAImageResource = _img_lib.load_sprite_candidates(cands)
	if res == null or not res.is_valid():
		_event_banner_holder.visible = false
		return
	_event_banner_res = res
	_event_banner_timer = 0.0
	_event_banner_duration = duration_sec

	var fcnt: int = res.get_frame_count()
	var is_single: bool = (fcnt <= 1)
	var positions: Array[Vector2] = _resolve_event_banner_positions(cands, res)
	_event_banner_base_pos.clear()

	while _event_banner_glyphs.size() < fcnt:
		var g_spr := Sprite2D.new()
		g_spr.centered = false
		g_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_event_banner_holder.add_child(g_spr)
		_event_banner_glyphs.append(g_spr)

	for i in range(_event_banner_glyphs.size()):
		var spr: Sprite2D = _event_banner_glyphs[i]
		if i < fcnt:
			var tex: Texture2D = res.get_frame_texture(i)
			var pos: Vector2 = positions[i] if i < positions.size() else Vector2(320.0, 249.0)
			_event_banner_base_pos.append(pos)
			spr.centered = is_single
			spr.texture = tex
			spr.offset = Vector2.ZERO if is_single else res.get_frame_offset(i)
			spr.position = pos
			spr.visible = (tex != null)
		else:
			spr.visible = false
	_event_banner_holder.visible = true


func bind_game_stage(p_stage: GameStage, p_catalog: CatalogDB) -> void:
	_ensure_scene_built()
	game_stage = p_stage
	if p_stage != null:
		if _chat_log_label != null:
			_chat_log_label.position = Vector2(p_stage.chat_rect.position)
			_chat_log_label.size = Vector2(p_stage.chat_rect.size)
		if _notice_ticker_label != null:
			_notice_ticker_label.position = Vector2(p_stage.notice_rect.position)
			_notice_ticker_label.size = Vector2(p_stage.notice_rect.size)
	_bind_match_internal(p_stage.get_match_controller() if p_stage != null else null, p_catalog)


func bind_match(p_match: MatchController, p_catalog: CatalogDB) -> void:
	if p_match != null and p_match.game_stage != null:
		bind_game_stage(p_match.game_stage, p_catalog)
		return
	game_stage = null
	_bind_match_internal(p_match, p_catalog)


func _bind_match_internal(p_match: MatchController, p_catalog: CatalogDB) -> void:
	_ensure_scene_built()
	_close_result_uidialog()
	_result_dlg_opened = false
	if _result_dlg_view != null:
		_result_dlg_view.close_result()
	if _antarctic_result_view != null:
		_antarctic_result_view.close_dialog()
	if _horde_challenge_popup != null:
		_horde_challenge_popup.close_popup()
	if match_ctrl != null and match_ctrl.horde_challenge_prompt_requested.is_connected(_on_horde_challenge_prompt_requested):
		match_ctrl.horde_challenge_prompt_requested.disconnect(_on_horde_challenge_prompt_requested)
	match_ctrl = p_match
	catalog = p_catalog
	_img_lib = catalog.get_shared_image_lib() if catalog != null else (_img_lib if _img_lib != null else CAImageLib.new(null))
	_arrow_res_cache.clear()
	_boss_hp_res_cache.clear()
	_active_blink_ticks = [0, 0]
	_last_active_item_sig = ["", ""]
	_last_blink_sim_tick = -1

	_load_stage_hud_skins()

	if _ui_fx_overlay != null:
		_ui_fx_overlay.bind_image_lib(_img_lib)
		_ui_fx_overlay.clear_all_fx()
	if _rpg_skill_bar != null:
		_rpg_skill_bar.bind_image_lib(_img_lib)
	if _result_dlg_view != null:
		_result_dlg_view.bind_image_lib(_img_lib)
	if _antarctic_result_view != null:
		_antarctic_result_view.bind_image_lib(_img_lib)

	_fx_hurry_30_shown = false
	_fx_hurry_10_shown = false
	_fx_result_banner_shown = false

	if _rpg_skill_bar != null:
		var mode_id2: int = match_ctrl.ctx.selected_game_mode if (match_ctrl != null and match_ctrl.ctx != null) else 0
		# @c_ref: CGameStage::sub_70139A (ca_part1.c:623554 / code_0310.c): only MODE_RPG (17) creates RPG HUD/windows.
		var show_skill_bar: bool = (
			mode_id2 == GameplayEnums.EGameMode.MODE_RPG
			or mode_id2 == GameplayEnums.EGameMode.MODE_SNOWBALL_FIGHT
		)
		_rpg_skill_bar.visible = show_skill_bar

	if match_ctrl != null:
		if not match_ctrl.horde_challenge_prompt_requested.is_connected(_on_horde_challenge_prompt_requested):
			match_ctrl.horde_challenge_prompt_requested.connect(_on_horde_challenge_prompt_requested)
		if match_ctrl.monster_component == match_ctrl.stage_clear_component and match_ctrl.stage_clear_component != null:
			# Play CHUẨN BỊ on every stage (including Stage 1), freezing clock/monsters & deferring BGM until BẮT ĐẦU !!
			var chg_intro: GOStageChangeGlyph = match_ctrl.stage_clear_component.spawn_stage_change_glyph(
				match_ctrl.match_map_theme_id,
				match_ctrl.current_stage_idx,
				match_ctrl.stage_clear_component.is_final_stage
			)
			play_stage_glyphs([chg_intro])
		elif match_ctrl.game_stage != null and "game_component" in match_ctrl.game_stage and match_ctrl.game_stage.get("game_component") is SnowBearComponent:
			play_stage_glyphs((match_ctrl.game_stage.get("game_component") as SnowBearComponent).spawn_stage_start_glyphs())
		else:
			var start_banners: Array[String] = ["Game/Start"]
			if match_ctrl.monster_component == match_ctrl.mon_s2_component and match_ctrl.mon_s2_component != null:
				start_banners = match_ctrl.mon_s2_component.get_start_banner_candidates()
			_play_event_banner(start_banners, 1.35)

	_rebuild_scene_nodes()
	sync_from_sim(0)


func _open_result_uidialog() -> void:
	if _result_uidialog != null or match_ctrl == null or match_ctrl.ctx == null or match_ctrl.ctx.window_man == null:
		return
	if match_ctrl.ai_battle_result_dlg != null:
		_result_uidialog = match_ctrl.ai_battle_result_dlg
	elif match_ctrl.antarctic_result_dlg != null:
		_result_uidialog = match_ctrl.antarctic_result_dlg
	elif match_ctrl.mon_s2_result_dlg != null:
		_result_uidialog = match_ctrl.mon_s2_result_dlg
	elif match_ctrl.result_reward_dlg != null:
		_result_uidialog = match_ctrl.result_reward_dlg
	else:
		var fallback_dlg := GameResultRewardDlg.new(0, {
			"result_code": match_ctrl.game_stage.game_result,
			"result_sub_code": 0,
			"player_count": 1,
			"server_rewards": [{}],
		})
		fallback_dlg.open_reward_dialog()
		_result_uidialog = fallback_dlg
	match_ctrl.ctx.window_man.push_dialog(_result_uidialog)


func _close_result_uidialog() -> void:
	if _result_uidialog != null and match_ctrl != null and match_ctrl.ctx != null and match_ctrl.ctx.window_man != null:
		_result_uidialog.close()
		match_ctrl.ctx.window_man.pop_dialog(_result_uidialog)
	_result_uidialog = null


func _clear_children(node: Node) -> void:
	if node == null:
		return
	for ch: Node in node.get_children():
		ch.queue_free()


func _rebuild_scene_nodes() -> void:
	_ensure_scene_built()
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
	_bomb_explosion_views.clear()
	_item_views.clear()
	_monster_views.clear()
	_fx_views.clear()
	_kicked_fx_views.clear()
	_ship_fx_views.clear()
	_dart_views.clear()
	_trap_views.clear()
	_clone_views.clear()
	_box_views.clear()
	for old_pk in _box_peek_sprites.values():
		var pk_spr: Sprite2D = old_pk as Sprite2D
		if pk_spr != null:
			pk_spr.queue_free()
	_box_peek_sprites.clear()
	_decorator_views.clear()
	_ground_anim_keys.clear()
	_static_anim_keys.clear()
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
		for gt_key in match_ctrl.ground_tiles.keys():
			var gt: GOTileGround = match_ctrl.ground_tiles[gt_key] as GOTileGround
			if gt != null and not gt.template_name.is_empty():
				catalog.bind_game_object(gt, gt.template_name)
				gt.is_single_static_frame = _get_obj_state_frame_count(gt, 0) <= 1
		for st_key in match_ctrl.static_tiles.keys():
			var st: GOTileStatic = match_ctrl.static_tiles[st_key] as GOTileStatic
			if st != null and not st.template_name.is_empty():
				catalog.bind_game_object(st, st.template_name)
		for fb_key in match_ctrl.fixed_boxes.keys():
			var fb: GOTileBoxFixed = match_ctrl.fixed_boxes[fb_key] as GOTileBoxFixed
			if fb != null and not fb.template_name.is_empty():
				catalog.bind_game_object(fb, fb.template_name)
		for mb_key in match_ctrl.movable_boxes.keys():
			var mb: GOTileMoveAbleBox = match_ctrl.movable_boxes[mb_key] as GOTileMoveAbleBox
			if mb != null and not mb.template_name.is_empty():
				catalog.bind_game_object(mb, mb.template_name)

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

			var g_node: Node2D = _create_tile_visual(gid, c, r)
			_ground_layer.add_child(g_node)
			_ground_nodes[cp] = g_node
			_ground_tile_names[cp] = gname

			if oid >= 0 and ttype != MapEnums.ETileType.TILE_GROUND and ttype != MapEnums.ETileType.TILE_BOX and ttype != MapEnums.ETileType.TILE_DECORATOR:
				var o_node: Node2D = _create_tile_visual(oid, c, r)
				if ttype == MapEnums.ETileType.TILE_PASSABLE:
					var pt_layer: GOTilePassable = match_ctrl.passable_tiles.get(cp, null) as GOTilePassable
					if pt_layer != null and (pt_layer.has_opaque_cover or not pt_layer.draw_under_entities):
						o_node.z_index = r * TILE_PX + 39
						_entity_layer.add_child(o_node)
					else:
						o_node.z_index = -50
						_entity_layer.add_child(o_node)
				else:
					o_node.z_index = r * TILE_PX + 39
					_entity_layer.add_child(o_node)
				_object_sprites[cp] = o_node
				_object_tile_names[cp] = oname

	for bi in range(match_ctrl.bombers.size()):
		var b: GOBomber = match_ctrl.bombers[bi]
		if b.avatar_prefix.is_empty():
			b.set_char_id_and_avatar(b.char_id, b.team_color)
		if catalog != null and not b.template_name.is_empty():
			catalog.bind_game_object(b, b.template_name)
		if b is GOGameBomber and catalog != null:
			var gb: GOGameBomber = b as GOGameBomber
			if gb.overhead_indicator != null and not gb.overhead_indicator.template_name.is_empty():
				catalog.bind_game_object(gb.overhead_indicator, gb.overhead_indicator.template_name)
		_bomber_bound_templates[bi] = b.template_name
		var bv := GOBomberView.new()
		_entity_layer.add_child(bv)
		bv.bind_bomber(b, catalog)
		_bomber_views.append(bv)

	if match_ctrl.local_pet != null and match_ctrl.local_pet.is_valid:
		_ensure_pet_view()


func _get_obj_state_frame_count(obj: GameObject, st_idx: int) -> int:
	if obj == null or st_idx < 0 or st_idx >= obj._template_states.size():
		return 0
	var st_entry: Variant = obj._template_states[st_idx]
	if not (st_entry is Dictionary):
		return 0
	var frs: Variant = (st_entry as Dictionary).get("frames", [])
	return (frs as Array).size() if (frs is Array) else 0


func _create_tile_visual(oid: int, col: int, row: int) -> Node2D:
	# Authentic tile sprite lookup via CatalogDB; graceful empty Node2D when unpacked PNGs are absent (AGENTS.md).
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

	var empty_holder := Node2D.new()
	empty_holder.position = Vector2(anchor.x, anchor.y)
	return empty_holder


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
		if catalog != null and not obj.template_name.is_empty() and (not pool.has(oid) or obj._template_states.is_empty()):
			catalog.bind_game_object(obj, obj.template_name)
		if not pool.has(oid):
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
	_ensure_scene_built()

	var shake: Vector2i = match_ctrl.game_stage.shake_offset
	if _board_root != null:
		_board_root.position = BOARD_OFFSET + Vector2(shake.x, shake.y)

	# 1. Boxes (GOTileBoxFixed / GOTileMoveAbleBox) + Decorators + Static/Passable tiles
	var box_objs: Array[GOTileBox] = match_ctrl.get_all_box_objects()
	_sync_object_view_pool(_box_views, box_objs, elapsed_ms)
	var active_peek_ids: Dictionary = {}
	for box_obj: GOTileBox in box_objs:
		var bid: int = box_obj.get_instance_id()
		var bv: GameObjectView = _box_views.get(bid, null) as GameObjectView
		var occluded: bool = false
		if box_obj is GOTileMoveAbleBox:
			var mb: GOTileMoveAbleBox = box_obj as GOTileMoveAbleBox
			occluded = mb.is_valid and mb.is_occluded_by_passable()
			if bv != null and occluded:
				bv.visible = false
		# @c_ref: 0x005BF314 / 0x005C0C2E — Draw hidden item preview over box when peek_phase is 1 or 2.
		var show_peek: bool = (
			catalog != null
			and not occluded
			and box_obj.is_valid
			and not box_obj.broken
			and (box_obj.peek_phase == 1 or box_obj.peek_phase == 2)
			and box_obj.item_drop_slot_id != -1
			and box_obj.item_type_id != -1
			and box_obj.item_preview_icon_id != 0
		)
		if show_peek:
			var pk_tpl: String = str(box_obj.get_meta("hidden_item_name", ""))
			if pk_tpl.is_empty():
				pk_tpl = match_ctrl._resolve_item_template_name(box_obj.item_type_id, "")
			var pk_vis: Dictionary = catalog.get_frame_visual(pk_tpl, 0, 0)
			if not pk_vis.is_empty() and pk_vis.get("texture", null) != null:
				active_peek_ids[bid] = true
				var pk_spr: Sprite2D = _box_peek_sprites.get(bid, null) as Sprite2D
				if pk_spr == null:
					pk_spr = Sprite2D.new()
					pk_spr.centered = false
					pk_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
					_entity_layer.add_child(pk_spr)
					_box_peek_sprites[bid] = pk_spr
				pk_spr.texture = pk_vis.get("texture", null) as Texture2D
				pk_spr.offset = pk_vis.get("offset", Vector2.ZERO) as Vector2
				pk_spr.position = Vector2(box_obj.pos_x, box_obj.pos_y)
				pk_spr.z_index = (bv.z_index + 1) if bv != null else 1
				pk_spr.modulate.a = clampf(float(8 * mini(box_obj.peek_alpha_step, GOTileBox.PEEK_MAX_ALPHA_STEP)) / 255.0, 0.0, 1.0)
				pk_spr.visible = true
	for pk_id in _box_peek_sprites.keys():
		if not active_peek_ids.has(pk_id):
			var old_pk_spr: Sprite2D = _box_peek_sprites[pk_id] as Sprite2D
			if old_pk_spr != null:
				old_pk_spr.queue_free()
			_box_peek_sprites.erase(pk_id)
	_sync_object_view_pool(_decorator_views, match_ctrl.decorator_tiles, elapsed_ms)

	var grid: TileGrid = match_ctrl.tile_grid
	for cell_pos in _object_sprites.keys():
		var cp: Vector2i = cell_pos as Vector2i
		var node: Node2D = _object_sprites[cp] as Node2D
		if node == null:
			continue
		var ttype: int = grid.get_tile_type(cp.x, cp.y)
		node.visible = (ttype != MapEnums.ETileType.TILE_GROUND) and (ttype != MapEnums.ETileType.TILE_PASSABLE or match_ctrl.passable_tiles.has(cp))
		if not node.visible:
			continue
		if ttype == MapEnums.ETileType.TILE_PASSABLE or (ttype == MapEnums.ETileType.TILE_BOX and match_ctrl.passable_tiles.has(cp)):
			var pt: GOTilePassable = match_ctrl.passable_tiles.get(cp, null) as GOTilePassable
			# @c_ref: 0x005BEF4E CGOTilePassable::Draw — matches CGOTileFixed::Draw with no alpha fade override.
			node.modulate.a = 1.0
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
				var st_obj: GOTileStatic = match_ctrl.static_tiles.get(cp, null) as GOTileStatic
				if st_obj != null and not st_obj.template_name.is_empty() and _get_obj_state_frame_count(st_obj, st_obj.state) > 1:
					var sk := Vector2i(st_obj.state, st_obj.anim_index)
					if _static_anim_keys.get(cp, Vector2i(-1, -1)) != sk:
						_static_anim_keys[cp] = sk
						var svis: Dictionary = catalog.get_frame_visual(st_obj.template_name, st_obj.state, st_obj.anim_index)
						if not svis.is_empty() and svis.get("texture", null) != null:
							(node as Sprite2D).texture = svis.get("texture", null) as Texture2D
							(node as Sprite2D).offset = svis.get("offset", Vector2.ZERO) as Vector2

		var anc: Vector2i = TileGrid.grid_to_pixel_anchor(cp.x, cp.y)
		node.position = Vector2(anc.x, anc.y)

	# 2. Multi-frame GOTileGround animations (including PinGround01 and animated floors)
	if catalog != null:
		for gt_key in match_ctrl.ground_tiles.keys():
			var gp: Vector2i = gt_key as Vector2i
			var gt_obj: GOTileGround = match_ctrl.ground_tiles[gp] as GOTileGround
			if gt_obj == null or gt_obj.is_single_static_frame or gt_obj.template_name.is_empty():
				continue
			var gnode2: Node2D = _ground_nodes.get(gp, null) as Node2D
			if gnode2 is Sprite2D:
				var gk := Vector2i(gt_obj.state, gt_obj.anim_index)
				if _ground_anim_keys.get(gp, Vector2i(-1, -1)) != gk:
					_ground_anim_keys[gp] = gk
					var gt_vis: Dictionary = catalog.get_frame_visual(gt_obj.template_name, gt_obj.state, gt_obj.anim_index)
					if not gt_vis.is_empty() and gt_vis.get("texture", null) != null:
						(gnode2 as Sprite2D).texture = gt_vis.get("texture", null) as Texture2D
						(gnode2 as Sprite2D).offset = gt_vis.get("offset", Vector2.ZERO) as Vector2

	# 3. Sync Bombers (GOBomberView owns mounted GOShip, trapped GOBubble, CharDeco, and GOIdTag in exact C sub_5A700B order!)
	for i in range(mini(match_ctrl.bombers.size(), _bomber_views.size())):
		var b_sim: GOBomber = match_ctrl.bombers[i]
		if catalog != null and not b_sim.template_name.is_empty():
			if str(_bomber_bound_templates.get(i, "")) != b_sim.template_name:
				b_sim.set_char_id_and_avatar(b_sim.char_id, b_sim.team_color)
				catalog.bind_game_object(b_sim, b_sim.template_name)
				_bomber_bound_templates[i] = b_sim.template_name
		var b_view: GOBomberView = _bomber_views[i]
		b_view.is_ally_of_local_viewer = match_ctrl.is_slot_ally_of_local_viewer(i)
		b_view.is_water_stealth = match_ctrl.is_bomber_water_stealth(i)
		var bub: GOBubble = match_ctrl.bubbles.get(i, null) as GOBubble
		if bub != null and catalog != null and bub._template_states.is_empty() and not bub.template_name.is_empty():
			catalog.bind_game_object(bub, bub.template_name)
		b_view.bound_bubble = bub
		b_view.bound_id_tag = match_ctrl.id_tags[i] if i < match_ctrl.id_tags.size() else null
		b_view.sync_from_sim(elapsed_ms)
		if match_ctrl.is_bomber_hidden_from_local_viewer(i):
			b_view.visible = false

	# 4. Sync Active Bombs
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
		var hidden_in_cover: bool = match_ctrl.is_bomb_hidden_at(bomb.grid_col, bomb.grid_row)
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

	# 5. Sync Flames, BombExplosions, Items, FX, Darts, Traps, Clones, Monsters, Pet
	var is_rpg_mode: bool = (match_ctrl.ctx != null and match_ctrl.ctx.selected_game_mode == GameplayEnums.EGameMode.MODE_RPG)
	for fl: GOFlame in match_ctrl.flames:
		if fl != null and fl.is_valid:
			fl.prepare_render(is_rpg_mode, not match_ctrl.is_flame_hidden_at(fl.grid_col, fl.grid_row))
	_sync_object_view_pool(_flame_views, match_ctrl.flames, elapsed_ms)
	for fl2: GOFlame in match_ctrl.flames:
		if fl2 == null or not fl2.is_valid:
			continue
		var fv: GameObjectView = _flame_views.get(fl2.get_instance_id(), null) as GameObjectView
		if fv != null:
			fv.visible = fl2.has_active_visible_layer() and not match_ctrl.is_flame_hidden_at(fl2.grid_col, fl2.grid_row)
	_sync_object_view_pool(_bomb_explosion_views, match_ctrl.bomb_explosion_effects, elapsed_ms)
	_sync_object_view_pool(_item_views, match_ctrl.field_item_objs, elapsed_ms)
	for it_dict: Dictionary in match_ctrl.field_items:
		var it_o: GOItem = it_dict.get("obj", null) as GOItem
		if it_o != null and _item_views.has(it_o.get_instance_id()):
			if it_o.state != -1 and match_ctrl.is_item_hidden_at(int(it_dict["col"]), int(it_dict["row"])):
				(_item_views[it_o.get_instance_id()] as GameObjectView).visible = false
	_sync_object_view_pool(_fx_views, match_ctrl.active_effects, elapsed_ms)
	_sync_object_view_pool(_kicked_fx_views, match_ctrl.kicked_object_effects, elapsed_ms)
	var active_ship_effects: Array = []
	for b_se: GOBomber in match_ctrl.bombers:
		if b_se != null and b_se.is_mounted_ship and b_se.ship != null and b_se.ship.is_valid:
			if b_se.ship.ship_effect != null and b_se.ship.ship_effect.is_valid:
				active_ship_effects.append(b_se.ship.ship_effect)
	_sync_object_view_pool(_ship_fx_views, active_ship_effects, elapsed_ms)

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
		for m: GONpcObject in match_ctrl.monster_component.monsters:
			if m == null:
				continue
			var mv: GameObjectView = _monster_views.get(m.get_instance_id(), null) as GameObjectView
			if mv != null:
				var hf: int = (m as GONpcBasicMon).hit_flash_ticks if m is GONpcBasicMon else 0
				if hf > 0:
					mv.modulate = Color(1.0, 0.45, 0.45, 0.85) if (hf % 4) < 2 else Color(1.0, 1.0, 1.0, 1.0)
				else:
					mv.modulate = Color.WHITE
	elif not _monster_views.is_empty():
		_sync_object_view_pool(_monster_views, [], elapsed_ms)

	if match_ctrl.local_pet != null and match_ctrl.local_pet.is_valid:
		_ensure_pet_view()
		if _pet_view != null:
			_pet_view.sync_from_sim(elapsed_ms)
			var pcell: Vector2i = TileGrid.pixel_to_grid(match_ctrl.local_pet.pos_x + 20, match_ctrl.local_pet.pos_y - 19)
			if match_ctrl.is_cell_hidden_from_local_viewer(pcell.x, pcell.y):
				_pet_view.visible = false
	elif _pet_view != null:
		_pet_view.visible = false

	if catalog != null:
		for ie: GOItemEffect in match_ctrl.item_effects:
			if ie != null and ie.is_valid and not ie.template_name.is_empty() and ie._template_states.is_empty():
				catalog.bind_game_object(ie, ie.template_name)

	if _dynamic_overlay_drawer != null:
		_dynamic_overlay_drawer.queue_redraw()
	_sync_bomber_trail_drawers()
	if _foreground_fx_drawer != null:
		_foreground_fx_drawer.queue_redraw()
	if _tracking_arrows_drawer != null:
		_tracking_arrows_drawer.queue_redraw()
	if _monster_gage_drawer != null:
		_monster_gage_drawer.queue_redraw()
	if _boss_hp_hud_drawer != null:
		_boss_hp_hud_drawer.queue_redraw()
	_sync_fx_layers()
	_sync_hud()


func _sync_bomber_trail_drawers() -> void:
	if match_ctrl == null or _board_root == null:
		return
	var count: int = match_ctrl.bombers.size()
	while _bomber_trail_drawers.size() < count:
		var idx: int = _bomber_trail_drawers.size()
		var d := Node2D.new()
		d.z_index = -10
		d.draw.connect(func() -> void: _draw_bomber_trail_layer(idx, d))
		_board_root.add_child(d)
		_bomber_trail_drawers.append(d)
	for i in range(_bomber_trail_drawers.size()):
		var d: Node2D = _bomber_trail_drawers[i]
		if i < count:
			var b: GOBomber = match_ctrl.bombers[i]
			if b != null and not b.is_dead and b.is_valid and not match_ctrl.is_bomber_hidden_from_local_viewer(i):
				d.visible = true
				# Draw right behind the bomber so tiles above do not clip the trail, while rows below still occlude it.
				d.z_index = b.pos_y + b.draw_z_bias - 1
				d.queue_redraw()
			else:
				d.visible = false
		else:
			d.visible = false


func _draw_dynamic_overlays() -> void:
	# Floor MotionBlur/* effects only (footprints/stars stay above ground, behind entities).
	if match_ctrl == null or _dynamic_overlay_drawer == null or catalog == null:
		return
	for i in range(match_ctrl.bombers.size()):
		var b: GOBomber = match_ctrl.bombers[i]
		if b == null or b.is_dead or not b.is_valid:
			continue
		if match_ctrl.is_bomber_hidden_from_local_viewer(i):
			continue
		_draw_floor_blur_for_bomber(b)


func _draw_bomber_trail_layer(bomber_idx: int, drawer: Node2D) -> void:
	if match_ctrl == null or catalog == null or bomber_idx < 0 or bomber_idx >= match_ctrl.bombers.size():
		return
	var b: GOBomber = match_ctrl.bombers[bomber_idx]
	if b == null or b.is_dead or not b.is_valid or match_ctrl.is_bomber_hidden_from_local_viewer(bomber_idx):
		return
	_draw_motion_blur_for_bomber(b, drawer)


func _draw_foreground_fx() -> void:
	# Foreground board FX layer (z=2000, above bombers/tiles):
	# 1. CGOCoinEffect / 3-coin / CGOCoinEffect5 (sub_589E96, sub_58A09F, sub_58A1E4): Game/CoinEffImg digits + Item/Lucci coins
	# 2. CGOItemEffect (sub_587F87): reward aura + bouncing item icon
	if match_ctrl == null or _foreground_fx_drawer == null:
		return
	_draw_moving_lucci_effects()
	_draw_item_pickup_effects()


# @c_ref: CGONpcBasicMon::DrawGageBar (0x0075DD0D) / ShouldDrawGageBar (0x0075E08A)
func _draw_monster_gage_bars() -> void:
	if match_ctrl == null or _monster_gage_drawer == null or match_ctrl.monster_component == null:
		return
	if not match_ctrl.monster_component.enabled:
		return
	for m: GONpcObject in match_ctrl.monster_component.monsters:
		if not (m is GONpcBasicMon) or m == null or not m.is_valid:
			continue
		var bm: GONpcBasicMon = m as GONpcBasicMon
		var spec: Dictionary = bm.get_gage_bar_draw_spec()
		if not spec.is_empty():
			var spr_key: String = str(spec["sprite"])
			var res: CAImageResource = null
			if _gage_res_cache.has(spr_key):
				res = _gage_res_cache[spr_key] as CAImageResource
			elif _img_lib != null:
				res = _img_lib.load_sprite_candidates([spr_key])
				_gage_res_cache[spr_key] = res
			if res != null and res.is_valid():
				var bg_tex: Texture2D = res.get_frame_texture(0)
				if bg_tex != null:
					_monster_gage_drawer.draw_texture(bg_tex, Vector2(float(int(spec["bg_x"])), float(int(spec["bg_y"]))))
				var fill_px: int = int(spec["fill_px"])
				var fill_frame: int = int(spec["fill_frame"])
				if fill_px > 0 and fill_frame < res.get_frame_count():
					var fill_tex: Texture2D = res.get_frame_texture(fill_frame)
					if fill_tex != null:
						var fx0: float = float(int(spec["fill_x"]))
						var fy0: float = float(int(spec["fill_y"]))
						for i: int in range(fill_px):
							_monster_gage_drawer.draw_texture(fill_tex, Vector2(fx0 + float(i), fy0))
		if bm.chat_timer_ticks > 0 and not bm.chat_text.is_empty():
			var font: Font = ThemeDB.fallback_font
			if font != null:
				var fs: int = 11
				var tsz: Vector2 = font.get_string_size(bm.chat_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
				var bw: float = tsz.x + 12.0
				var bh: float = 20.0
				var anchor_y: float = float(int(spec["bg_y"])) - 26.0 if not spec.is_empty() else float(bm.pos_y) - 72.0
				var bx: float = clampf(float(bm.pos_x) + 20.0 - bw * 0.5, 4.0, 596.0 - bw)
				var by: float = maxf(4.0, anchor_y)
				var brect := Rect2(Vector2(bx, by), Vector2(bw, bh))
				_monster_gage_drawer.draw_rect(brect, Color(1.0, 1.0, 1.0, 0.94), true)
				_monster_gage_drawer.draw_rect(brect, Color(0.15, 0.15, 0.2, 0.9), false, 1.0)
				_monster_gage_drawer.draw_string(font, Vector2(bx + 6.0, by + 14.0), bm.chat_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0.1, 0.1, 0.12, 1.0))


# @c_ref: CStageClearComponent::sub_7569A4 / CMonSeason2Component::sub_7DB8A1
# Draws RPG/RPG_ArrowMyTeam, RPG/RPG_ArrowSM01, RPG/RPG_ArrowBM01 only for OFF-SCREEN targets.
func _draw_tracking_arrows() -> void:
	if match_ctrl == null or _tracking_arrows_drawer == null or match_ctrl.monster_component == null:
		return
	if not match_ctrl.monster_component.enabled:
		return
	var clear_flag: int = 1
	if match_ctrl.monster_component == match_ctrl.stage_clear_component and match_ctrl.stage_clear_component != null:
		clear_flag = match_ctrl.stage_clear_component.clear_condition_flag
	elif match_ctrl.monster_component == match_ctrl.mon_s2_component and match_ctrl.mon_s2_component != null:
		clear_flag = match_ctrl.mon_s2_component.clear_condition_flag
	var arrows: Array[Dictionary] = match_ctrl.monster_component.compute_tracking_arrows(
		match_ctrl.bombers,
		0,
		match_ctrl.game_stage.game_result,
		clear_flag
	)
	if arrows.is_empty():
		return
	var board_w: float = float(match_ctrl.tile_grid.cols * 40) if match_ctrl.tile_grid != null else 600.0
	var board_h: float = float(match_ctrl.tile_grid.rows * 40) if match_ctrl.tile_grid != null else 520.0
	var center := Vector2(board_w * 0.5, board_h * 0.5)
	for arr: Dictionary in arrows:
		var tx: float = float(arr.get("x", 0))
		var ty: float = float(arr.get("y", 0))
		# Skip targets already visible inside the playfield (prevents giant sideways edge-arrows over heads).
		if tx >= 0.0 and tx <= board_w and ty >= 0.0 and ty <= board_h:
			continue
		var spr_key: String = str(arr.get("sprite", ""))
		var res: CAImageResource = null
		if _arrow_res_cache.has(spr_key):
			res = _arrow_res_cache[spr_key] as CAImageResource
		elif _img_lib != null and not spr_key.is_empty():
			res = _img_lib.load_sprite_candidates([spr_key])
			_arrow_res_cache[spr_key] = res
		if res == null or not res.is_valid():
			continue
		var d: Vector2 = Vector2(tx, ty) - center
		var frame_idx: int = 0 # 0=Right, 1=Down, 2=Left, 3=Up
		if absf(d.x) >= absf(d.y):
			frame_idx = 0 if d.x >= 0.0 else 2
		else:
			frame_idx = 1 if d.y >= 0.0 else 3
		var tex: Texture2D = res.get_frame_texture_wrapped(frame_idx)
		if tex == null:
			continue
		var clamped := Vector2(clampf(tx, 24.0, board_w - 24.0), clampf(ty, 24.0, board_h - 24.0))
		var off: Vector2 = res.get_frame_offset(posmod(frame_idx, maxi(1, res.get_frame_count())))
		_tracking_arrows_drawer.draw_texture(tex, clamped + off)


# @c_ref: CMonSeasonBossHP::sub_7DD83C (ca_part1.c:818500): icon at (208, 50), bar at (291, 81), width 280 px.
func _draw_boss_hp_hud() -> void:
	if match_ctrl == null or _boss_hp_hud_drawer == null or match_ctrl.monster_component == null:
		return
	var hp_bar: MonSeasonBossHP = match_ctrl.monster_component.boss_hp_bar
	if hp_bar == null:
		return
	var info: Dictionary = hp_bar.get_render_info()
	if not bool(info.get("visible", false)):
		return
	var shake_amp: int = int(info.get("shake_amp", 0))
	var shake_off := Vector2.ZERO
	if shake_amp > 0:
		var phase: int = match_ctrl.sim_tick_index % 4
		shake_off = Vector2(float(shake_amp if (phase == 0 or phase == 2) else -shake_amp), float(shake_amp if phase < 2 else -shake_amp))
	var icon_pos: Vector2 = Vector2(info.get("icon_pos", MonSeasonBossHP.ICON_POS)) + shake_off
	var bar_pos: Vector2 = Vector2(info.get("bar_pos", MonSeasonBossHP.BAR_POS)) + shake_off
	var fill_px: float = float(clampi(int(info.get("fill_px", 0)), 0, MonSeasonBossHP.BAR_WIDTH_PX))
	var bar_idx: int = clampi(int(info.get("bar_index", 0)), 0, 3)

	# Boss icon at (208, 50)
	# @c_ref: ca_part1.c:818611-818613 (aMonsterseason2_16=UI_BossHP_Back_SandKing, aMonsterseason2_17=UI_BossHP_Back)
	# assets_compact.txt: fx/MonsterSeason2/UI_BossHP_Back_SandKing/ [FIMST], fx/MonsterSeason2/UI_BossHP_Back/ [FIMST]
	var icon_cands: Array[String] = [MonSeasonBossHP.SPRITE_ICON_DEFAULT]
	if str(info.get("icon_key", "")) == MonSeasonBossHP.SPRITE_ICON_SANDKING:
		icon_cands = [MonSeasonBossHP.SPRITE_ICON_SANDKING, MonSeasonBossHP.SPRITE_ICON_DEFAULT]
	var icon_res: CAImageResource = _load_boss_hp_res(str(info.get("icon_key", "")), icon_cands)
	if icon_res != null and icon_res.is_valid():
		var itex: Texture2D = icon_res.get_frame_texture(0)
		if itex != null:
			_boss_hp_hud_drawer.draw_texture(itex, icon_pos)
	else:
		_boss_hp_hud_drawer.draw_rect(Rect2(icon_pos, Vector2(68.0, 52.0)), Color(0.14, 0.06, 0.10, 0.92), true)
		_boss_hp_hud_drawer.draw_rect(Rect2(icon_pos, Vector2(68.0, 52.0)), Color(1.0, 0.42, 0.25, 0.95), false, 2.0)
		_boss_hp_hud_drawer.draw_string(ThemeDB.fallback_font, icon_pos + Vector2(10.0, 30.0), "BOSS", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1.0, 0.85, 0.4, 1.0))

	# Boss HP bar at (291, 81), width 280 px (4 threshold color stages per bar_thresholds)
	var bar_colors: Array[Color] = [
		Color(0.95, 0.16, 0.16, 1.0),
		Color(1.0, 0.52, 0.14, 1.0),
		Color(0.98, 0.84, 0.18, 1.0),
		Color(0.28, 0.88, 0.32, 1.0),
	]
	var bg_rect := Rect2(bar_pos, Vector2(float(MonSeasonBossHP.BAR_WIDTH_PX), 18.0))
	_boss_hp_hud_drawer.draw_rect(bg_rect, Color(0.08, 0.08, 0.12, 0.88), true)
	if fill_px > 0.0:
		_boss_hp_hud_drawer.draw_rect(Rect2(bar_pos + Vector2(1.0, 1.0), Vector2(maxf(0.0, fill_px - 2.0), 16.0)), bar_colors[bar_idx], true)
	_boss_hp_hud_drawer.draw_rect(bg_rect, Color(1.0, 0.88, 0.55, 0.95), false, 1.5)
	var hp_txt: String = "%s %d / %d" % [hp_bar.boss_name if not hp_bar.boss_name.is_empty() else "BOSS", hp_bar.current_hp, hp_bar.max_hp]
	_boss_hp_hud_drawer.draw_string(ThemeDB.fallback_font, bar_pos + Vector2(6.0, 14.0), hp_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color.WHITE)


func _load_boss_hp_res(cache_key: String, cands: Array[String]) -> CAImageResource:
	if _boss_hp_res_cache.has(cache_key):
		return _boss_hp_res_cache[cache_key] as CAImageResource
	var res: CAImageResource = _img_lib.load_sprite_candidates(cands) if _img_lib != null else null
	_boss_hp_res_cache[cache_key] = res
	return res


func _on_horde_challenge_prompt_requested(stage_no: int, next_map_code: String) -> void:
	if _horde_challenge_popup != null:
		_horde_challenge_popup.open_challenge(stage_no, next_map_code)


func _on_horde_challenge_choice(choice: int) -> void:
	if match_ctrl != null:
		match_ctrl.submit_horde_challenge_choice(choice)


func _resolve_coin_lucci_visual(coin_state: int, age_ticks: int) -> Dictionary:
	if catalog == null:
		return {}
	var entry: Dictionary = catalog.get_by_name(GOMovingLucciEffect.COIN_SPRITE_TPL)
	if not entry.is_empty():
		var states: Variant = entry.get("states", [])
		if states is Array and coin_state >= 0 and coin_state < (states as Array).size():
			var st: Dictionary = (states as Array)[coin_state] as Dictionary
			var frames: Variant = st.get("frames", [])
			if frames is Array and not (frames as Array).is_empty():
				var fidx: int = int(age_ticks / 2) % (frames as Array).size()
				var vis: Dictionary = catalog.get_frame_visual(GOMovingLucciEffect.COIN_SPRITE_TPL, coin_state, fidx)
				if not vis.is_empty() and vis.get("texture", null) != null:
					return vis
	var direct_cnt: int = catalog.get_sprite_frame_count(GOMovingLucciEffect.COIN_SPRITE_TPL)
	if direct_cnt > 0:
		var dfi: int = int(age_ticks / 2) % direct_cnt
		return catalog.get_sprite_frame_direct(GOMovingLucciEffect.COIN_SPRITE_TPL, dfi)
	return {}


func _draw_moving_lucci_effects() -> void:
	if _foreground_fx_drawer == null or match_ctrl == null:
		return
	for mlfx: GOMovingLucciEffect in match_ctrl.moving_lucci_effects:
		if mlfx == null or not mlfx.is_valid:
			continue
		# 1. Floating Lucci digits (Game/CoinEffImg, sub_589E96 L326479-326493 / sub_58A09F / sub_58A1E4)
		var num_spec: Dictionary = mlfx.get_number_draw_spec()
		if not num_spec.is_empty() and _coin_eff_res != null and _coin_eff_res.is_valid():
			var fcnt: int = _coin_eff_res.get_frame_count()
			var ny: float = float(int(num_spec["y"]))
			var stride: float = float(int(num_spec["stride"]))
			var is_neg: bool = bool(num_spec["is_negative"])
			if is_neg and fcnt > 10:
				var mtex: Texture2D = _coin_eff_res.get_frame_texture(10)
				if mtex != null:
					var moff: Vector2 = _coin_eff_res.get_frame_offset(10)
					_foreground_fx_drawer.draw_texture(mtex, Vector2(float(int(num_spec["minus_x"])), ny) + moff)
			var dstr: String = str(num_spec["digits_str"])
			var dx0: float = float(int(num_spec["digits_start_x"]))
			var base_frame: int = 11 if (is_neg and fcnt >= 21) else 0
			for di in range(dstr.length()):
				var dval: int = int(dstr.unicode_at(di)) - 48
				if dval < 0 or dval > 9:
					continue
				var frame_i: int = base_frame + dval
				if frame_i >= 0 and frame_i < fcnt:
					var dtex: Texture2D = _coin_eff_res.get_frame_texture(frame_i)
					if dtex != null:
						var doff: Vector2 = _coin_eff_res.get_frame_offset(frame_i)
						_foreground_fx_drawer.draw_texture(dtex, Vector2(dx0 + float(di) * stride, ny) + doff)
		# 2. Spinning Item/Lucci coins along C parabola (sub_57F121 / sub_57F5AE / sub_57F78C)
		var coins: Array[Dictionary] = mlfx.get_active_coins()
		for c: Dictionary in coins:
			var cvis: Dictionary = _resolve_coin_lucci_visual(int(c["state"]), int(c["age"]))
			var ctex: Texture2D = cvis.get("texture", null) as Texture2D
			if ctex != null:
				var coff: Vector2 = cvis.get("offset", Vector2.ZERO) as Vector2
				_foreground_fx_drawer.draw_texture(ctex, Vector2(float(int(c["x"])), float(int(c["y"]))) + coff)


func _draw_item_pickup_effects() -> void:
	if _foreground_fx_drawer == null or match_ctrl == null or catalog == null:
		return
	for ie: GOItemEffect in match_ctrl.item_effects:
		if ie == null or not ie.is_valid:
			continue
		# 1. Aura template (Item/BattleRewardEffect, Item/AIBattleE_RewardEffect, etc.)
		if not ie.template_name.is_empty():
			var avis: Dictionary = catalog.get_frame_visual(ie.template_name, ie.state, ie.anim_index)
			if avis.is_empty():
				var acnt: int = catalog.get_sprite_frame_count(ie.template_name)
				if acnt > 0:
					avis = catalog.get_sprite_frame_direct(ie.template_name, clampi(ie.anim_index, 0, acnt - 1))
			var atex: Texture2D = avis.get("texture", null) as Texture2D
			if atex != null:
				var aoff: Vector2 = avis.get("offset", Vector2.ZERO) as Vector2
				_foreground_fx_drawer.draw_texture(atex, Vector2(float(ie.pos_x), float(ie.pos_y)) + aoff)
		# 2. Bouncing item icon above bomber head (sub_587F87: y = pos_y - rise_offset_y - 20)
		if ie.has_icon_sprite and ie.should_draw_icon() and not ie.icon_path.is_empty():
			var ivis: Dictionary = catalog.get_default_visual(ie.icon_path, "Default")
			if ivis.is_empty():
				ivis = catalog.get_sprite_frame_direct(ie.icon_path, 0)
			var itex: Texture2D = ivis.get("texture", null) as Texture2D
			if itex != null:
				var ioff: Vector2 = ivis.get("offset", Vector2.ZERO) as Vector2
				var ipos: Vector2i = ie.get_icon_draw_pos()
				var alpha: float = 1.0
				if ie.rise_phase == 1:
					alpha = clampf(float(255 - 10 * ie.rise_step) / 255.0, 0.0, 1.0)
				var dst_pos: Vector2 = Vector2(float(ipos.x), float(ipos.y)) + ioff
				if ie.use_rect_draw and ie.draw_scale != 1.0:
					var scaled_sz: Vector2 = Vector2(float(itex.get_width()), float(itex.get_height())) * ie.draw_scale
					_foreground_fx_drawer.draw_texture_rect(itex, Rect2(dst_pos, scaled_sz), false, Color(1.0, 1.0, 1.0, alpha))
				else:
					_foreground_fx_drawer.draw_texture(itex, dst_pos, Color(1.0, 1.0, 1.0, alpha))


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


func _draw_floor_blur_for_bomber(b: GOBomber) -> void:
	if b == null or _dynamic_overlay_drawer == null or catalog == null:
		return
	var ghost_a: float = 0.5 if b.ghost_flag else 1.0
	for mb: GOMotionBlur in b.floor_blur_effects:
		if mb == null or not mb.is_valid or mb.template_name.is_empty():
			continue
		var a_norm: float = mb.get_alpha_normalized() * ghost_a
		if a_norm <= 0.02:
			continue
		var vis: Dictionary = _resolve_blur_visual(mb.template_name, mb.state, mb.anim_index)
		var tex: Texture2D = vis.get("texture", null) as Texture2D
		if tex != null:
			var off: Vector2 = vis.get("offset", Vector2.ZERO) as Vector2
			_dynamic_overlay_drawer.draw_texture(tex, Vector2(mb.pos_x, mb.pos_y) + off, Color(1.0, 1.0, 1.0, a_norm))


func _draw_motion_blur_for_bomber(b: GOBomber, drawer: Node2D = null) -> void:
	var target: Node2D = drawer if drawer != null else _dynamic_overlay_drawer
	if b == null or target == null or catalog == null:
		return
	var ghost_a: float = 0.5 if b.ghost_flag else 1.0

	var eff_spd: int = b.last_eff_speed
	var trail_count: int = b.get_motion_blur_trail_count(eff_spd)
	if trail_count <= 0:
		return
	var trail_pts: Array[Vector2i] = b.get_recent_trail_positions(trail_count)
	if trail_pts.is_empty():
		return

	var fdir: int = b.get_facing_dir()
	var ride_y_off: float = -25.0 if b.is_mounted_ship else 0.0
	var part_tpl: String = GOMotionBlur.get_manifest_template(b.blur_type, fdir, b.adv_motion_blur, eff_spd)
	var char_frame: int = clampi(fdir + 4 * maxi(b.char_id, 0), 0, 63)
	var color_step: int = 0
	var is_particle_blur: bool = (b.blur_type >= 4 and b.blur_type <= 22)

	# sub_5A2788 (0x5A2788) / sub_5A2839 (0x5A2839): draw trailing afterimages oldest -> newest.
	for rev_i in range(trail_pts.size()):
		var idx: int = trail_pts.size() - 1 - rev_i
		# sub_5A2839 (0x5A293B): advanced motion blur draws only odd trail slots.
		if b.adv_motion_blur and (idx % 2) == 0:
			continue
		var pt: Vector2i = trail_pts[idx]
		if b.blur_type == GOMotionBlur.BLUR_RAINBOW:
			var r_table: Array[int] = GOMotionBlur.RAINBOW_ALPHA_ADV if b.adv_motion_blur else GOMotionBlur.RAINBOW_ALPHA_NORMAL
			var r_alpha_i: int = r_table[clampi(idx, 0, r_table.size() - 1)]
			var r_alpha: float = (float(r_alpha_i) / 255.0) * ghost_a
			var r_col: Color = GOMotionBlur.RAINBOW_COLORS[(color_step + int(b.anim_tick / 4)) % 8]
			color_step += 1
			if r_alpha <= 0.0:
				continue
			r_col.a = r_alpha
			# sub_5A2136 (0x5A24F2..0x5A254A): Static + Adjust + RainbowBlur
			var base_pos := Vector2(pt.x, pt.y + ride_y_off)
			for layer_pair in [
				["MotionBlur/RainbowBlurStatic", Color(1.0, 1.0, 1.0, r_alpha)],
				["MotionBlur/RainbowBlurAdjust", Color(1.0, 1.0, 1.0, r_alpha)],
				["MotionBlur/RainbowBlur", r_col],
			]:
				var rvis: Dictionary = _resolve_blur_visual(str(layer_pair[0]), 0, char_frame)
				var rtex: Texture2D = rvis.get("texture", null) as Texture2D
				if rtex != null:
					var roff: Vector2 = rvis.get("offset", Vector2.ZERO) as Vector2
					target.draw_texture(rtex, base_pos + roff, layer_pair[1] as Color)
			continue
		if b.blur_type == GOMotionBlur.BLUR_STRIPE:
			var s_table: Array[int] = GOMotionBlur.STRIPE_ALPHA_ADV if b.adv_motion_blur else GOMotionBlur.STRIPE_ALPHA_NORMAL
			var s_alpha_i: int = s_table[clampi(idx, 0, s_table.size() - 1)]
			var s_alpha: float = (float(s_alpha_i) / 255.0) * ghost_a
			var s_col: Color = GOMotionBlur.STRIPE_COLORS[(color_step + int(b.anim_tick / 2)) % 6]
			color_step += 1
			if s_alpha <= 0.0:
				continue
			s_col.a = s_alpha
			var s_base_pos := Vector2(pt.x, pt.y + ride_y_off)
			for st_tpl: String in ["MotionBlur/StripeBlurStatic", "MotionBlur/StripeBlurAdjust"]:
				var svis: Dictionary = _resolve_blur_visual(st_tpl, 0, char_frame)
				var stex: Texture2D = svis.get("texture", null) as Texture2D
				if stex != null:
					var soff: Vector2 = svis.get("offset", Vector2.ZERO) as Vector2
					target.draw_texture(stex, s_base_pos + soff, s_col)
			continue
		if is_particle_blur:
			# sub_5A2136 (0x5A2647): call sub_58DC1E to draw fading bomber afterimage at each trail point.
			var p_table: Array[int] = GOMotionBlur.RAINBOW_ALPHA_ADV if b.adv_motion_blur else GOMotionBlur.RAINBOW_ALPHA_NORMAL
			var p_alpha: float = (float(p_table[clampi(idx, 0, p_table.size() - 1)]) / 255.0) * ghost_a
			if p_alpha <= 0.0:
				continue
			var bvis: Dictionary = _resolve_blur_visual(b.template_name, b.state, b.anim_index)
			var btex: Texture2D = bvis.get("texture", null) as Texture2D
			if btex != null:
				var boff: Vector2 = bvis.get("offset", Vector2.ZERO) as Vector2
				target.draw_texture(btex, Vector2(pt.x, pt.y + ride_y_off) + boff, Color(1.0, 1.0, 1.0, p_alpha))

	# sub_5A2136 (0x5A2651..0x5A275D) + sub_5A0083 (0x5A00E5..0x5A0107: x+10, y-29):
	# draw the directional particle sprite on top of the afterimages.
	if is_particle_blur and not part_tpl.is_empty():
		var off_x_tbl: Array[int] = [-14, -22, -106, -22]
		var off_y_tbl: Array[int] = [-73, -60, -73, -155]
		var pdir: int = clampi(fdir, 0, 3)
		var pvis: Dictionary = {}
		var f_try: int = int(b.anim_tick / 2) % 10
		for _t in range(10):
			pvis = _resolve_blur_visual(part_tpl, 0, f_try)
			if pvis.get("texture", null) != null:
				break
			f_try = f_try % 2 if f_try > 1 else 0
		var ptex: Texture2D = pvis.get("texture", null) as Texture2D
		if ptex != null:
			var poff: Vector2 = pvis.get("offset", Vector2.ZERO) as Vector2
			var ppos := Vector2(b.pos_x + off_x_tbl[pdir], b.pos_y + off_y_tbl[pdir] + ride_y_off) + poff
			target.draw_texture(ptex, ppos, Color(1.0, 1.0, 1.0, ghost_a))


func _sync_timer_hud() -> void:
	var rem_sec: int = maxi(match_ctrl.game_wnd.remaining_seconds, 0)
	var mins: int = int(rem_sec / 60)
	var secs: int = rem_sec % 60
	var is_sf: bool = ("superfighter" in match_ctrl.map_name.to_lower())

	if _timer_res != null and _timer_res.is_valid():
		var digits: Array[int] = [int(mins / 10) % 10, mins % 10, int(secs / 10) % 10, secs % 10]
		var positions: Array[Vector2] = [Vector2(715.0, 77.0), Vector2(729.0, 77.0), Vector2(747.0, 77.0), Vector2(761.0, 77.0)]
		if is_sf:
			positions = [Vector2(691.0, 62.0), Vector2(711.0, 62.0), Vector2(739.0, 62.0), Vector2(759.0, 62.0)]
		for i in range(4):
			var dspr: Sprite2D = _timer_digits[i]
			var tex: Texture2D = _timer_res.get_frame_texture(digits[i])
			if tex != null:
				dspr.texture = tex
				dspr.offset = _timer_res.get_frame_offset(digits[i])
				dspr.position = positions[i]
				dspr.visible = true
			else:
				dspr.visible = false
		if _timer_colon != null:
			if is_sf and _timer_res.get_frame_count() > 10:
				_timer_colon.texture = _timer_res.get_frame_texture(10)
				_timer_colon.offset = _timer_res.get_frame_offset(10)
				_timer_colon.visible = ((match_ctrl.sim_tick_index / 15) % 2 == 0)
			else:
				_timer_colon.visible = false
		if _timer_fallback_label != null:
			_timer_fallback_label.visible = false
	else:
		for dspr: Sprite2D in _timer_digits:
			dspr.visible = false
		if _timer_colon != null:
			_timer_colon.visible = false
		if _timer_fallback_label != null:
			_timer_fallback_label.text = "%02d:%02d" % [mins, secs]
			_timer_fallback_label.visible = true


func _sync_portrait_multipart(rec: Dictionary, b: GOBomber, state_name: String, team_mat: ShaderMaterial) -> bool:
	var parts_s: Array = rec.get("parts_static", []) as Array
	var parts_a: Array = rec.get("parts_adjust", []) as Array
	var any_drawn: bool = false
	if catalog == null:
		for ps: Sprite2D in parts_s:
			if ps != null:
				ps.visible = false
		for pa: Sprite2D in parts_a:
			if pa != null:
				pa.visible = false
		return false

	var base_tpl: String = b.template_name if not b.template_name.is_empty() else CharacterCatalog.get_template_name(b.char_id)
	var us_pos: int = base_tpl.rfind("_")
	var tpl_prefix: String = base_tpl.substr(0, us_pos) if us_pos > 0 else base_tpl
	var part_tags: Array[String] = ["A", "B", "C"]

	# Check whether any _A/_B/_C part provides requested portrait state (fallback to "Portrait" if dead PortraitDie absent).
	# Never fall back to zoomed full-body StopDown sprites.
	var target_state: String = state_name
	var found_portrait_tex: bool = false
	for p_tag: String in part_tags:
		var part_tpl: String = "%s_%s" % [tpl_prefix, p_tag]
		var probe: Dictionary = catalog.get_character_layer_visuals(part_tpl, 0, 0, target_state, 0)
		var ps_d: Dictionary = probe.get("static", {}) as Dictionary
		var pa_d: Dictionary = probe.get("adjust", {}) as Dictionary
		if ps_d.get("texture", null) != null or pa_d.get("texture", null) != null:
			found_portrait_tex = true
			break
	if not found_portrait_tex and target_state != "Portrait":
		target_state = "Portrait"
		for p_tag: String in part_tags:
			var part_tpl2: String = "%s_%s" % [tpl_prefix, p_tag]
			var probe2: Dictionary = catalog.get_character_layer_visuals(part_tpl2, 0, 0, target_state, 0)
			var ps_d2: Dictionary = probe2.get("static", {}) as Dictionary
			var pa_d2: Dictionary = probe2.get("adjust", {}) as Dictionary
			if ps_d2.get("texture", null) != null or pa_d2.get("texture", null) != null:
				found_portrait_tex = true
				break

	if not found_portrait_tex:
		for ps: Sprite2D in parts_s:
			if ps != null:
				ps.visible = false
		for pa: Sprite2D in parts_a:
			if pa != null:
				pa.visible = false
		return false

	for idx in range(part_tags.size()):
		var part_tpl: String = "%s_%s" % [tpl_prefix, part_tags[idx]]
		var p_vis: Dictionary = catalog.get_character_layer_visuals(part_tpl, 0, 0, target_state, 0)
		var s_dict: Dictionary = p_vis.get("static", {}) as Dictionary
		var a_dict: Dictionary = p_vis.get("adjust", {}) as Dictionary
		var stex: Texture2D = s_dict.get("texture", null) as Texture2D
		var atex: Texture2D = a_dict.get("texture", null) as Texture2D
		var spr_s: Sprite2D = parts_s[idx] as Sprite2D if idx < parts_s.size() else null
		var spr_a: Sprite2D = parts_a[idx] as Sprite2D if idx < parts_a.size() else null

		if spr_s != null:
			if stex != null:
				spr_s.texture = stex
				spr_s.offset = s_dict.get("offset", Vector2.ZERO) as Vector2
				spr_s.position = PORTRAIT_AVATAR_OFFSET
				spr_s.scale = Vector2.ONE
				spr_s.modulate = Color.WHITE
				spr_s.material = null
				spr_s.visible = true
				any_drawn = true
			else:
				spr_s.visible = false
		if spr_a != null:
			if atex != null:
				spr_a.texture = atex
				spr_a.offset = a_dict.get("offset", Vector2.ZERO) as Vector2
				spr_a.position = PORTRAIT_AVATAR_OFFSET
				spr_a.scale = Vector2.ONE
				spr_a.modulate = Color.WHITE
				spr_a.material = team_mat
				spr_a.visible = true
				any_drawn = true
			else:
				spr_a.visible = false
	return any_drawn


func _sync_portraits_hud() -> void:
	for pi in range(_portrait_slots.size()):
		var rec: Dictionary = _portrait_slots[pi]
		var holder: Node2D = rec["holder"] as Node2D
		var nick: Label = rec["nick"] as Label
		var level_lbl: Label = rec["level"] as Label
		var lvl_sprites: Array = rec.get("level_sprites", []) as Array
		if pi >= match_ctrl.bombers.size():
			holder.visible = false
			nick.visible = false
			level_lbl.visible = false
			for lspr_v in lvl_sprites:
				if lspr_v is Sprite2D:
					(lspr_v as Sprite2D).visible = false
			continue

		var b: GOBomber = match_ctrl.bombers[pi]
		holder.visible = true
		nick.visible = true
		nick.text = match_ctrl.get_slot_display_name(pi)

		var nick_col: Color = COL_NICK_DEAD if b.is_dead else (COL_NICK_SELF if pi == 0 else COL_NICK_ALIVE)
		nick.add_theme_color_override("font_color", nick_col)

		# sub_7382DE -> sub_94336A (ca_part2.c:212217, 212229): 3-layer Etc/LevelIcons badge at (slot_x + 76, slot_y + 2)
		var slot_lv: int = _resolve_slot_level(pi)
		var drew_level_badge: bool = false
		if _level_icons_res != null and _level_icons_res.is_valid() and lvl_sprites.size() >= 3:
			var comp_frames: Array[int] = LevelIconDrawer.get_composite_frames(slot_lv)
			for li in range(3):
				var lspr: Sprite2D = lvl_sprites[li] as Sprite2D
				var fi: int = comp_frames[li] if li < comp_frames.size() else -1
				if lspr != null and fi >= 0 and fi < _level_icons_res.get_frame_count():
					var ltex: Texture2D = _level_icons_res.get_frame_texture(fi)
					if ltex != null:
						lspr.texture = ltex
						lspr.offset = _level_icons_res.get_frame_offset(fi)
						lspr.position = PORTRAIT_LEVEL_ICON_OFFSET
						lspr.visible = true
						drew_level_badge = true
					else:
						lspr.visible = false
				elif lspr != null:
					lspr.visible = false
		else:
			for lspr_v in lvl_sprites:
				if lspr_v is Sprite2D:
					(lspr_v as Sprite2D).visible = false
		if drew_level_badge:
			level_lbl.visible = false
		else:
			level_lbl.text = str(slot_lv)
			level_lbl.visible = (slot_lv > 0)

		var spr_heart: Sprite2D = rec["heart"] as Sprite2D
		var spr_hand: Sprite2D = rec["hand"] as Sprite2D
		var spr_dead: Sprite2D = rec["dead"] as Sprite2D
		var team_mat: ShaderMaterial = GOBomberView.get_team_adjust_material(b.team_color)

		var p_state: String = "PortraitDie" if b.is_dead else "Portrait"
		_sync_portrait_multipart(rec, b, p_state, team_mat)

		var slot_lives: int = int(match_ctrl.bomber_stats[pi].get("lives", 1)) if pi < match_ctrl.bomber_stats.size() else 1
		if _portrait_heart_res != null and _portrait_heart_res.is_valid() and not b.is_dead and slot_lives > 1:
			spr_heart.texture = _portrait_heart_res.get_frame_texture(0)
			spr_heart.offset = _portrait_heart_res.get_frame_offset(0)
			spr_heart.visible = true
		else:
			spr_heart.visible = false

		if _portrait_hand_res != null and _portrait_hand_res.is_valid() and b.is_trapped and not b.is_dead:
			var hf: int = int(match_ctrl.sim_tick_index / 4) % maxi(_portrait_hand_res.get_frame_count(), 1)
			spr_hand.texture = _portrait_hand_res.get_frame_texture(hf)
			spr_hand.offset = _portrait_hand_res.get_frame_offset(hf)
			spr_hand.visible = true
		else:
			spr_hand.visible = false

		# sub_7386C0 (ca_part1.c:670105) is ONLY invoked by CConfusedFightGameStrategy (ca_part1.c:825953)
		var cur_mode: int = GameplayEnums.EGameMode.MODE_NORMAL
		if match_ctrl.ctx != null:
			cur_mode = match_ctrl.ctx.selected_game_mode
		elif match_ctrl.game_stage != null:
			cur_mode = match_ctrl.game_stage.game_mode
		var show_confused_skull: bool = (
			cur_mode == GameplayEnums.EGameMode.MODE_CONFUSED_FIGHT
			and _portrait_dead_res != null
			and _portrait_dead_res.is_valid()
			and b.is_dead
		)
		if show_confused_skull:
			spr_dead.texture = _portrait_dead_res.get_frame_texture(0)
			spr_dead.offset = _portrait_dead_res.get_frame_offset(0)
			spr_dead.visible = true
		else:
			spr_dead.visible = false


func _resolve_slot_level(slot_idx: int) -> int:
	if match_ctrl == null:
		return 1
	if slot_idx >= 0 and slot_idx < match_ctrl.bomber_stats.size():
		var st_lv: int = int(match_ctrl.bomber_stats[slot_idx].get("level", 0))
		if st_lv > 0:
			return st_lv
	if match_ctrl.ctx != null and match_ctrl.ctx.user_dynamic_info != null:
		if slot_idx == 0 or (slot_idx == 1 and match_ctrl.is_two_player_match()):
			return maxi(match_ctrl.ctx.user_dynamic_info.level, 1)
	return maxi(1, slot_idx * 5 + 1)


func _resolve_belt_item_visual(item_code: int, slot_tpl: String = "") -> Dictionary:
	if _img_lib == null or (item_code <= 0 and slot_tpl.is_empty()):
		return {}
	var tpl: String = slot_tpl.strip_edges()
	if tpl.is_empty() and match_ctrl != null and match_ctrl.has_method("_resolve_item_template_name"):
		tpl = match_ctrl._resolve_item_template_name(item_code, "")
	if tpl.is_empty():
		match item_code:
			AssetEnums.EItemCode.ITEM_NIDDLE:
				tpl = "Item/Niddle"
			AssetEnums.EItemCode.ITEM_SHIELD:
				tpl = "Item/Shield"
			AssetEnums.EItemCode.ITEM_DART:
				tpl = "Item/Dart"
			AssetEnums.EItemCode.ITEM_BANANA00, AssetEnums.EItemCode.ITEM_BANANA01, AssetEnums.EItemCode.ITEM_BANANA02, AssetEnums.EItemCode.ITEM_BANANA03:
				tpl = "Item/Banana00"
			AssetEnums.EItemCode.ITEM_TRAP:
				tpl = "Item/Trap"
			AssetEnums.EItemCode.ITEM_PUSHPIN:
				tpl = "Item/Pushpin"
			AssetEnums.EItemCode.ITEM_SENSOR:
				tpl = "Item/Sensor"
			AssetEnums.EItemCode.ITEM_RADIO_BOMB:
				tpl = "Item/RadioBomb"
			AssetEnums.EItemCode.ITEM_BOND:
				tpl = "Item/Bond"
			AssetEnums.EItemCode.ITEM_DRILL:
				tpl = "Item/Drill"
			AssetEnums.EItemCode.ITEM_SPRING:
				tpl = "Item/Spring"
			_:
				tpl = "Item/ItemIcon"
	if catalog != null:
		var vis: Dictionary = catalog.get_default_visual(tpl, "Default")
		if vis.get("texture", null) != null:
			return vis
	var res: CAImageResource = _img_lib.load_sprite_candidates([tpl])
	if res != null and res.is_valid():
		var ftex: Texture2D = res.get_frame_texture(0)
		if ftex != null:
			return {"texture": ftex, "offset": res.get_frame_offset(0)}
	return {}


func _is_belt_slot_usable(player_idx: int, sl: Dictionary) -> bool:
	if sl.is_empty() or int(sl.get("charges", 0)) <= 0:
		return false
	if match_ctrl == null or player_idx < 0 or player_idx >= match_ctrl.bombers.size():
		return true
	var b: GOBomber = match_ctrl.bombers[player_idx]
	if b == null or b.is_dead:
		return false
	var grp: int = int(sl.get("group", 0))
	if grp == ActiveItemMan.GRP_NEEDLE or grp == ActiveItemMan.GRP_CP_NEEDLE or grp == ActiveItemMan.GRP_SJ_NEEDLE:
		return b.is_trapped
	if b.is_trapped:
		return false
	return true


func _sync_active_item_box(is_2p: bool) -> void:
	# Background: Game/ItemBox00 (1P) or Game/ItemBox01 (2P) @ (648, 468)
	var bg_res: CAImageResource = _item_box_2p_res if is_2p else _item_box_1p_res
	if _active_box_bg != null:
		if bg_res != null and bg_res.is_valid():
			_active_box_bg.texture = bg_res.get_frame_texture(0)
			_active_box_bg.offset = bg_res.get_frame_offset(0)
			_active_box_bg.visible = true
		else:
			_active_box_bg.visible = false

	# Step active highlight blink timers (this[492 + pidx], sub_7EAAA1 / sub_7EB1CB)
	var tick_delta: int = 0
	if match_ctrl != null:
		if _last_blink_sim_tick < 0:
			_last_blink_sim_tick = match_ctrl.sim_tick_index
		elif match_ctrl.sim_tick_index > _last_blink_sim_tick:
			tick_delta = mini(match_ctrl.sim_tick_index - _last_blink_sim_tick, 10)
			_last_blink_sim_tick = match_ctrl.sim_tick_index

	var p_count: int = 2 if is_2p else 1
	for pidx in range(2):
		var show_p: bool = pidx < p_count
		var f_spr: Sprite2D = _active_slot_frames[pidx]
		var i_spr: Sprite2D = _active_slot_icons[pidx]
		var k_bg: Sprite2D = _active_key_bgs[pidx]
		var k_lbl: Sprite2D = _active_key_labels[pidx]
		var cx_spr: Sprite2D = _active_count_x[pidx]
		var cd_pair: Array = _active_count_digits[pidx]
		var c_fb: Label = _active_count_fallback[pidx]

		if not show_p:
			f_spr.visible = false
			i_spr.visible = false
			k_bg.visible = false
			k_lbl.visible = false
			cx_spr.visible = false
			for cd: Sprite2D in cd_pair:
				cd.visible = false
			c_fb.visible = false
			continue

		var belt: ActiveItemMan = match_ctrl.get_belt(pidx)
		var sel_slot: Dictionary = belt.get_display_item() if belt != null else {}
		var count_val: int = mini(int(sel_slot.get("charges", 0)), 99) if not sel_slot.is_empty() else 0
		var item_code: int = int(sel_slot.get("code", 0)) if not sel_slot.is_empty() else 0
		var slot_tpl: String = str(sel_slot.get("template", "")) if not sel_slot.is_empty() else ""
		var has_active: bool = (count_val > 0)

		# Trigger sub_7EB1CB blink (100 ticks) only for sub_7EB567 / sub_7E8F98 items (sub_7EB953)
		var cur_mode_id: int = match_ctrl.ctx.selected_game_mode if (match_ctrl != null and match_ctrl.ctx != null) else 0
		var sig: String = "%d:%d:%d" % [belt.selected_slot if belt != null else -1, item_code, count_val]
		if _last_active_item_sig[pidx].is_empty():
			_last_active_item_sig[pidx] = sig
		elif sig != _last_active_item_sig[pidx]:
			_last_active_item_sig[pidx] = sig
			if has_active and ActiveItemMan.should_blink_item(item_code, cur_mode_id):
				_active_blink_ticks[pidx] = 100
			else:
				_active_blink_ticks[pidx] = 0
		if tick_delta > 0 and _active_blink_ticks[pidx] > 0:
			_active_blink_ticks[pidx] = maxi(_active_blink_ticks[pidx] - tick_delta, 0)

		# sub_7EAAA1 @ ca_part1.c:829637-829708: UserItemBox00 & UserItemkey00 flash ONLY while blink > 0 & (v6 / 20) % 2 == 0
		var blink_on: bool = has_active and _active_blink_ticks[pidx] > 0 and (int(_active_blink_ticks[pidx] / 20) % 2) == 0
		var box_pos: Vector2 = Vector2(662.0, 481.0) if not is_2p else (Vector2(653.0, 480.0) if pidx == 0 else Vector2(719.0, 480.0))
		var frame_idx: int = 0 if not is_2p else (1 if pidx == 0 else 2)
		if blink_on and _user_item_box_res != null and _user_item_box_res.is_valid():
			f_spr.texture = _user_item_box_res.get_frame_texture(frame_idx)
			f_spr.offset = _user_item_box_res.get_frame_offset(frame_idx)
			f_spr.position = box_pos
			f_spr.visible = true
		else:
			f_spr.visible = false

		if blink_on and _user_item_key_res != null and _user_item_key_res.is_valid():
			var key_pos: Vector2 = box_pos + Vector2(48.0, 48.0) # sub_7EAAA1 @ L829700-829703
			if _user_item_key_res.get_frame_count() > 3:
				k_bg.texture = _user_item_key_res.get_frame_texture(3)
				k_bg.offset = _user_item_key_res.get_frame_offset(3)
				k_bg.position = key_pos
				k_bg.visible = true
			else:
				k_bg.visible = false
			k_lbl.texture = _user_item_key_res.get_frame_texture(frame_idx)
			k_lbl.offset = _user_item_key_res.get_frame_offset(frame_idx)
			k_lbl.position = key_pos
			k_lbl.visible = true
		else:
			k_bg.visible = false
			k_lbl.visible = false

		# sub_7EB1F2 @ ca_part1.c:830096: sub_A26F80(a2, v6, v7, v30, 0) at exact C coords this[537] with native sprite offset
		# 1P: (674, 548), 2P P1: (667, 549), 2P P2: (731, 549)
		if has_active:
			var ivis: Dictionary = _resolve_belt_item_visual(item_code, slot_tpl)
			var itex: Texture2D = ivis.get("texture", null) as Texture2D
			if itex != null:
				var icon_pos: Vector2 = Vector2(674.0, 548.0) if not is_2p else (Vector2(667.0, 549.0) if pidx == 0 else Vector2(731.0, 549.0))
				i_spr.texture = itex
				i_spr.offset = ivis.get("offset", Vector2.ZERO) as Vector2
				i_spr.position = icon_pos
				i_spr.visible = true
			else:
				i_spr.visible = false
		else:
			i_spr.visible = false

		# Game/ItemCount (ca_part1.c:830085-830097): frame 12 ('x') at (v13, v14), then 2 digits step 14 at (v13 + 12, v14)
		# 1P: (729, 520), 2P P1: (667, 536), 2P P2: (732, 536)
		var cnt_pos: Vector2 = Vector2(729.0, 520.0) if not is_2p else (Vector2(667.0, 536.0) if pidx == 0 else Vector2(732.0, 536.0))
		if has_active and _item_count_res != null and _item_count_res.is_valid():
			if _item_count_res.get_frame_count() > 12:
				cx_spr.texture = _item_count_res.get_frame_texture(12)
				cx_spr.offset = _item_count_res.get_frame_offset(12)
				cx_spr.position = cnt_pos
				cx_spr.visible = true
			else:
				cx_spr.visible = false
			var tens: int = int(count_val / 10) % 10
			var ones: int = count_val % 10
			(cd_pair[0] as Sprite2D).visible = (tens > 0)
			if tens > 0:
				(cd_pair[0] as Sprite2D).texture = _item_count_res.get_frame_texture(tens)
				(cd_pair[0] as Sprite2D).offset = _item_count_res.get_frame_offset(tens)
				(cd_pair[0] as Sprite2D).position = cnt_pos + Vector2(12.0, 0.0)
			(cd_pair[1] as Sprite2D).texture = _item_count_res.get_frame_texture(ones)
			(cd_pair[1] as Sprite2D).offset = _item_count_res.get_frame_offset(ones)
			(cd_pair[1] as Sprite2D).position = cnt_pos + Vector2(26.0 if tens > 0 else 12.0, 0.0)
			(cd_pair[1] as Sprite2D).visible = true
			c_fb.visible = false
		else:
			cx_spr.visible = false
			for cd: Sprite2D in cd_pair:
				cd.visible = false
			if has_active:
				c_fb.text = "x%d" % count_val
				c_fb.position = cnt_pos - Vector2(4.0, 2.0)
				c_fb.visible = true
			else:
				c_fb.visible = false
	_sync_popup_item_boxes(is_2p)


func _ensure_popup_item_boxes_built() -> void:
	if not _popup_item_box_roots.is_empty() or _hud_layer == null:
		return
	for _pidx: int in range(2):
		var root_n := Node2D.new()
		root_n.z_index = 90
		root_n.visible = false
		_hud_layer.add_child(root_n)
		_popup_item_box_roots.append(root_n)

		var bg := Sprite2D.new()
		bg.centered = true
		bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		# sub_5B7FBF (0x5b80ce): Etc/ItemBox drawn with alpha = 128/255
		bg.modulate = Color(1.0, 1.0, 1.0, 128.0 / 255.0)
		root_n.add_child(bg)
		_popup_item_box_bgs.append(bg)

		var icons: Array[Sprite2D] = []
		for _si: int in range(ActiveItemMan.MAX_ITEM_BOX_SLOTS):
			var sp := Sprite2D.new()
			sp.centered = true
			sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			sp.visible = false
			root_n.add_child(sp)
			icons.append(sp)
		_popup_item_box_icons.append(icons)

		var cur := Sprite2D.new()
		cur.centered = true
		cur.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		root_n.add_child(cur)
		_popup_item_box_cursors.append(cur)


func _sync_popup_item_boxes(is_2p: bool) -> void:
	_ensure_popup_item_boxes_built()
	if _popup_item_box_roots.size() < 2 or match_ctrl == null:
		return
	var p_count: int = 2 if is_2p else 1
	for pidx: int in range(2):
		var root_n: Node2D = _popup_item_box_roots[pidx]
		var is_open: bool = pidx < p_count and pidx < match_ctrl.item_box_open.size() and match_ctrl.item_box_open[pidx]
		root_n.visible = is_open
		if not is_open:
			continue
		if pidx < match_ctrl.bombers.size() and match_ctrl.bombers[pidx] != null:
			var b: GOBomber = match_ctrl.bombers[pidx]
			# Center on bomber in screen space, clamping to viewport (matching sub_5B7FBF >= 0) so row-0 players stay centered
			var bx: float = clampf(BOARD_OFFSET.x + float(b.pos_x) + 20.0, 55.0, 800.0 - 55.0)
			var by: float = clampf(BOARD_OFFSET.y + float(b.pos_y) - 20.0, 55.0, 600.0 - 55.0)
			root_n.position = Vector2(bx, by)
		var belt: ActiveItemMan = match_ctrl.get_belt(pidx)
		var unlocked_blk: int = belt.unlocked_blocks if belt != null else 0
		var max_slots: int = belt.get_max_slots() if belt != null else 8
		var bg: Sprite2D = _popup_item_box_bgs[pidx]
		if _popup_item_box_res != null and _popup_item_box_res.is_valid():
			var bg_frame: int = clampi(unlocked_blk, 0, maxi(_popup_item_box_res.get_frame_count() - 1, 0))
			bg.texture = _popup_item_box_res.get_frame_texture(bg_frame)
			bg.visible = (bg.texture != null)
		else:
			bg.visible = false
		var icons: Array = _popup_item_box_icons[pidx]
		for si: int in range(mini(icons.size(), MatchController.ITEM_BOX_BELT_CELLS.size())):
			var cell: Vector2i = MatchController.ITEM_BOX_BELT_CELLS[si]
			var cell_pos := Vector2((float(cell.x) - 2.0) * 20.0, (float(cell.y) - 2.0) * 20.0)
			var sp: Sprite2D = icons[si] as Sprite2D
			var sl: Dictionary = belt.get_slot(si) if (belt != null and si < max_slots) else {}
			if not sl.is_empty() and int(sl.get("charges", 0)) > 0:
				var ivis: Dictionary = _resolve_belt_item_visual(int(sl.get("code", 0)), str(sl.get("template", "")))
				var itex: Texture2D = ivis.get("texture", null) as Texture2D
				if itex != null:
					sp.texture = itex
					sp.position = cell_pos
					var sc: float = minf(18.0 / maxf(itex.get_width(), 1.0), 18.0 / maxf(itex.get_height(), 1.0))
					sp.scale = Vector2(minf(sc, 1.0), minf(sc, 1.0))
					sp.visible = true
				else:
					sp.visible = false
			else:
				sp.visible = false
		var cur: Sprite2D = _popup_item_box_cursors[pidx]
		if _popup_item_cursor_res != null and _popup_item_cursor_res.is_valid():
			var c_idx: int = clampi(match_ctrl.item_box_cursor_idx[pidx], 0, MatchController.ITEM_BOX_BELT_CELLS.size() - 1)
			var c_cell: Vector2i = MatchController.ITEM_BOX_BELT_CELLS[c_idx]
			var c_frame: int = int(match_ctrl.sim_tick_index / 10) % maxi(_popup_item_cursor_res.get_frame_count(), 1)
			cur.texture = _popup_item_cursor_res.get_frame_texture(c_frame)
			cur.position = Vector2((float(c_cell.x) - 2.0) * 20.0, (float(c_cell.y) - 2.0) * 20.0)
			cur.visible = (cur.texture != null)
		else:
			cur.visible = false


func _sync_quick_item_bar(is_2p: bool) -> void:
	# sub_7EB0F3 (ca_part1.c:828817-828828, 829950): Draw Game/GameStageItem backdrop BEFORE 6 slots:
	# 1P: frame 0 @ (153, 564); 2P: frame 1 @ (24, 564) and frame 2 @ (324, 564)
	if _quick_bar_bg_p1 != null and _quick_bar_bg_p2 != null:
		if _quick_key_res != null and _quick_key_res.is_valid():
			if is_2p:
				var f1: int = clampi(1, 0, maxi(_quick_key_res.get_frame_count() - 1, 0))
				var f2: int = clampi(2, 0, maxi(_quick_key_res.get_frame_count() - 1, 0))
				_quick_bar_bg_p1.texture = _quick_key_res.get_frame_texture(f1)
				_quick_bar_bg_p1.offset = _quick_key_res.get_frame_offset(f1)
				_quick_bar_bg_p1.position = Vector2(24.0, 564.0)
				_quick_bar_bg_p1.visible = true
				_quick_bar_bg_p2.texture = _quick_key_res.get_frame_texture(f2)
				_quick_bar_bg_p2.offset = _quick_key_res.get_frame_offset(f2)
				_quick_bar_bg_p2.position = Vector2(324.0, 564.0)
				_quick_bar_bg_p2.visible = true
			else:
				_quick_bar_bg_p1.texture = _quick_key_res.get_frame_texture(0)
				_quick_bar_bg_p1.offset = _quick_key_res.get_frame_offset(0)
				_quick_bar_bg_p1.position = Vector2(153.0, 564.0)
				_quick_bar_bg_p1.visible = true
				_quick_bar_bg_p2.visible = false
		else:
			_quick_bar_bg_p1.visible = false
			_quick_bar_bg_p2.visible = false

	# sub_7E979D / sub_7EAE1D (ca_part1.c:829831-829903):
	# 1P key badges at (243 + i*40, 568); 2P P1 (68 + i*40, 568), P2 (368 + i*40, 568).
	# v24 = (a3 != 0) ? 9 : 3 -> P1 active frames 3..8 (disabled 15..20), P2 active frames 9..14 (disabled 21..26).
	var p1_base_x: float = 68.0 if is_2p else 243.0
	_sync_quick_belt_row(_quick_slots_p1, match_ctrl.get_belt(0), 0, p1_base_x, 568.0, true, 3)
	_sync_quick_belt_row(_quick_slots_p2, match_ctrl.get_belt(1) if is_2p else null, 1, 368.0, 568.0, is_2p, 9)


func _sync_quick_belt_row(widgets: Array[Dictionary], belt: ActiveItemMan, player_idx: int, base_x: float, base_y: float, show_row: bool, key_frame_offset: int) -> void:
	for qi in range(widgets.size()):
		var w: Dictionary = widgets[qi]
		var icon_spr: Sprite2D = w["icon"] as Sprite2D
		var key_spr: Sprite2D = w["key"] as Sprite2D
		var cnt_lbl: Label = w["count"] as Label
		var hit_btn: CACtrlButton = w["btn"] as CACtrlButton

		if not show_row:
			icon_spr.visible = false
			key_spr.visible = false
			cnt_lbl.visible = false
			hit_btn.visible = false
			continue

		var kx: float = base_x + float(qi) * QUICK_SLOT_STEP_X
		var sl: Dictionary = belt.get_slot(qi) if belt != null else {}
		var charges: int = int(sl.get("charges", 0)) if not sl.is_empty() else 0
		var has_item: bool = (charges > 0)
		var usable: bool = has_item and _is_belt_slot_usable(player_idx, sl)

		hit_btn.position = Vector2(kx, base_y - 2.0)
		hit_btn.visible = true
		hit_btn.disabled = not usable

		if _quick_key_res != null and _quick_key_res.is_valid():
			var kf: int = (key_frame_offset + qi) if usable else (key_frame_offset + qi + 12)
			kf = clampi(kf, 0, maxi(_quick_key_res.get_frame_count() - 1, 0))
			key_spr.texture = _quick_key_res.get_frame_texture(kf)
			key_spr.offset = _quick_key_res.get_frame_offset(kf)
			key_spr.position = Vector2(kx, base_y)
			key_spr.visible = true
		else:
			key_spr.visible = false

		if has_item:
			var ivis: Dictionary = _resolve_belt_item_visual(int(sl.get("code", 0)), str(sl.get("template", "")))
			var itex: Texture2D = ivis.get("texture", null) as Texture2D
			if itex != null:
				# sub_7EAE1D @ L829855: icon 25x25 at (kx+4, 591 bottom -> center (kx+16.5, 578.5)), 128/255 alpha when unusable
				icon_spr.texture = itex
				icon_spr.position = Vector2(kx + 16.5, 578.5)
				var sc: float = minf(25.0 / maxf(itex.get_width(), 1.0), 25.0 / maxf(itex.get_height(), 1.0))
				icon_spr.scale = Vector2(minf(sc, 1.0), minf(sc, 1.0))
				icon_spr.modulate.a = 1.0 if usable else 0.5
				icon_spr.visible = true
			else:
				icon_spr.visible = false
			cnt_lbl.text = str(charges)
			cnt_lbl.position = Vector2(kx + 20.0, base_y + 4.0) # sub_7EAE1D @ (v9+20, v34+4)
			cnt_lbl.visible = usable
		else:
			icon_spr.visible = false
			cnt_lbl.visible = false


func _sync_hud() -> void:
	if match_ctrl == null:
		return
	var is_2p: bool = match_ctrl.is_two_player_match()

	# 1. Top-left map title (sub_70D6BE @ 0x70D7BB..0x70D85E: Monster mode shows stage number only)
	var minfo: Dictionary = CAOrigUI.get_map_vn_info(match_ctrl.map_name)
	var is_mon_title: bool = (match_ctrl.ctx != null and (match_ctrl.ctx.selected_game_mode == GameplayEnums.EGameMode.MODE_MONSTER or match_ctrl.ctx.selected_game_mode == GameplayEnums.EGameMode.MODE_MONSTER_SEASON2))
	if _map_title_label != null:
		if is_mon_title:
			var mname: String = match_ctrl.map_name
			var stage_digits: String = ""
			for i: int in range(mname.length() - 1, -1, -1):
				var ch: String = mname[i]
				if ch >= "0" and ch <= "9":
					stage_digits = ch + stage_digits
				else:
					break
			_map_title_label.position = Vector2(46.0, 7.0)
			_map_title_label.text = stage_digits if not stage_digits.is_empty() else str(minfo["name_vn"])
		else:
			_map_title_label.position = Vector2(64.0, 8.0)
			_map_title_label.text = "%s - %s" % [str(minfo["theme_vn"]), str(minfo["name_vn"])]

	# 2. Top-right notice ticker (sub_700F05 @ (647, 38, 140, 12))
	if _notice_ticker_label != null:
		var notice: String = match_ctrl.game_wnd.notice_banner
		if notice == "START!":
			notice = ""
		_notice_ticker_label.text = notice
		_notice_ticker_label.visible = not notice.is_empty()

	# 3. Countdown Timer (Game/Timer), 8 CPortraitWnd Slots, Active Item Box, Bottom Quick-Item Bar
	_sync_timer_hud()
	_sync_portraits_hud()
	_sync_active_item_box(is_2p)
	_sync_quick_item_bar(is_2p)

	# 4. Match Result flow (authentic Game/Win|Lose|Draw banner + GameResultDlgView)
	if match_ctrl.game_stage.round_state == StageEnums.EGameRoundState.ROUND_RESULT:
		_open_result_uidialog()
		var res_code: int = match_ctrl.game_stage.game_result
		if not _fx_result_banner_shown:
			_fx_result_banner_shown = true
			if res_code == GameplayEnums.EGameResult.RESULT_WIN:
				if match_ctrl.monster_component == match_ctrl.stage_clear_component and match_ctrl.stage_clear_component != null:
					play_stage_glyphs([match_ctrl.stage_clear_component.spawn_stage_clear_glyph()])
				elif match_ctrl.game_stage != null and "game_component" in match_ctrl.game_stage and match_ctrl.game_stage.get("game_component") is SnowBearComponent:
					play_stage_glyphs([(match_ctrl.game_stage.get("game_component") as SnowBearComponent).spawn_stage_clear_glyph()])
				else:
					var is_perf: bool = (match_ctrl.game_wnd.notice_banner == "PERFECT!")
					var win_cands: Array[String] = ["Game/Win"]
					if is_perf:
						win_cands = ["Game/Perfect", "Game/Win"]
					_play_event_banner(win_cands, 2.2)
			elif res_code == GameplayEnums.EGameResult.RESULT_DRAW:
				_play_event_banner(["Game/Draw", "Game/Tie"], 2.2)
			else:
				_play_event_banner(["Game/Lose"], 2.2)
		if not _result_dlg_opened:
			_result_dlg_opened = true
			_result_auto_return_timer = RESULT_AUTO_RETURN_SEC
			_open_detailed_result_dlg()
	else:
		_result_dlg_opened = false
		_result_auto_return_timer = -1.0
		_close_result_uidialog()
		var keep_summary: bool = (_stage_clear_holder != null and _stage_clear_holder.visible)
		if not keep_summary and _result_dlg_view != null and _result_dlg_view.visible:
			_result_dlg_view.close_result()
		if _antarctic_result_view != null and _antarctic_result_view.visible:
			_antarctic_result_view.close_dialog()


func _sync_fx_layers() -> void:
	if match_ctrl == null:
		return
	if match_ctrl.game_stage.round_state == StageEnums.EGameRoundState.ROUND_PLAYING:
		var rem_sec: int = match_ctrl.game_wnd.remaining_seconds
		if rem_sec <= 30 and rem_sec > 10 and not _fx_hurry_30_shown:
			_fx_hurry_30_shown = true
			_play_event_banner(["Game/HurryUp"], 1.8)
			if match_ctrl.ctx != null:
				match_ctrl.ctx.emit_sound(AssetEnums.ESoundId.SOUND_HURRY_UP)
		elif rem_sec <= 10 and rem_sec > 0 and not _fx_hurry_10_shown:
			_fx_hurry_10_shown = true
			if match_ctrl.ctx != null:
				match_ctrl.ctx.emit_sound(AssetEnums.ESoundId.SOUND_HURRY_UP)


func _on_rpg_skill_cast(skill_id: String, _level: int) -> void:
	if match_ctrl == null:
		return
	var player: GOBomber = match_ctrl.get_local_bomber()
	if player != null and not player.is_dead and match_ctrl.local_skill_char != null:
		var skill_idx: int = 0 if skill_id in ["power_up", "dodge", "big_snowball"] else 1
		match_ctrl.local_skill_char.use_skill_with_sp(skill_idx, 20, player)
		if player is GORPGBomber:
			(player as GORPGBomber).use_rpg_skill(skill_idx, 20, 3000)


func show_stage_clear_result_board() -> void:
	if _result_dlg_view == null:
		return
	_open_detailed_result_dlg("WIN")


func close_result_dlg_if_open() -> void:
	if _result_dlg_view != null and _result_dlg_view.visible:
		_result_dlg_view.close_result()


func _open_detailed_result_dlg(outcome_override: String = "") -> void:
	if match_ctrl == null:
		return
	if match_ctrl.antarctic_result_dlg != null and _antarctic_result_view != null:
		if _event_banner_holder != null:
			_event_banner_holder.visible = false
		_antarctic_result_view.open_with_models(match_ctrl.antarctic_result_dlg, match_ctrl.antarctic_daily_record_dlg)
		return
	if _result_dlg_view == null:
		return
	var res_code: int = match_ctrl.game_stage.game_result
	var outcome: String = outcome_override if not outcome_override.is_empty() else "DRAW"
	if outcome_override.is_empty():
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
				mode_enum = GameResultDlgView.EResultMode.MODE_SUPER_FIGHTER if ("superfighter" in match_ctrl.map_name.to_lower()) else GameResultDlgView.EResultMode.MODE_NORMAL
	if not match_ctrl.last_reward_summary.is_empty():
		exp_gain = maxi(exp_gain, int(match_ctrl.last_reward_summary.get("total_exp", 0)))
		lucci_gain = maxi(lucci_gain, int(match_ctrl.last_reward_summary.get("total_lucci", 0)))
	var rows: Array = []
	for i in range(match_ctrl.bombers.size()):
		var sl: GameSessionSlot = match_ctrl.game_context.get_slot(i)
		if sl != null and sl.is_ai:
			continue
		var pname: String = match_ctrl.get_slot_display_name(i)
		rows.append({
			"name": pname,
			"is_self": (i == 0),
			"kills": sl.kills if sl != null else 0,
			"exp": exp_gain if i == 0 else maxi(20, int(exp_gain / 2)),
			"lucci": lucci_gain if i == 0 else maxi(30, int(lucci_gain / 2)),
		})
	var cur_lv: int = match_ctrl.ctx.user_dynamic_info.level if (match_ctrl.ctx != null and match_ctrl.ctx.user_dynamic_info != null) else 1
	var mode_title: String = CAOrigUI.get_mode_vn_name(match_ctrl.ctx.selected_game_mode) if match_ctrl.ctx != null else "Classic Battle"
	if _event_banner_holder != null:
		_event_banner_holder.visible = false
	var cur_mode_id: int = match_ctrl.ctx.selected_game_mode if match_ctrl.ctx != null else GameplayEnums.EGameMode.MODE_NORMAL
	var is_pve_mode: bool = (
		cur_mode_id == GameplayEnums.EGameMode.MODE_MONSTER
		or cur_mode_id == GameplayEnums.EGameMode.MODE_MONSTER_SEASON2
		or cur_mode_id == GameplayEnums.EGameMode.MODE_RPG
	)
	var win_team: int = 0 if (outcome == "WIN" or outcome == "LOSE") else -1
	var doc_rows: Array[Dictionary] = []
	for i in range(match_ctrl.bombers.size()):
		var sl: GameSessionSlot = match_ctrl.game_context.get_slot(i)
		if sl != null and sl.is_ai:
			continue
		var pname: String = match_ctrl.get_slot_display_name(i)
		var is_win_row: bool = (outcome == "WIN") if is_pve_mode else ((outcome == "WIN" and i == 0) or (outcome == "LOSE" and i != 0))
		var kills_i: int = sl.kills if sl != null else 0
		var deaths_i: int = sl.deaths if (sl != null and "deaths" in sl) else 0
		var exp_i: int = exp_gain if i == 0 else maxi(20, int(exp_gain / 2))
		var lucci_i: int = lucci_gain if i == 0 else maxi(30, int(lucci_gain / 2))
		var char_id_i: int = match_ctrl.ctx.selected_character_id if (i == 0 and match_ctrl.ctx != null) else 0
		var loadout_i: Dictionary = match_ctrl.ctx.get_active_cosmetic_loadout() if (i == 0 and match_ctrl.ctx != null) else {}
		doc_rows.append({
			"slot_type": GameResultDocument.SLOT_TYPE_PLAYER,
			"name": pname,
			"is_self": (i == 0),
			"char_id": char_id_i,
			"cosmetic_loadout": loadout_i,
			"team_or_rank": 0 if is_win_row else 1,
			"rank": (i + 1),
			"kills": kills_i,
			"deaths": deaths_i,
			"score_total": kills_i,
			"score_bonus": 0,
			"prev_exp": 850 if (i == 0 and leveled_up) else 320,
			"new_exp": clampi((850 + exp_i) % 1000 if (i == 0 and leveled_up) else 320 + exp_i * 4, 0, 999),
			"level": cur_lv if i == 0 else maxi(1, cur_lv - i),
			"exp_gain": exp_i,
			"bonus_exp": 0,
			"lucci_reward": lucci_i,
			"leveled_up": leveled_up if i == 0 else false,
			"badge_mask": 0b101 if is_win_row else 0,
		})
	var doc := GameResultDocument.new(1, 0)
	doc.populate_result(doc_rows, win_team)
	var mode_id: int = match_ctrl.ctx.selected_game_mode if match_ctrl.ctx != null else GameplayEnums.EGameMode.MODE_NORMAL
	var mode_key: String = _resolve_result_mode_key(mode_id, match_ctrl.map_name)
	if mode_enum == GameResultDlgView.EResultMode.MODE_NORMAL or mode_enum == GameResultDlgView.EResultMode.MODE_AI_BATTLE or mode_key == "stage_clear" or mode_key == "ai_battle":
		# Per IDA sub_7560FB, CGOAllClearGlyph/CGOStageClearGlyph replaces Game/Win (mutually exclusive).
		var has_clear_glyph: bool = (_stage_clear_holder != null and _stage_clear_holder.visible and not _stage_glyph_entries.is_empty())
		_result_dlg_view.open_from_document(doc, 1, 0, mode_key, mode_title, not has_clear_glyph)
	else:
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


static func _resolve_result_mode_key(mode_id: int, p_map_name: String) -> String:
	if "superfighter" in p_map_name.to_lower():
		return "super_fighter"
	match mode_id:
		GameplayEnums.EGameMode.MODE_SNOWBALL_FIGHT:
			return "snowball_fight"
		GameplayEnums.EGameMode.MODE_MONSTER:
			return "stage_clear"
		GameplayEnums.EGameMode.MODE_MONSTER_SEASON2:
			return "mon_season2"
		GameplayEnums.EGameMode.MODE_RPG:
			return "rpg"
		GameplayEnums.EGameMode.MODE_AI_BATTLE:
			return "ai_battle"
		GameplayEnums.EGameMode.MODE_ZOMBIE:
			return "zombie"
		GameplayEnums.EGameMode.MODE_CONFUSED_FIGHT:
			return "confused_fight"
		GameplayEnums.EGameMode.MODE_GOLD_FLAG:
			return "gold_flag"
		GameplayEnums.EGameMode.MODE_CAPTAIN:
			return "captain"
		GameplayEnums.EGameMode.MODE_SURVIVAL:
			return "survival"
		_:
			return "normal"


static func mode_name(mode_id: int) -> String:
	return CAOrigUI.get_mode_vn_name(mode_id)
