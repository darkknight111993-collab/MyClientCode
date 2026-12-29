# View layer rendering CGameResultDocument via CGOGameResultNew rules using real CAImageLib sprites.
# @c_ref: sub_6F987B @ 0x006F987B, sub_5B370C @ 0x005B370C, sub_5B33FB @ 0x005B33FB, sub_6F7532 @ 0x006F7532, sub_6F6317 @ 0x006F6317, sub_6F63DB @ 0x006F63DB
class_name GameResultBoardView
extends Control

const GameResultDocument := preload("res://sim/hud/game_result_document.gd")
const GOGameResultNew := preload("res://sim/hud/go_game_result_new.gd")
const CAImageLib := preload("res://view/gfx/ca_image_lib.gd")
const CAImageResource := preload("res://view/gfx/ca_image_resource.gd")
const CAAvatarRenderer := preload("res://view/gfx/ca_avatar_renderer.gd")

const ASSET_PAT_RESULT_DLG: String = "Game/PatResultDlg"
const ASSET_PAT_RESULT_1P: String = "Game/PatResultDlg_1p"
const ASSET_PAT_RESULT_2P: String = "Game/PatResultDlg_2p"
const ASSET_RESULT_IMG: String = "Game/ResultImg"
const ASSET_RESULT_INFO_BAR: String = "Game/ResultInfoBar"

# Confirmed frame indices from Client/Assets/fx/Game/{ResultInfoBar,ResultImg}/sprite.json
const FRAME_HEADER_RANK: int = 8     # ResultInfoBar: "NHÂN VẬT | BẮT | CỨU | HẠNG | EXP | VÀNG" (356x18)
const FRAME_ROW_BAR_BLUE: int = 59   # ResultImg: 532x21 sky-blue self highlight bar
const FRAME_ROW_BAR_GREEN: int = 60  # ResultImg: 532x21 green 2P highlight bar
const FRAME_BADGE_WIN: int = 61      # ResultImg: "THẮNG" (48x19)
const FRAME_BADGE_PERFECT: int = 62  # ResultImg: "HOÀN HẢO" (69x17)
const FRAME_BADGE_LOSE: int = 63     # ResultImg: "SẶC NƯỚC" (64x18)
const FRAME_BADGE_DRAW: int = 64     # ResultImg: "HOÀ!!" (40x17)
const FRAME_EXP_BG: int = 0x4D       # 77 (62x15)
const FRAME_LUCCI_BG: int = 0x52     # 82 (56x17)
const FRAME_TAG_1P: int = 84         # 26x15 "1P"
const GLYPH_PERCENT: int = 10
const GLYPH_DOT: int = 11
const GLYPH_MINUS: int = 14
const GLYPH_STEP_X: int = 9

# Board geometry matching reference Boom Online screenshot (~560x328 inside 600px arena)
const BOARD_SIZE := Vector2(560.0, 328.0)
const HEADER_POS := Vector2(126.0, 8.0)
const ROW_START_Y: float = 34.0
const ROW_STRIDE_Y: float = 24.0
const ROW_BAR_X: float = 14.0
const SELF_PANEL_Y: float = 224.0

# Column X positions aligned beneath ResultInfoBar frame 8 ("NHÂN VẬT | BẮT | CỨU | HẠNG | EXP | VÀNG")
const COL_X_BADGE: float = 22.0
const COL_X_NAME: float = 118.0
const COL_X_KILLS: float = 224.0
const COL_X_RESCUES: float = 262.0
const COL_X_RANK: float = 304.0
const COL_X_EXP: float = 342.0
const COL_X_LUCCI: float = 418.0

var image_lib: CAImageLib = null
var pat_dlg_res: CAImageResource = null
var pat_1p_res: CAImageResource = null
var pat_2p_res: CAImageResource = null
var result_img_res: CAImageResource = null
var info_bar_res: CAImageResource = null

var document: RefCounted = null
var elapsed_ticks: int = 0
var local_player_count: int = 1
var mode_key: String = "normal"
var auto_advance: bool = true


var _board_style: StyleBoxFlat = null
var _avatar_view: CAAvatarRenderer = null
var _pet_sprite: Sprite2D = null
var _pet_res: CAImageResource = null
var _pet_pos: Vector2 = Vector2.ZERO


func _init(p_image_lib: CAImageLib = null) -> void:
	image_lib = p_image_lib if p_image_lib != null else CAImageLib.new()
	_board_style = StyleBoxFlat.new()
	_board_style.bg_color = Color(0.06, 0.12, 0.20, 0.56)
	_board_style.set_corner_radius_all(10)
	_board_style.border_color = Color(0.32, 0.50, 0.72, 0.45)
	_board_style.set_border_width_all(1)
	custom_minimum_size = BOARD_SIZE
	size = BOARD_SIZE
	# Mirrors CGameResultDocument::sub_6F9D9B (CGOAvatar + CGOCharDecoratorSet; pet drawn AFTER in front per sub_6F7A68)
	_avatar_view = CAAvatarRenderer.new(CAAvatarRenderer.EContextMode.MODE_GAME, Vector2(96.0, 94.0))
	_avatar_view.skip_slot_decorators = true
	_avatar_view.skip_ground_shadow = true
	_avatar_view.visible = false
	add_child(_avatar_view)
	_pet_sprite = Sprite2D.new()
	_pet_sprite.centered = false
	_pet_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_pet_sprite.visible = false
	add_child(_pet_sprite)
	load_assets()


# @c_ref: sub_6F987B @ 0x006F987B — loads PatResultDlg*, ResultImg, ResultInfoBar via CAImageLib
func load_assets() -> void:
	pat_dlg_res = image_lib.load_sprite(ASSET_PAT_RESULT_DLG)
	pat_1p_res = image_lib.load_sprite(ASSET_PAT_RESULT_1P)
	pat_2p_res = image_lib.load_sprite(ASSET_PAT_RESULT_2P)
	result_img_res = image_lib.load_sprite(ASSET_RESULT_IMG)
	info_bar_res = image_lib.load_sprite(ASSET_RESULT_INFO_BAR)


func assets_loaded() -> bool:
	return (
		pat_dlg_res != null and pat_dlg_res.is_valid()
		and pat_1p_res != null and pat_1p_res.is_valid()
		and pat_2p_res != null and pat_2p_res.is_valid()
		and result_img_res != null and result_img_res.is_valid()
		and info_bar_res != null and info_bar_res.is_valid()
	)


func set_document(p_doc: RefCounted, p_elapsed_ticks: int = 0, p_local_player_count: int = 1, p_mode_key: String = "normal") -> void:
	document = p_doc
	elapsed_ticks = maxi(p_elapsed_ticks, 0)
	local_player_count = clampi(p_local_player_count, 1, 2)
	mode_key = p_mode_key
	_sync_avatar_slot()
	queue_redraw()


# @c_ref: sub_6F9D9B @ 0x006F9D9B, sub_6F8421 @ 0x006F8421, sub_6F7A68 @ 0x006F7A68, sub_6F769E @ 0x006F769E
func _sync_avatar_slot() -> void:
	if _avatar_view == null or document == null:
		return
	_pet_res = null
	var self_row: Dictionary = {}
	for r in document.player_rows:
		if r is Dictionary and bool(r.get("is_self", false)):
			self_row = r as Dictionary
			break
	if self_row.is_empty():
		_avatar_view.visible = false
		return
	var panel_w: float = 428.0 if local_player_count == 1 else 266.0
	var panel_x: float = (BOARD_SIZE.x - panel_w) * 0.5
	var char_id: int = int(self_row.get("char_id", 0))
	var team: int = int(self_row.get("team_or_rank", 0))
	var won: bool = (int(document.winning_team) >= 0 and team == int(document.winning_team))
	# sub_6F9D9B @ 0x006F9D9B: CGOAvatar SetState (Win: 3 / 61, Lose: 0 / 15 / 62)
	var avatar_state: int = 3 if won else 0
	if char_id == 42:
		avatar_state = 61 if won else 62
	elif not won and (char_id == 24 or char_id == 25):
		avatar_state = 15
	# sub_6F8421 @ 0x006F8421: CGOPet SetState = 2 * (won) + 2 => Win: 4, Lose: 2
	var pet_state_key: String = "Happy" if won else "Down"
	# sub_6F9D9B baseline (1P: 93,332 inside PatResultDlg_1p): feet aligned to panel bottom
	var avatar_pos := Vector2(panel_x + 18.0, SELF_PANEL_Y - 2.0)
	_avatar_view.position = avatar_pos
	var loadout: Dictionary = (self_row.get("cosmetic_loadout", {}) as Dictionary).duplicate() if self_row.get("cosmetic_loadout", {}) is Dictionary else {}
	_avatar_view.bind_context(image_lib, null, char_id, loadout)
	_avatar_view.set_character(char_id, "Down", "Blink")
	_avatar_view.set_meta("orig_avatar_state", avatar_state)
	_avatar_view.visible = true
	# sub_6F769E @ 0x006F769E: CGOPet drawn IN FRONT of CGOAvatar at (avatar_x - 20, foot_y)
	var pet_spec: Dictionary = loadout.get("pet", {}) as Dictionary if loadout.get("pet", {}) is Dictionary else {}
	if not pet_spec.is_empty():
		_pet_res = _avatar_view._load_cosmetic_res(pet_spec, pet_state_key)
		if _pet_res == null or not _pet_res.is_valid():
			_pet_res = _avatar_view._load_cosmetic_res(pet_spec, "Down")
	_pet_pos = Vector2(avatar_pos.x - 20.0, avatar_pos.y)
	if _pet_sprite != null:
		var ptex: Texture2D = _pet_res.get_frame_texture(0) if (_pet_res != null and _pet_res.is_valid()) else null
		_pet_sprite.texture = ptex
		if ptex != null:
			var pet_foot_y: float = SELF_PANEL_Y + 94.0 - 10.0 - ptex.get_size().y
			_pet_sprite.position = Vector2(_pet_pos.x, pet_foot_y)
			_pet_sprite.visible = true
		else:
			_pet_sprite.visible = false


func step_ticks(delta_ticks: int = 1) -> void:
	elapsed_ticks = maxi(elapsed_ticks + delta_ticks, 0)
	queue_redraw()


func _physics_process(_delta: float) -> void:
	if auto_advance and document != null and visible:
		elapsed_ticks += 1
		queue_redraw()


func _draw() -> void:
	if document == null:
		return

	# 1. Rounded translucent dark slate overlay matching the original in-arena result board
	if _board_style != null:
		draw_style_box(_board_style, Rect2(Vector2.ZERO, BOARD_SIZE))

	var mode_prof: Dictionary = GOGameResultNew.get_mode_profile(mode_key)
	var header_frame: int = int(mode_prof.get("header_frame", FRAME_HEADER_RANK))
	var show_bonus_alt: bool = bool(mode_prof.get("show_bonus_alt", true))

	# 2. Header bar: fx/Game/ResultInfoBar frame selected by mode profile
	draw_rect(Rect2(Vector2(ROW_BAR_X, 6.0), Vector2(532.0, 22.0)), Color(0.06, 0.10, 0.18, 0.72), true)
	_draw_frame_raw(info_bar_res, header_frame, HEADER_POS)

	var font: Font = ThemeDB.fallback_font
	var rows: Array[Dictionary] = GOGameResultNew.order_rows_for_mode(document.player_rows, mode_key)
	var mvp_slot: int = int(document.c_field_5191)
	var winning_team: int = int(document.winning_team)
	var self_rows: Array[Dictionary] = []

	# 3. Player rows
	for i in range(rows.size()):
		var row: Dictionary = rows[i]
		var stype: int = int(row.get("slot_type", GameResultDocument.SLOT_TYPE_EMPTY))
		if stype == GameResultDocument.SLOT_TYPE_EMPTY:
			continue
		var ry: float = ROW_START_Y + float(i) * ROW_STRIDE_Y
		var is_self: bool = bool(row.get("is_self", false))
		var style: int = 1 if is_self else 0
		if is_self:
			self_rows.append(row)

		# Row highlight strip (ResultImg frame 59 blue for self, subtle dark bar for others)
		if is_self:
			_draw_frame_raw(result_img_res, FRAME_ROW_BAR_BLUE, Vector2(ROW_BAR_X, ry))
		else:
			draw_rect(Rect2(Vector2(ROW_BAR_X, ry), Vector2(532.0, 21.0)), Color(0.05, 0.09, 0.16, 0.62), true)

		# Team/status badge ("1P" + "THẮNG"/"SẶC NƯỚC"/"HOÀ!!")
		var team: int = int(row.get("team_or_rank", 0))
		var badge_frame: int = FRAME_BADGE_DRAW
		if winning_team >= 0:
			badge_frame = FRAME_BADGE_WIN if team == winning_team else FRAME_BADGE_LOSE
		if is_self:
			_draw_frame_raw(result_img_res, FRAME_TAG_1P, Vector2(COL_X_BADGE, ry + 3.0))
		var badge_pos := Vector2(COL_X_BADGE + 30.0, ry + 1.0)
		if result_img_res != null and result_img_res.is_valid():
			var btex: Texture2D = result_img_res.get_frame_texture(badge_frame)
			if btex != null:
				var bs: Vector2 = btex.get_size()
				badge_pos = Vector2(
					COL_X_BADGE + 30.0 + floorf((64.0 - bs.x) * 0.5),
					ry + floorf((21.0 - bs.y) * 0.5)
				)
		_draw_frame_raw(result_img_res, badge_frame, badge_pos)

		# Name (yellow for self, white for others)
		if font != null:
			var name_color := Color(1.0, 0.94, 0.35) if is_self else Color(0.95, 0.97, 1.0)
			draw_string(font, Vector2(COL_X_NAME, ry + 15.0), String(row.get("name", "")), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, name_color)

		# BẮT (kills), CỨU (deaths/rescues), and optional HẠNG (hidden on header_frame 0 which has no HẠNG column)
		var has_rank_col: bool = (header_frame == FRAME_HEADER_RANK)
		var kills_x: float = COL_X_KILLS if has_rank_col else 242.0
		var rescues_x: float = COL_X_RESCUES if has_rank_col else 290.0
		_draw_number(Vector2(kills_x, ry + 5.0), int(row.get("kills", 0)), style, 2)
		_draw_number(Vector2(rescues_x, ry + 5.0), int(row.get("deaths", 0)), style, 2)

		if has_rank_col:
			if winning_team < 0 or team != winning_team:
				_draw_glyph(Vector2(COL_X_RANK, ry + 5.0), GLYPH_MINUS, style)
			else:
				_draw_number(Vector2(COL_X_RANK, ry + 5.0), int(row.get("rank", i + 1)), style, 1)

		# @c_ref: sub_5B370C (0x005B3764..0x005B380C) — EXP (col 5) and Lucci (col 6) only draw for SLOT_TYPE_PLAYER (1)
		if stype == GameResultDocument.SLOT_TYPE_PLAYER:
			var badges: Array[int] = GameResultDocument.compute_slot_badges(row, i, mvp_slot, true)
			var exp_tick: int = elapsed_ticks if show_bonus_alt else 0
			var exp_cell: Dictionary = GOGameResultNew.build_exp_cell(row, exp_tick, badges.has(3))
			if exp_cell["mode"] == "bonus":
				_draw_number(Vector2(COL_X_EXP + 6.0, ry + 5.0), int(exp_cell["value"]), style)
			else:
				_draw_exp_bar(Vector2(COL_X_EXP, ry + 3.0), exp_cell, style)

			# VÀNG (Lucci box, sub_6F63DB)
			_draw_lucci(Vector2(COL_X_LUCCI, ry + 2.0), int(row.get("lucci_reward", 0)), style)

	# 4. Bottom 1P/2P self summary panel (matching reference screenshot)
	var self_bg_res: CAImageResource = pat_1p_res if local_player_count == 1 else pat_2p_res
	var panel_w: float = 428.0 if local_player_count == 1 else 266.0
	var panel_h: float = 94.0
	var panel_x: float = (BOARD_SIZE.x - panel_w) * 0.5
	var panel_pos := Vector2(panel_x, SELF_PANEL_Y)

	if self_bg_res != null and self_bg_res.is_valid():
		var self_tex: Texture2D = self_bg_res.get_frame_texture(0)
		if self_tex != null:
			if local_player_count == 1:
				# PatResultDlg_1p's left 100x94 is baked opaque black; keep it translucent so the arena shows through.
				var left_box := StyleBoxFlat.new()
				left_box.bg_color = Color(0.06, 0.12, 0.20, 0.42)
				left_box.corner_radius_top_left = 6
				left_box.corner_radius_bottom_left = 6
				draw_style_box(left_box, Rect2(panel_pos, Vector2(100.0, panel_h)))
				draw_texture_rect_region(self_tex, Rect2(panel_pos + Vector2(100.0, 0.0), Vector2(panel_w - 100.0, panel_h)), Rect2(100.0, 0.0, panel_w - 100.0, panel_h))
			else:
				draw_texture(self_tex, panel_pos)

	# Blue header strip inside the self panel ("EXP [bar] | VÀNG [box]")
	var header_strip_pos := panel_pos + Vector2(102.0, 6.0)
	var header_strip_size := Vector2(panel_w - 110.0, 22.0)
	draw_rect(Rect2(header_strip_pos, header_strip_size), Color(0.18, 0.34, 0.56, 0.92), true)
	draw_rect(Rect2(header_strip_pos, header_strip_size), Color(0.45, 0.68, 0.92, 0.75), false, 1.0)
	# Subtle vertical divider in the lower bonus section
	var mid_x: float = panel_pos.x + 102.0 + (panel_w - 110.0) * 0.5
	draw_line(Vector2(mid_x, panel_pos.y + 34.0), Vector2(mid_x, panel_pos.y + panel_h - 8.0), Color(0.45, 0.62, 0.80, 0.45), 1.0)

	if self_rows.size() > 0:
		var srow: Dictionary = self_rows[0]
		var exp_cell: Dictionary = GOGameResultNew.build_exp_cell(srow, elapsed_ticks, false)
		var exp_val: int = int(srow.get("new_exp", 0)) if exp_cell["mode"] != "gauge" else int(exp_cell["value"])
		var exp_draw_cell := {
			"value": exp_val,
			"slices": GameResultDocument.compute_exp_bar_slices(exp_val),
		}
		if font != null:
			draw_string(font, header_strip_pos + Vector2(12.0, 15.0), "EXP", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.92, 0.96, 1.0))
			draw_string(font, Vector2(mid_x + 10.0, header_strip_pos.y + 15.0), "VÀNG", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(1.0, 0.90, 0.45))
			# Lower bonus summary lines matching reference layout
			var bonus_pct: int = int(srow.get("bonus_exp", 0))
			var lv_txt: String = "LEVEL UP LV.%d" % int(srow.get("level", 1)) if bool(srow.get("leveled_up", false)) else "LV.%d" % int(srow.get("level", 1))
			draw_string(font, Vector2(panel_pos.x + 114.0, panel_pos.y + 46.0), lv_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(1.0, 0.92, 0.42))
			draw_string(font, Vector2(panel_pos.x + 114.0, panel_pos.y + 62.0), "EXP+ %d" % int(srow.get("exp_gain", bonus_pct)), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.75, 0.95, 0.80))
			draw_string(font, Vector2(mid_x + 12.0, panel_pos.y + 46.0), "VÀNG+ %d" % int(srow.get("lucci_reward", 0)), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(1.0, 0.86, 0.42))
			draw_string(font, Vector2(mid_x + 12.0, panel_pos.y + 62.0), String(srow.get("name", "")), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.88, 0.94, 1.0))
		_draw_exp_bar(header_strip_pos + Vector2(46.0, 3.0), exp_draw_cell, 1)
		_draw_lucci(Vector2(mid_x + 52.0, header_strip_pos.y + 2.0), int(srow.get("lucci_reward", 0)), 1)


func _draw_frame_raw(res: CAImageResource, frame_idx: int, pos: Vector2) -> void:
	if res == null or not res.is_valid():
		return
	var tex: Texture2D = res.get_frame_texture(frame_idx)
	if tex == null:
		return
	draw_texture(tex, pos)


func _draw_frame(res: CAImageResource, frame_idx: int, pos: Vector2) -> void:
	if res == null or not res.is_valid():
		return
	var tex: Texture2D = res.get_frame_texture(frame_idx)
	if tex == null:
		return
	draw_texture(tex, pos + res.get_frame_offset(frame_idx))


# @c_ref: sub_6F7532 @ 0x006F7532 — ResultImg frame 0x4D bg, frames 0x4E..0x51 1px fill strips, digits + '.' + '%'
func _draw_exp_bar(pos: Vector2, exp_cell: Dictionary, style: int) -> void:
	_draw_frame_raw(result_img_res, FRAME_EXP_BG, pos)
	if result_img_res != null and result_img_res.is_valid():
		for sl in (exp_cell.get("slices", []) as Array):
			var sw: float = float(sl["width"])
			if sw <= 0.0:
				continue
			var fidx: int = int(sl["frame"])
			var tex: Texture2D = result_img_res.get_frame_texture(fidx)
			if tex == null:
				continue
			draw_texture_rect(tex, Rect2(pos + Vector2(float(sl["offset_x"]) + 1.0, 0.0), Vector2(sw, tex.get_size().y)), false)
	var val: int = int(exp_cell["value"])
	if val == GameResultDocument.EXP_WRAP_BASE:
		_draw_number(pos + Vector2(10.0, 2.0), 100, style)
		_draw_glyph(pos + Vector2(39.0, 2.0), GLYPH_PERCENT, style)
	else:
		_draw_number(pos + Vector2(9.0, 2.0), int(val / 10), style, 2)
		_draw_glyph(pos + Vector2(27.0, 2.0), GLYPH_DOT, style)
		_draw_number(pos + Vector2(33.0, 2.0), val % 10, style, 1)
		_draw_glyph(pos + Vector2(42.0, 2.0), GLYPH_PERCENT, style)


# @c_ref: sub_6F63DB @ 0x006F63DB — ResultImg frame 0x52 (56px) bg + right-aligned digits (+ minus glyph 14)
func _draw_lucci(pos: Vector2, amount: int, style: int) -> void:
	_draw_frame_raw(result_img_res, FRAME_LUCCI_BG, pos)
	var abs_amt: int = absi(amount)
	var digits_str: String = str(abs_amt)
	var right_x: float = 55.0 - float(digits_str.length() * GLYPH_STEP_X)
	if style == 2:
		right_x -= 1.0
	if amount < 0:
		_draw_glyph(pos + Vector2(right_x - float(GLYPH_STEP_X), 3.0), GLYPH_MINUS, style)
	_draw_number(pos + Vector2(right_x, 3.0), abs_amt, style)


# @c_ref: sub_6F6317 @ 0x006F6317 — glyph index = (style << 4) + glyph_id; x shifts -1 when style == 2
func _draw_glyph(pos: Vector2, glyph_id: int, style: int) -> void:
	var adj := Vector2(-1.0 if style == 2 else 0.0, 0.0)
	_draw_frame(result_img_res, (style << 4) + glyph_id, pos + adj)


func _draw_number(pos: Vector2, value: int, style: int, min_digits: int = 1) -> void:
	var s: String = str(absi(value))
	while s.length() < min_digits:
		s = "0" + s
	var x: float = 0.0
	for i in range(s.length()):
		var digit: int = s.unicode_at(i) - 48
		if digit >= 0 and digit <= 9:
			_draw_glyph(pos + Vector2(x, 0.0), digit, style)
		x += float(GLYPH_STEP_X)
