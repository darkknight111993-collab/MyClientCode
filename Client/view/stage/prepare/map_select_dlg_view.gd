# @orig_class: CMapSelectDialog, CMapSelectDialogStrategy, CMapSelectNormalStrategy, CMapSelectAIBattleStrategy, CMapSelectRPGStrategy, CMapSelectStageClearStrategy
# @port_phase: P3_3_LOBBY_PREPARE
class_name MapSelectDlgView
extends CAUIPanel

# Authentic Crazy Arcade Map Selection Dialog mirroring CMapSelectDialog
# (ca_part1.c:474073-478793: sub_647FA0, sub_648692, sub_6488C6, sub_648AF8,
#  sub_648EA4, sub_648F3F, sub_649843, sub_649CFE, sub_64A1BB, sub_64BFB3, sub_64C890).
# Zero invented UI elements & zero hand-drawn fallback frames when sprites are absent.

signal map_confirmed(map_name: String)
signal dialog_closed

const VISIBLE_ROWS: int = 21
const ROW_H: float = 14.0
const LIST_X: float = 195.0
const LIST_Y0: float = 124.0
const LIST_TEXT_Y0: float = 125.0
const TREE_BTN_X: float = 193.0
const TREE_BTN_Y0: float = 123.0
const TREE_ICON_X: float = 198.0
const BM_BTN_X: float = 427.0
const BM_ICON_X: float = 437.0
const MAX_BOOKMARKS: int = 50
const DOUBLE_CLICK_MS: int = 380

# Exact C RGB colors from ca_part1.c
const COL_HEADER := Color8(0, 109, 195)            # sub_64BFB3 (ca_part1.c:477447)
const COL_SEL_TEXT := Color8(255, 216, 2)          # sub_64C890 / sub_64A1BB (ca_part1.c:476081, 477822)
const COL_SEL_OUTLINE := Color8(0, 49, 91)         # sub_64C890 / sub_64A1BB (ca_part1.c:476082, 477823)
const COL_ROW_TEXT := Color8(15, 255, 247)         # sub_64C890 (ca_part1.c:477843)
const COL_ROW_OUTLINE := Color8(0, 44, 112)        # sub_64C890 (ca_part1.c:477844)
const COL_LOCKED_TEXT := Color8(96, 137, 173)      # sub_64C890 (ca_part1.c:477831)
const COL_INFO_LBL := Color8(37, 195, 255)         # sub_64A1BB (ca_part1.c:476346)
const COL_INFO_LBL_OUT := Color8(7, 95, 184)       # sub_64A1BB (ca_part1.c:476347)
const COL_INFO_VAL := Color8(15, 255, 247)         # sub_64A1BB (ca_part1.c:476359)
const COL_INFO_VAL_OUT := Color8(2, 82, 164)       # sub_64A1BB (ca_part1.c:476360)
const COL_DESC_HEX: String = "#77FFF7"             # sub_6488C6 RGB(119, 255, 247) (ca_part1.c:474912)
const COL_DESC_OUT := Color8(2, 82, 164)           # sub_6488C6 RGB(2, 82, 164) (ca_part1.c:474913)
const COL_RANDOM_TEXT := Color8(255, 207, 30)      # sub_649843 RGB(255, 207, 30) (ca_part1.c:475561)
const COL_BLACK := Color8(0, 0, 0)

var all_maps: Array[String] = []
var active_mode_id: int = GameplayEnums.EGameMode.MODE_NORMAL
var _is_renew: bool = true
var _show_all: bool = false
var _expanded_groups: Dictionary = {}              # group_key -> bool
var _bookmarked_maps: Array[String] = []           # ordered bookmarked map names (max 50)
var _visible_rows: Array[Dictionary] = []          # flattened tree rows
var _scroll_top: int = 0
var _selected_row_idx: int = -1
var _selected_map: String = ""                     # concrete map name (empty if header selected)
var _hovered_row: int = -1
var _has_bg_sprite: bool = false
var _img_lib: CAImageLib = null

# Shared C sprites loaded in sub_648692 / sub_648F3F
var _spr_select_bar: CAImageResource = null        # this+47984 (aPrepareDlgPreS_3 / _4)
var _spr_over_bar: CAImageResource = null          # this+47988 (aPrepareDlgPreO / _0)
var _spr_tree_icon: CAImageResource = null         # this+47992 (aPrepareDlgPreS_5)
var _spr_authority: CAImageResource = null         # this+47996 (Theme/Authority)
var _spr_bookmark_icon: CAImageResource = null     # this+48000 (aPrepareDlgPreI)
var _spr_pre_img: CAImageResource = null           # this+49316 (Prepare/PRE_Img, frame 11 = diff star)
var _spr_level_icons: CAImageResource = null       # sub_9057D2 (Etc/LevelIcons)
var _spr_sf_logo: CAImageResource = null           # sub_647C70 (Lobby/Superfighterspicon @ 129, 182)
var _spr_rpg_hidemap: CAImageResource = null       # CMapSelectRPGStrategy (RPG/RPG_HideMap @ 24, 263)
var _theme_spr_cache: Dictionary = {}              # theme_key -> CAImageResource
var _preview_spr_cache: Dictionary = {}            # map_name -> CAImageResource

# Authentic CMapSelectDialog child controls ONLY (ca_part1.c:475238-475488)
var _row_btns: Array[CACtrlButton] = []            # ID 1600..1620 (this+1660)
var _tree_btns: Array[CACtrlButton] = []           # ID 1800..1820 (this+16612)
var _row_bm_btns: Array[CACtrlButton] = []         # ID 3000..3020 (this+31564, Renew only)
var _draw_overlay: Control = null                  # OnDraw canvas (sub_647FA0 + sub_64A1BB + sub_64BFB3 + sub_647C70)
var _btn_list_avail: CACtrlButton = null           # ID 1200 (this+236)
var _btn_list_all: CACtrlButton = null             # ID 1201 (this+948)
var _scroll_bar: CACtrlScrollBar = null            # ID 1000 (this+48844)
var _desc_view: CACtrlMsgView = null               # this+48004 (CCtrlMsgView)
var _btn_ok: CACtrlButton = null                   # ID 1 (this+46560)
var _btn_cancel: CACtrlButton = null               # ID 2 (this+47272)

var _last_click_row: int = -1
var _last_click_ms: int = 0


# @c_ref: sub_648BBA
func _init() -> void:
	# CMapSelectDialog centered on 800x600 (Prepare/Dlg_PRE-SelMap_Renew ~548x492 -> pos 126, 54)
	super._init(3380, Vector2(126.0, 54.0), Vector2(548.0, 492.0))
	visible = false
	draw_fallback_frame = false
	_build_ui()


func _is_rpg_mode() -> bool:
	return active_mode_id == GameplayEnums.EGameMode.MODE_RPG


func _is_stage_clear_or_ai_mode() -> bool:
	return (
		active_mode_id == GameplayEnums.EGameMode.MODE_MONSTER
		or active_mode_id == GameplayEnums.EGameMode.MODE_MONSTER_SEASON2
		or active_mode_id == GameplayEnums.EGameMode.MODE_AI_BATTLE
	)


func _can_show_all() -> bool:
	# CMapSelectDialogStrategy::sub_64B0DD (RPG disables ListAvailable/ListAll toggle)
	return not _is_rpg_mode()


func _should_use_renew() -> bool:
	# sub_647DAD (ca_part1.c:474261-474275): Renew enabled for selectable non-RPG modes
	return not _is_rpg_mode()


# @c_ref: sub_648692
func bind_image_lib(p_img_lib: CAImageLib) -> void:
	_img_lib = p_img_lib
	_theme_spr_cache.clear()
	_preview_spr_cache.clear()
	if p_img_lib == null:
		return
	_reload_mode_sprites()
	_refresh_row_controls()
	if _draw_overlay != null:
		_draw_overlay.queue_redraw()


func _reload_mode_sprites() -> void:
	if _img_lib == null:
		return
	var bg_key: String = "map_select_renew" if _is_renew else "map_select_legacy"
	var bg: CAImageResource = _img_lib.load_sprite_candidates(CAUISkinRegistry.get_dialog_backgrounds(bg_key))
	_has_bg_sprite = (bg != null and bg.is_valid())
	if _has_bg_sprite:
		set_bg_image(bg, true)
		if size.x > 0.0 and size.y > 0.0:
			var centered := Vector2(roundf((800.0 - size.x) * 0.5), roundf((600.0 - size.y) * 0.5))
			set_orig_pos(centered.x, centered.y)
			if _draw_overlay != null:
				_draw_overlay.size = size
	else:
		set_bg_image(null, false)

	var sel_bar_key: String = "prepare_map_select_bar_renew" if _is_renew else "prepare_map_select_bar"
	var over_bar_key: String = "prepare_map_over_bar_renew" if _is_renew else "prepare_map_over_bar"
	_spr_select_bar = _img_lib.load_sprite_candidates(CAUISkinRegistry.get_button_candidates(sel_bar_key))
	_spr_over_bar = _img_lib.load_sprite_candidates(CAUISkinRegistry.get_button_candidates(over_bar_key))
	_spr_tree_icon = _img_lib.load_sprite_candidates(CAUISkinRegistry.get_button_candidates("prepare_map_tree_icon"))
	_spr_bookmark_icon = _img_lib.load_sprite_candidates(CAUISkinRegistry.get_button_candidates("prepare_map_bookmark_icon"))
	_spr_authority = _img_lib.load_sprite_candidates(CAUISkinRegistry.get_button_candidates("prepare_map_authority"))
	_spr_pre_img = _img_lib.load_sprite_candidates(CAUISkinRegistry.get_button_candidates("prepare_img"))
	_spr_level_icons = _img_lib.load_sprite_candidates([LevelIconDrawer.get_sprite_key()])
	_spr_sf_logo = _img_lib.load_sprite_candidates(CAUISkinRegistry.get_button_candidates("prepare_sf_logo"))
	_spr_rpg_hidemap = _img_lib.load_sprite_candidates(CAUISkinRegistry.get_button_candidates("prepare_map_rpg_hidemap"))

	CAUISkinRegistry.bind_button(_btn_list_avail, _img_lib, "prepare_map_list_avail", "", Vector2(132.0, 26.0), "blue", false)
	CAUISkinRegistry.bind_button(_btn_list_all, _img_lib, "prepare_map_list_all", "", Vector2(132.0, 26.0), "blue", false)
	CAUISkinRegistry.bind_button(_btn_ok, _img_lib, "common_ok", "", Vector2(102.0, 32.0), "yellow", false)
	CAUISkinRegistry.bind_button(_btn_cancel, _img_lib, "common_cancel", "", Vector2(102.0, 32.0), "red", false)

	if _scroll_bar != null:
		_scroll_bar.bind_sprites(_img_lib)
		_scroll_bar.set_no_fallback_draw(true)


func set_map_catalog(maps: Array) -> void:
	all_maps.clear()
	for m: Variant in maps:
		var s: String = str(m).strip_edges()
		if not s.is_empty() and not all_maps.has(s):
			all_maps.append(s)
	_rebuild_tree_rows(false)


func set_mode_id(p_mode_id: int) -> void:
	active_mode_id = p_mode_id
	_is_renew = _should_use_renew()
	_apply_layout_for_mode()
	if _img_lib != null:
		_reload_mode_sprites()


# @c_ref: sub_64B0E7
func open_dialog(current_map: String = "", p_mode_id: int = -1) -> void:
	if p_mode_id >= 0:
		active_mode_id = p_mode_id
	_is_renew = _should_use_renew()
	_show_all = false
	_hovered_row = -1
	_last_click_row = -1
	_apply_layout_for_mode()
	if _img_lib != null:
		_reload_mode_sprites()

	# sub_64B0E7 (ca_part1.c:476563-476582): auto-expand current map's theme group on open
	_expanded_groups.clear()
	_selected_map = current_map.strip_edges()
	var cur_theme: String = CAOrigUI.get_map_theme_key(_selected_map) if not _selected_map.is_empty() else ""
	if not cur_theme.is_empty():
		_expanded_groups[cur_theme] = true

	_set_show_all_tab(false)
	visible = true


func close_dialog() -> void:
	visible = false
	dialog_closed.emit()


# @c_ref: sub_648657, sub_6483F9, sub_64784C
func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			if _scroll_bar != null:
				_scroll_bar.scroll_by(-3)
			accept_event()
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			if _scroll_bar != null:
				_scroll_bar.scroll_by(3)
			accept_event()


func _unhandled_key_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey:
		var ke: InputEventKey = event as InputEventKey
		if not ke.pressed or ke.echo:
			return
		match ke.keycode:
			KEY_UP:
				_move_selection_by(-1)
				get_viewport().set_input_as_handled()
			KEY_DOWN:
				_move_selection_by(1)
				get_viewport().set_input_as_handled()
			KEY_ENTER, KEY_KP_ENTER:
				if _btn_ok != null and not _btn_ok.disabled:
					_confirm()
				get_viewport().set_input_as_handled()
			KEY_ESCAPE:
				close_dialog()
				get_viewport().set_input_as_handled()


func _move_selection_by(delta: int) -> void:
	if _visible_rows.is_empty():
		return
	var next_idx: int = clampi((_selected_row_idx if _selected_row_idx >= 0 else 0) + delta, 0, _visible_rows.size() - 1)
	_select_row_index(next_idx, true)


# @c_ref: sub_648F3F
func _build_ui() -> void:
	# 1. 21 virtualized map row hit buttons (ID 1600..1620 @ (195, 124 + 14*i), ca_part1.c:475315-475346)
	var row_w: float = 300.0 if _is_renew else 224.0
	for i: int in range(VISIBLE_ROWS):
		var ry: float = LIST_Y0 + float(i) * ROW_H
		var row_btn := CACtrlButton.new(1600 + i, Vector2(LIST_X, ry))
		row_btn.no_fallback_draw = true
		row_btn.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
		row_btn.click_sound_wave = "Bt_c_Pop"
		row_btn.hover_sound_wave = ""
		row_btn.bind_sprite(null, [], Vector2(LIST_X, ry), "", Vector2(row_w, ROW_H), "blue", true)
		row_btn.size = Vector2(row_w, ROW_H)
		row_btn.custom_minimum_size = Vector2(row_w, ROW_H)
		var ridx: int = i
		row_btn.pressed.connect(func() -> void: _on_row_pressed(ridx))
		row_btn.mouse_entered.connect(func() -> void: _on_row_hover(ridx, true))
		row_btn.mouse_exited.connect(func() -> void: _on_row_hover(ridx, false))
		add_child(row_btn)
		_row_btns.append(row_btn)

	# 2. 21 tree expand/collapse buttons (ID 1800..1820 @ (193, 123 + 14*i) 21x14, ca_part1.c:475347-475368)
	for i: int in range(VISIBLE_ROWS):
		var ty: float = TREE_BTN_Y0 + float(i) * ROW_H
		var tbtn := CACtrlButton.new(1800 + i, Vector2(TREE_BTN_X, ty))
		tbtn.no_fallback_draw = true
		tbtn.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
		tbtn.click_sound_wave = "Bt_c_Pop"
		tbtn.hover_sound_wave = ""
		tbtn.bind_sprite(null, [], Vector2(TREE_BTN_X, ty), "", Vector2(21.0, 14.0), "blue", true)
		tbtn.size = Vector2(21.0, 14.0)
		tbtn.custom_minimum_size = Vector2(21.0, 14.0)
		var tidx: int = i
		tbtn.pressed.connect(func() -> void: _on_tree_toggle_pressed(tidx))
		add_child(tbtn)
		_tree_btns.append(tbtn)

	# 3. 21 bookmark buttons (ID 3000..3020 @ (427, 124 + 14*i), ca_part1.c:475369-475401)
	for i: int in range(VISIBLE_ROWS):
		var by: float = LIST_Y0 + float(i) * ROW_H
		var bbtn := CACtrlButton.new(3000 + i, Vector2(BM_BTN_X, by))
		bbtn.no_fallback_draw = true
		bbtn.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
		bbtn.click_sound_wave = "Bt_c_Pop"
		bbtn.hover_sound_wave = ""
		bbtn.bind_sprite(null, [], Vector2(BM_BTN_X, by), "", Vector2(21.0, ROW_H), "yellow", true)
		bbtn.size = Vector2(21.0, ROW_H)
		bbtn.custom_minimum_size = Vector2(21.0, ROW_H)
		var bidx: int = i
		bbtn.pressed.connect(func() -> void: _on_bookmark_pressed(bidx))
		add_child(bbtn)
		_row_bm_btns.append(bbtn)

	# 4. Authentic OnDraw canvas overlay (MOUSE_FILTER_IGNORE so all clicks hit buttons cleanly)
	_draw_overlay = Control.new()
	_draw_overlay.position = Vector2.ZERO
	_draw_overlay.size = size
	_draw_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_draw_overlay.draw.connect(_on_draw_overlay)
	add_child(_draw_overlay)

	# 5. ListAvailable tab (ID 1200 @ (223, 65) Renew / (193, 65) Legacy, ca_part1.c:475242-475256)
	_btn_list_avail = CACtrlButton.new(1200, Vector2(223.0, 65.0))
	_btn_list_avail.no_fallback_draw = true
	_btn_list_avail.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
	_btn_list_avail.click_sound_wave = "Bt_c_Pop"
	_btn_list_avail.bind_sprite(null, [], Vector2(223.0, 65.0), "", Vector2(132.0, 26.0), "blue", true)
	_btn_list_avail.pressed.connect(func() -> void: _set_show_all_tab(false))
	add_child(_btn_list_avail)

	# 6. ListAll tab (ID 1201 @ (363, 65) Renew / (319, 65) Legacy, ca_part1.c:475279-475292)
	_btn_list_all = CACtrlButton.new(1201, Vector2(363.0, 65.0))
	_btn_list_all.no_fallback_draw = true
	_btn_list_all.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
	_btn_list_all.click_sound_wave = "Bt_c_Pop"
	_btn_list_all.bind_sprite(null, [], Vector2(363.0, 65.0), "", Vector2(132.0, 26.0), "blue", true)
	_btn_list_all.pressed.connect(func() -> void: _set_show_all_tab(true))
	add_child(_btn_list_all)

	# 7. Vertical ScrollBar (ID 1000 @ (500, 124) Renew / (423, 124) Legacy, 19x303, ca_part1.c:475453-475466)
	_scroll_bar = CACtrlScrollBar.new(1000, CACtrlScrollBar.EOrientation.VERTICAL, Vector2(19.0, 303.0))
	_scroll_bar.position = Vector2(500.0, 124.0)
	_scroll_bar.set_no_fallback_draw(true)
	_scroll_bar.scroll_changed.connect(_on_scroll_changed)
	add_child(_scroll_bar)

	# 8. Description CCtrlMsgView (this+48004 @ (30, 289, 143, 136) / Rank modes (32, 310, 143, 136), ca_part1.c:475467-475488)
	_desc_view = CACtrlMsgView.new(48004, Vector2(143.0, 136.0))
	_desc_view.position = Vector2(30.0, 289.0)
	_desc_view.set_no_fallback_draw(true, 11)
	if _desc_view._rtl != null:
		_desc_view._rtl.scroll_following = false
		_desc_view._rtl.add_theme_color_override("font_outline_color", COL_DESC_OUT)
		_desc_view._rtl.add_theme_constant_override("outline_size", 2)
	add_child(_desc_view)

	# 9. OK Button (ID 1 @ (160, 447) Renew / (126, 447) Legacy, Etc/BtOk, ca_part1.c:475402-475433)
	_btn_ok = CACtrlButton.new(1, Vector2(160.0, 447.0))
	_btn_ok.no_fallback_draw = true
	_btn_ok.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
	_btn_ok.click_sound_wave = "Bt_c_Ok"
	_btn_ok.bind_sprite(null, [], Vector2(160.0, 447.0), "", Vector2(102.0, 32.0), "yellow", true)
	_btn_ok.pressed.connect(_confirm)
	add_child(_btn_ok)

	# 10. Cancel Button (ID 2 @ (277, 447) Renew / (242, 447) Legacy, Etc/BtCancel, ca_part1.c:475434-475452)
	_btn_cancel = CACtrlButton.new(2, Vector2(277.0, 447.0))
	_btn_cancel.no_fallback_draw = true
	_btn_cancel.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
	_btn_cancel.click_sound_wave = "Bt_c_Out"
	_btn_cancel.bind_sprite(null, [], Vector2(277.0, 447.0), "", Vector2(102.0, 32.0), "red", true)
	_btn_cancel.pressed.connect(close_dialog)
	add_child(_btn_cancel)


func _apply_layout_for_mode() -> void:
	# Exact Renew vs Legacy coordinates from sub_648F3F (ca_part1.c:475244-475481)
	if _btn_list_avail != null:
		_btn_list_avail.set_orig_pos(223.0 if _is_renew else 193.0, 65.0)
	if _btn_list_all != null:
		_btn_list_all.set_orig_pos(363.0 if _is_renew else 319.0, 65.0)
	if _btn_ok != null:
		_btn_ok.set_orig_pos(160.0 if _is_renew else 126.0, 447.0)
	if _btn_cancel != null:
		_btn_cancel.set_orig_pos(277.0 if _is_renew else 242.0, 447.0)
	if _scroll_bar != null:
		_scroll_bar.position = Vector2(500.0 if _is_renew else 423.0, 124.0)
	if _desc_view != null:
		if _is_stage_clear_or_ai_mode():
			_desc_view.position = Vector2(32.0, 310.0)
		else:
			_desc_view.position = Vector2(30.0, 289.0)
		_desc_view.size = Vector2(143.0, 136.0)
		_desc_view.custom_minimum_size = Vector2(143.0, 136.0)
	var row_w: float = 300.0 if _is_renew else 224.0
	for rb: CACtrlButton in _row_btns:
		rb.size = Vector2(row_w, ROW_H)
		rb.custom_minimum_size = Vector2(row_w, ROW_H)


# @c_ref: sub_648EA4
func _set_show_all_tab(show_all_val: bool) -> void:
	_show_all = show_all_val and _can_show_all()
	if _can_show_all():
		if _btn_list_avail != null:
			_btn_list_avail.enable_btn(_show_all)
		if _btn_list_all != null:
			_btn_list_all.enable_btn(not _show_all)
	else:
		if _btn_list_avail != null:
			_btn_list_avail.enable_btn(false)
		if _btn_list_all != null:
			_btn_list_all.enable_btn(false)
	_rebuild_tree_rows(true)


# @c_ref: sub_648E3D
func _rebuild_tree_rows(ensure_visible: bool) -> void:
	var mode_maps: Array[String] = CAOrigUI.filter_maps_for_mode(all_maps, active_mode_id)
	if mode_maps.is_empty():
		mode_maps = all_maps.duplicate()
	var mode_set: Dictionary = {}
	for mm: String in mode_maps:
		mode_set[mm] = true

	var active_list: Array[String] = all_maps.duplicate() if _show_all else mode_maps
	_visible_rows.clear()

	# 1. BookMark collapsible group at top in Renew mode (sub_649CFE / sub_647E24)
	if _is_renew:
		var bm_in_view: Array[String] = []
		for bm_name: String in _bookmarked_maps:
			if active_list.has(bm_name):
				bm_in_view.append(bm_name)
		if not bm_in_view.is_empty():
			var bm_expanded: bool = bool(_expanded_groups.get("__BOOKMARK__", true))
			_visible_rows.append({
				"kind": "bookmark_header",
				"id": "__BOOKMARK__",
				"map_name": "",
				"theme_key": "BookMarkRandom",
				"display_name": "Đánh dấu",
				"desc_vn": "Danh sách bản đồ đánh dấu yêu thích của bạn.",
				"is_header": true,
				"collapsible": true,
				"expanded": bm_expanded,
				"group_key": "__BOOKMARK__",
				"in_bookmark_section": true,
				"selectable": true,
				"max_players": 0,
				"min_level": 1,
				"difficulty": 0,
				"rank_str": "--",
				"children": bm_in_view,
			})
			if bm_expanded:
				for bm_map: String in bm_in_view:
					_visible_rows.append(_make_map_row(bm_map, true, mode_set.has(bm_map)))

	# 2. Theme groups with collapsible headers & indented child maps (sub_647FA0 / sub_647BF5)
	var themes: Array[Dictionary] = CAOrigUI.get_themes_for_maps(active_list)
	var grouped: Dictionary = {}
	for mname: String in active_list:
		var tk: String = CAOrigUI.get_map_theme_key(mname)
		if tk.is_empty():
			tk = "Other"
		if not grouped.has(tk):
			grouped[tk] = []
		(grouped[tk] as Array).append(mname)

	# If nothing expanded yet and current map isn't found, expand first theme so list is immediately actionable
	var any_theme_expanded: bool = false
	for th_check: Dictionary in themes:
		var tk_check: String = str(th_check.get("theme_key", ""))
		if bool(_expanded_groups.get(tk_check, false)):
			any_theme_expanded = true
			break
	if not any_theme_expanded and not themes.is_empty():
		var first_tk: String = str(themes[0].get("theme_key", ""))
		if not first_tk.is_empty():
			_expanded_groups[first_tk] = true

	for th: Dictionary in themes:
		var tk: String = str(th.get("theme_key", ""))
		var tname_vn: String = str(th.get("sub_category_vi", th.get("theme_vn", tk)))
		var child_maps: Array = grouped.get(tk, []) as Array
		if child_maps.is_empty():
			continue
		var is_exp: bool = bool(_expanded_groups.get(tk, false))
		var first_info: Dictionary = CAOrigUI.get_map_vn_info(str(child_maps[0]))
		_visible_rows.append({
			"kind": "theme_header",
			"id": "__THEME__:%s" % tk,
			"map_name": "",
			"theme_key": tk,
			"display_name": tname_vn,
			"desc_vn": str(first_info.get("desc_vn", "Chọn ngẫu nhiên một bản đồ trong chủ đề %s." % tname_vn)),
			"is_header": true,
			"collapsible": true,
			"expanded": is_exp,
			"group_key": tk,
			"in_bookmark_section": false,
			"selectable": true,
			"max_players": 0,
			"min_level": 1,
			"difficulty": 0,
			"rank_str": "--",
			"children": child_maps,
		})
		if is_exp:
			for cm: Variant in child_maps:
				var cm_name: String = str(cm)
				_visible_rows.append(_make_map_row(cm_name, false, mode_set.has(cm_name)))

	# Re-resolve selected row index (sub_648AF8 / sub_64832E)
	var target_idx: int = -1
	if not _selected_map.is_empty():
		for i: int in range(_visible_rows.size()):
			var r: Dictionary = _visible_rows[i]
			if not bool(r.get("is_header", false)) and str(r.get("map_name", "")) == _selected_map:
				target_idx = i
				break
	if target_idx < 0 and _selected_row_idx >= 0 and _selected_row_idx < _visible_rows.size():
		target_idx = _selected_row_idx
	if target_idx < 0 and not _visible_rows.is_empty():
		# Prefer first concrete selectable map, otherwise row 0
		for i: int in range(_visible_rows.size()):
			if not bool(_visible_rows[i].get("is_header", false)) and bool(_visible_rows[i].get("selectable", true)):
				target_idx = i
				break
		if target_idx < 0:
			target_idx = 0

	var max_scroll: int = maxi(0, _visible_rows.size() - VISIBLE_ROWS)
	if _scroll_bar != null:
		_scroll_bar.configure_range(0, max_scroll, VISIBLE_ROWS, 1)
	_scroll_top = clampi(_scroll_top, 0, max_scroll)
	_select_row_index(target_idx, ensure_visible)


func _make_map_row(map_name: String, in_bm: bool, is_selectable: bool) -> Dictionary:
	var info: Dictionary = CAOrigUI.get_map_vn_info(map_name)
	var meta: Dictionary = CAOrigUI.get_map_meta(map_name)
	var tk: String = str(info.get("theme_key", ""))
	var min_lv: int = maxi(1, int(meta.get("min_level", meta.get("level", 1))))
	var diff: int = clampi(int(meta.get("difficulty", meta.get("diff", 2))), 1, 5)
	return {
		"kind": "map",
		"id": ("bm:" + map_name) if in_bm else map_name,
		"map_name": map_name,
		"theme_key": tk,
		"display_name": str(info.get("name_vn", map_name)),
		"desc_vn": str(info.get("desc_vn", "")),
		"is_header": false,
		"collapsible": false,
		"expanded": false,
		"group_key": tk,
		"in_bookmark_section": in_bm,
		"selectable": is_selectable,
		"max_players": int(info.get("max_players", 8)),
		"min_level": min_lv,
		"difficulty": diff,
		"rank_str": "--",
		"rpg_lv_min": min_lv,
		"rpg_lv_max": maxi(min_lv, int(meta.get("max_level", min_lv + 10))),
	}


# @c_ref: sub_648AF8, sub_6488C6, sub_64832E
func _select_row_index(row_idx: int, ensure_visible: bool = false) -> void:
	if row_idx < 0 or row_idx >= _visible_rows.size():
		_selected_row_idx = -1
		_selected_map = ""
		if _btn_ok != null:
			_btn_ok.enable_btn(false)
		_update_description_box()
		_refresh_row_controls()
		return

	_selected_row_idx = row_idx
	var row: Dictionary = _visible_rows[_selected_row_idx]
	_selected_map = str(row.get("map_name", ""))
	if _btn_ok != null:
		_btn_ok.enable_btn(bool(row.get("selectable", true)))

	if ensure_visible:
		var max_scroll: int = maxi(0, _visible_rows.size() - VISIBLE_ROWS)
		if _selected_row_idx < _scroll_top:
			_scroll_top = clampi(_selected_row_idx, 0, max_scroll)
		elif _selected_row_idx >= _scroll_top + VISIBLE_ROWS:
			_scroll_top = clampi(_selected_row_idx - VISIBLE_ROWS + 1, 0, max_scroll)
		if _scroll_bar != null:
			_scroll_bar.set_scroll_pos(_scroll_top, false)

	_update_description_box()
	_refresh_row_controls()


# @c_ref: sub_6488C6
func _update_description_box() -> void:
	if _desc_view == null:
		return
	_desc_view.clear_messages()
	if _selected_row_idx < 0 or _selected_row_idx >= _visible_rows.size():
		return
	var row: Dictionary = _visible_rows[_selected_row_idx]
	var desc_text: String = str(row.get("desc_vn", "")).strip_edges()
	if _desc_view._rtl != null:
		_desc_view._rtl.text = "[color=%s]%s[/color]" % [COL_DESC_HEX, CACtrlMsgView._escape_bbcode(desc_text)]


# @c_ref: sub_647E24
func _refresh_row_controls() -> void:
	for i: int in range(VISIBLE_ROWS):
		var data_idx: int = _scroll_top + i
		var rb: CACtrlButton = _row_btns[i]
		var tb: CACtrlButton = _tree_btns[i]
		var bb: CACtrlButton = _row_bm_btns[i]
		if data_idx >= 0 and data_idx < _visible_rows.size():
			var row: Dictionary = _visible_rows[data_idx]
			var is_collapsible: bool = bool(row.get("collapsible", false))
			var can_bm: bool = _is_renew and not bool(row.get("is_header", false)) and bool(row.get("selectable", true))
			rb.visible = true
			rb.enable_btn(true)
			tb.visible = is_collapsible
			tb.enable_btn(is_collapsible)
			bb.visible = can_bm
			bb.enable_btn(can_bm)
		else:
			rb.visible = false
			rb.enable_btn(false)
			tb.visible = false
			tb.enable_btn(false)
			bb.visible = false
			bb.enable_btn(false)
	if _draw_overlay != null:
		_draw_overlay.queue_redraw()


func _on_scroll_changed(pos: int) -> void:
	var max_scroll: int = maxi(0, _visible_rows.size() - VISIBLE_ROWS)
	_scroll_top = clampi(pos, 0, max_scroll)
	_refresh_row_controls()


func _on_row_hover(slot_idx: int, entered: bool) -> void:
	if entered:
		_hovered_row = slot_idx
	elif _hovered_row == slot_idx:
		_hovered_row = -1
	if _draw_overlay != null:
		_draw_overlay.queue_redraw()


# @c_ref: sub_649CFE, sub_648D37
func _on_row_pressed(slot_idx: int) -> void:
	var data_idx: int = _scroll_top + slot_idx
	if data_idx < 0 or data_idx >= _visible_rows.size():
		return
	var now_ms: int = Time.get_ticks_msec()
	var is_double_click: bool = (data_idx == _last_click_row and (now_ms - _last_click_ms) <= DOUBLE_CLICK_MS)
	_last_click_row = data_idx
	_last_click_ms = now_ms

	var row: Dictionary = _visible_rows[data_idx]
	_select_row_index(data_idx, false)

	# sub_649CFE (ca_part1.c:475906-475915): clicking a collapsed header expands it
	if bool(row.get("collapsible", false)) and not bool(row.get("expanded", false)):
		var gkey: String = str(row.get("group_key", ""))
		_expanded_groups[gkey] = true
		_rebuild_tree_rows(false)
		return

	# sub_648D37 (ca_part1.c:475063-475110): double-clicking a selectable row confirms immediately
	if is_double_click and bool(row.get("selectable", true)):
		_confirm()


# @c_ref: sub_649CFE (ID 1800..1820)
func _on_tree_toggle_pressed(slot_idx: int) -> void:
	var data_idx: int = _scroll_top + slot_idx
	if data_idx < 0 or data_idx >= _visible_rows.size():
		return
	var row: Dictionary = _visible_rows[data_idx]
	if not bool(row.get("collapsible", false)):
		return
	var gkey: String = str(row.get("group_key", ""))
	var cur_exp: bool = bool(_expanded_groups.get(gkey, false))
	_expanded_groups[gkey] = not cur_exp
	_rebuild_tree_rows(false)


# @c_ref: sub_649CFE (ID 3000..3020), sub_647D05, sub_647D59
func _on_bookmark_pressed(slot_idx: int) -> void:
	var data_idx: int = _scroll_top + slot_idx
	if data_idx < 0 or data_idx >= _visible_rows.size():
		return
	var row: Dictionary = _visible_rows[data_idx]
	var mname: String = str(row.get("map_name", ""))
	if mname.is_empty():
		return
	var in_bm_section: bool = bool(row.get("in_bookmark_section", false))
	var existing_idx: int = _bookmarked_maps.find(mname)
	if existing_idx >= 0 or in_bm_section:
		if existing_idx >= 0:
			_bookmarked_maps.remove_at(existing_idx)
	else:
		if _bookmarked_maps.size() >= MAX_BOOKMARKS:
			return
		_bookmarked_maps.append(mname)
		_expanded_groups["__BOOKMARK__"] = true
	_rebuild_tree_rows(false)


# @c_ref: sub_649CFE (ID 1), sub_6487DC
func _confirm() -> void:
	var chosen: String = ""
	if _selected_row_idx >= 0 and _selected_row_idx < _visible_rows.size():
		var row: Dictionary = _visible_rows[_selected_row_idx]
		if not bool(row.get("selectable", true)):
			return
		if bool(row.get("is_header", false)):
			var children: Array = row.get("children", []) as Array
			if not children.is_empty():
				chosen = str(children[randi() % children.size()])
		else:
			chosen = str(row.get("map_name", ""))
	if chosen.is_empty() and not _selected_map.is_empty():
		chosen = _selected_map
	if chosen.is_empty():
		return
	visible = false
	map_confirmed.emit(chosen)
	dialog_closed.emit()


func _get_theme_sprite(theme_key: String) -> CAImageResource:
	if _img_lib == null or theme_key.is_empty():
		return null
	if _theme_spr_cache.has(theme_key):
		return _theme_spr_cache[theme_key] as CAImageResource
	var cands: Array[String] = [
		"Theme/%s" % theme_key,
		"Theme/%s" % theme_key.capitalize(),
		"Theme/BookMarkRandom",
	]
	var res: CAImageResource = _img_lib.load_sprite_candidates(cands)
	_theme_spr_cache[theme_key] = res
	return res


func _get_map_preview_sprite(map_name: String) -> CAImageResource:
	if _img_lib == null or map_name.is_empty():
		return null
	if _preview_spr_cache.has(map_name):
		return _preview_spr_cache[map_name] as CAImageResource
	var res: CAImageResource = CAUISkinRegistry.resolve_map_minimap_preview(_img_lib, map_name)
	_preview_spr_cache[map_name] = res
	return res


func _draw_outlined_text(
	text_str: String,
	pos: Vector2,
	font_size: int,
	color: Color,
	outline_color: Color,
	outline_size: int = 2,
	align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT,
	width: float = -1.0
) -> void:
	if _draw_overlay == null or text_str.is_empty():
		return
	var font: Font = ThemeDB.fallback_font
	if font == null:
		return
	var draw_y: float = pos.y + float(font_size)
	var draw_x: float = pos.x
	if align == HORIZONTAL_ALIGNMENT_CENTER:
		var tw: float = font.get_string_size(text_str, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size).x
		draw_x = pos.x - tw * 0.5
	elif align == HORIZONTAL_ALIGNMENT_RIGHT:
		var tw: float = font.get_string_size(text_str, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size).x
		draw_x = pos.x - tw
	var draw_pos := Vector2(roundf(draw_x), roundf(draw_y))
	if outline_size > 0:
		_draw_overlay.draw_string_outline(font, draw_pos, text_str, HORIZONTAL_ALIGNMENT_LEFT, width, font_size, outline_size, outline_color)
	_draw_overlay.draw_string(font, draw_pos, text_str, HORIZONTAL_ALIGNMENT_LEFT, width, font_size, color)


func _draw_spr_frame(spr: CAImageResource, frame_idx: int, pos: Vector2) -> void:
	if _draw_overlay == null or spr == null or not spr.is_valid():
		return
	var fcnt: int = spr.get_frame_count()
	if fcnt <= 0:
		return
	var f: int = clampi(frame_idx, 0, fcnt - 1)
	var tex: Texture2D = spr.get_frame_texture(f)
	if tex != null:
		_draw_overlay.draw_texture(tex, pos + spr.get_frame_offset(f))


# @c_ref: sub_64B075, sub_64BFB3, sub_647FA0, sub_64C890, sub_64A1BB, sub_647C70
func _on_draw_overlay() -> void:
	if _draw_overlay == null:
		return
	_draw_column_headers()
	_draw_map_list_rows()
	_draw_selected_map_panel()
	# sub_647C70 (ca_part1.c:474195-474206): SuperFighter overlay at (129, 182)
	if active_mode_id == GameplayEnums.EGameMode.MODE_CONFUSED_FIGHT:
		_draw_spr_frame(_spr_sf_logo, 0, Vector2(129.0, 182.0))


# @c_ref: sub_64BFB3, sub_64C229, sub_64C412, sub_64C5D0
func _draw_column_headers() -> void:
	var y: float = 102.0
	if _is_rpg_mode():
		_draw_outlined_text("Tên bản đồ", Vector2(239.0, y), 11, COL_HEADER, COL_HEADER, 0, HORIZONTAL_ALIGNMENT_LEFT)
		_draw_outlined_text("Độ khó", Vector2(355.0, y), 11, COL_HEADER, COL_HEADER, 0, HORIZONTAL_ALIGNMENT_LEFT)
		_draw_spr_frame(_spr_rpg_hidemap, 0, Vector2(24.0, 263.0))
	elif _is_stage_clear_or_ai_mode():
		_draw_outlined_text("Tên bản đồ", Vector2(239.0, y), 11, COL_HEADER, COL_HEADER, 0, HORIZONTAL_ALIGNMENT_LEFT)
		_draw_outlined_text("Cấp", Vector2(339.0, y), 11, COL_HEADER, COL_HEADER, 0, HORIZONTAL_ALIGNMENT_LEFT)
		_draw_outlined_text("Hạng", Vector2(377.0, y), 11, COL_HEADER, COL_HEADER, 0, HORIZONTAL_ALIGNMENT_LEFT)
		if _is_renew:
			_draw_outlined_text("Đánh dấu", Vector2(462.0, y), 11, COL_HEADER, COL_HEADER, 0, HORIZONTAL_ALIGNMENT_CENTER)
	else:
		# CMapSelectNormalStrategy::sub_64BFB3 (ca_part1.c:477458-477510)
		_draw_outlined_text("Tên bản đồ", Vector2(240.0, y), 11, COL_HEADER, COL_HEADER, 0, HORIZONTAL_ALIGNMENT_CENTER)
		_draw_outlined_text("Số người", Vector2(345.0, y), 11, COL_HEADER, COL_HEADER, 0, HORIZONTAL_ALIGNMENT_CENTER)
		_draw_outlined_text("Cấp", Vector2(399.0, y), 11, COL_HEADER, COL_HEADER, 0, HORIZONTAL_ALIGNMENT_CENTER)
		if _is_renew:
			_draw_outlined_text("Đánh dấu", Vector2(462.0, y), 11, COL_HEADER, COL_HEADER, 0, HORIZONTAL_ALIGNMENT_CENTER)


# @c_ref: sub_647FA0, sub_64C890
func _draw_map_list_rows() -> void:
	for i: int in range(VISIBLE_ROWS):
		var data_idx: int = _scroll_top + i
		if data_idx < 0 or data_idx >= _visible_rows.size():
			break
		var row: Dictionary = _visible_rows[data_idx]
		var v4: float = LIST_TEXT_Y0 + float(i) * ROW_H
		var is_sel: bool = (data_idx == _selected_row_idx)
		var is_hov: bool = (i == _hovered_row)

		# 1. Hover bar (this+47988 frame 0 @ (195, v4 - 1), ca_part1.c:474448-474457)
		if is_hov:
			_draw_spr_frame(_spr_over_bar, 0, Vector2(LIST_X, v4 - 1.0))

		# 2. Selected bar (this+47984 frame 1 @ (195, v4 - 1), ca_part1.c:474472)
		if is_sel:
			_draw_spr_frame(_spr_select_bar, 1, Vector2(LIST_X, v4 - 1.0))

		# 3. Tree +/- icon (this+47992 @ (198, v4 + 2), frame 0=collapsed, 1=expanded, ca_part1.c:474476-474477)
		if bool(row.get("collapsible", false)):
			var exp_frame: int = 1 if bool(row.get("expanded", false)) else 0
			_draw_spr_frame(_spr_tree_icon, exp_frame, Vector2(TREE_ICON_X, v4 + 2.0))

		# 4. Bookmark icon (this+48000 @ (437, v4 - 1), frame 0=bookmarked, 1=unbookmarked, ca_part1.c:474478-474486)
		if _is_renew and not bool(row.get("is_header", false)) and bool(row.get("selectable", true)):
			var mname: String = str(row.get("map_name", ""))
			var is_bm: bool = bool(row.get("in_bookmark_section", false)) or _bookmarked_maps.has(mname)
			_draw_spr_frame(_spr_bookmark_icon, 0 if is_bm else 1, Vector2(BM_ICON_X, v4 - 1.0))

		# 5. Theme mini-icon (Theme/<Key> frame 1 @ (212 + indent, v4), ca_part1.c:474487-474498)
		var indent: float = 0.0 if bool(row.get("is_header", false)) else 13.0
		var tk: String = str(row.get("theme_key", ""))
		var tspr: CAImageResource = _get_theme_sprite(tk)
		if tspr != null and tspr.is_valid():
			var mini_frame: int = 1 if tspr.get_frame_count() > 1 else 0
			_draw_spr_frame(tspr, mini_frame, Vector2(212.0 + indent, v4))

		# 6. Authority/level lock icon (this+47996 @ (212 + indent, v4), ca_part1.c:474510-474511)
		var is_selectable: bool = bool(row.get("selectable", true))
		if not is_selectable:
			_draw_spr_frame(_spr_authority, 0, Vector2(212.0 + indent, v4))

		# 7. Row text columns (sub_64C890, ca_part1.c:477810-477889)
		var fg: Color = COL_SEL_TEXT if is_sel else (COL_ROW_TEXT if is_selectable else COL_LOCKED_TEXT)
		var out_c: Color = COL_SEL_OUTLINE if is_sel else COL_ROW_OUTLINE
		var row_name: String = str(row.get("display_name", ""))
		_draw_outlined_text(row_name, Vector2(230.0 + indent, v4 - 1.0), 11, fg, out_c, 2, HORIZONTAL_ALIGNMENT_LEFT, 100.0 - indent)

		var max_p: int = int(row.get("max_players", 0))
		var min_lv: int = int(row.get("min_level", 1))
		if _is_rpg_mode():
			var rng_str: String = "%02d ~ %02d" % [int(row.get("rpg_lv_min", min_lv)), int(row.get("rpg_lv_max", min_lv + 10))]
			_draw_outlined_text(rng_str, Vector2(375.0, v4 - 1.0), 11, fg, out_c, 2, HORIZONTAL_ALIGNMENT_CENTER)
		elif _is_stage_clear_or_ai_mode():
			var lv_s: String = "%2d" % min_lv if not bool(row.get("is_header", false)) else "--"
			_draw_outlined_text(lv_s, Vector2(361.0, v4 - 1.0), 11, fg, out_c, 2, HORIZONTAL_ALIGNMENT_RIGHT)
			_draw_outlined_text(str(row.get("rank_str", "--")), Vector2(397.0, v4 - 1.0), 11, fg, out_c, 2, HORIZONTAL_ALIGNMENT_RIGHT)
		else:
			var p_str: String = ("%2d" % max_p) if max_p > 0 else "--"
			var l_str: String = ("%2d" % min_lv) if not bool(row.get("is_header", false)) else "--"
			_draw_outlined_text(p_str, Vector2(345.0, v4 - 1.0), 11, fg, out_c, 2, HORIZONTAL_ALIGNMENT_CENTER)
			_draw_outlined_text(l_str, Vector2(399.0, v4 - 1.0), 11, fg, out_c, 2, HORIZONTAL_ALIGNMENT_CENTER)


# @c_ref: sub_64A1BB, sub_649843
func _draw_selected_map_panel() -> void:
	if _selected_row_idx < 0 or _selected_row_idx >= _visible_rows.size():
		return
	var row: Dictionary = _visible_rows[_selected_row_idx]
	var is_header: bool = bool(row.get("is_header", false))
	var tk: String = str(row.get("theme_key", ""))
	var mname: String = str(row.get("map_name", ""))
	var display_name: String = str(row.get("display_name", ""))
	var tspr: CAImageResource = _get_theme_sprite(tk)

	# 1. Centered Selected Map Header @ y=69 (v7 = 98 - (text_w + 19) / 2, ca_part1.c:476058-476083)
	var font: Font = ThemeDB.fallback_font
	var title_w: float = font.get_string_size(display_name, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 12).x if font != null else 60.0
	var v7: float = roundf(98.0 - (title_w + 19.0) * 0.5)
	if tspr != null and tspr.is_valid():
		var mini_frame: int = 1 if tspr.get_frame_count() > 1 else 0
		_draw_spr_frame(tspr, mini_frame, Vector2(v7, 69.0))
	if not bool(row.get("selectable", true)):
		_draw_spr_frame(_spr_authority, 0, Vector2(v7, 69.0))
	_draw_outlined_text(display_name, Vector2(v7 + 19.0, 68.0), 12, COL_SEL_TEXT, COL_SEL_OUTLINE, 2, HORIZONTAL_ALIGNMENT_LEFT)

	# 2. Map Preview Image (ca_part1.c:476087-476325)
	if is_header:
		# Theme / Random header: Theme/<Key> frame 0 @ (58, 124) + sub_649843 centered text @ (100, 174)/(100, 188)
		_draw_spr_frame(tspr, 0, Vector2(58.0, 124.0))
		_draw_outlined_text("Ngẫu nhiên", Vector2(100.0, 174.0), 11, COL_RANDOM_TEXT, COL_BLACK, 2, HORIZONTAL_ALIGNMENT_CENTER)
		if not display_name.is_empty():
			_draw_outlined_text(display_name, Vector2(100.0, 188.0), 11, COL_RANDOM_TEXT, COL_BLACK, 2, HORIZONTAL_ALIGNMENT_CENTER)
	else:
		# Specific Map: Etc/<Map>_MM (fallback Theme/<Key> frame 0) @ Rect2(26, 92, 148, 128)
		var pspr: CAImageResource = _get_map_preview_sprite(mname)
		if pspr != null and pspr.is_valid():
			var ptex: Texture2D = pspr.get_frame_texture(0)
			if ptex != null:
				_draw_overlay.draw_texture_rect(ptex, Rect2(26.0, 92.0, 148.0, 128.0), false)

	# 3. Stats rows (ca_part1.c:476346-476489)
	# Row 1: PreMax @ (30, 229) & value @ (89, 229)
	var max_p: int = int(row.get("max_players", 0))
	var max_str: String = ("%d" % max_p) if max_p > 0 else "--"
	_draw_outlined_text("Số người", Vector2(30.0, 229.0), 11, COL_INFO_LBL, COL_INFO_LBL_OUT, 2)
	_draw_outlined_text(max_str, Vector2(89.0, 229.0), 11, COL_INFO_VAL, COL_INFO_VAL_OUT, 2)

	# Row 2: PreLevel @ (30, 248) & value (RPG range @ (89, 248) OR Etc/LevelIcons 3-layer @ (86, 246))
	_draw_outlined_text("Cấp độ", Vector2(30.0, 248.0), 11, COL_INFO_LBL, COL_INFO_LBL_OUT, 2)
	var min_lv: int = int(row.get("min_level", 1))
	if _is_rpg_mode():
		var lv_rng: String = "%02d ~ %02d" % [int(row.get("rpg_lv_min", min_lv)), int(row.get("rpg_lv_max", min_lv + 10))]
		_draw_outlined_text(lv_rng, Vector2(89.0, 248.0), 11, COL_INFO_VAL, COL_INFO_VAL_OUT, 2)
	elif _spr_level_icons != null and _spr_level_icons.is_valid():
		# sub_9057D2 (ca_part2.c:158373-158398): 3-layer composite Etc/LevelIcons at (86, 246)
		var lv_frames: Array[int] = LevelIconDrawer.get_composite_frames(min_lv)
		for fidx: int in lv_frames:
			_draw_spr_frame(_spr_level_icons, fidx, Vector2(86.0, 246.0))

	# Row 3: PreDiff / PreDifficulty @ (30, 267) & Prepare/PRE_Img frame 11 @ (86 + 16*k, 265)
	_draw_outlined_text("Độ khó", Vector2(30.0, 267.0), 11, COL_INFO_LBL, COL_INFO_LBL_OUT, 2)
	var diff: int = int(row.get("difficulty", 0))
	if _is_rpg_mode():
		_draw_outlined_text("%d" % maxi(1, diff), Vector2(89.0, 267.0), 11, COL_INFO_VAL, COL_INFO_VAL_OUT, 2)
	elif diff > 0 and _spr_pre_img != null and _spr_pre_img.is_valid() and _spr_pre_img.get_frame_count() > 11:
		for k: int in range(diff):
			_draw_spr_frame(_spr_pre_img, 11, Vector2(86.0 + 16.0 * float(k), 265.0))

	# Row 4 (StageClear / AIBattle only): PreRank @ (30, 286) & value @ (89, 286)
	if _is_stage_clear_or_ai_mode():
		_draw_outlined_text("Hạng", Vector2(30.0, 286.0), 11, COL_INFO_LBL, COL_INFO_LBL_OUT, 2)
		_draw_outlined_text(str(row.get("rank_str", "--")), Vector2(89.0, 286.0), 11, COL_INFO_VAL, COL_INFO_VAL_OUT, 2)
