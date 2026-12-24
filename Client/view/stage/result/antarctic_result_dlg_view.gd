# @orig_class: CDlgAntarcticResult, CDlgAntarcticDailyRecord
# @c_ref: ca_part1.c:sub_64F64A (L480240, rect 54,427,514,137, inner ctrl 3000 at 227,78,192,30),
#         sub_64E7DE (L479529, rect 628,273,173,176), sub_75718C (L697133-697170)
class_name AntarcticResultDlgView
extends Control

signal confirm_requested

const RESULT_RECT: Rect2 = DlgAntarcticResult.ORIG_RECT
const INNER_CTRL_RECT: Rect2 = DlgAntarcticResult.INNER_CTRL_RECT
const DAILY_RECT: Rect2 = DlgAntarcticDailyRecord.ORIG_RECT

var img_lib: CAImageLib = null
var result_model: DlgAntarcticResult = null
var daily_model: DlgAntarcticDailyRecord = null

var _bg_result_tex: Texture2D = null
var _clear_banner_tex: Texture2D = null
var _time_num_res: CAImageResource = null
var _bg_daily_tex: Texture2D = null
var _btn_ok: Button = null


func _init() -> void:
	position = Vector2.ZERO
	size = Vector2(800.0, 600.0)
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP


func _ready() -> void:
	_build_controls()


func _build_controls() -> void:
	if _btn_ok != null:
		return
	_btn_ok = Button.new()
	_btn_ok.text = "Xác nhận"
	_btn_ok.position = Vector2(RESULT_RECT.position.x + 412.0, RESULT_RECT.position.y + 96.0)
	_btn_ok.size = Vector2(88.0, 28.0)
	_btn_ok.pressed.connect(func() -> void:
		visible = false
		confirm_requested.emit()
	)
	add_child(_btn_ok)


func bind_image_lib(p_lib: CAImageLib) -> void:
	img_lib = p_lib
	_refresh_textures()


func _refresh_textures() -> void:
	_bg_result_tex = null
	_clear_banner_tex = null
	_time_num_res = null
	_bg_daily_tex = null
	if img_lib == null:
		return
	var r_bg: CAImageResource = img_lib.load_sprite_candidates([DlgAntarcticResult.BG_SPRITE_KEY])
	if r_bg != null and r_bg.is_valid():
		_bg_result_tex = r_bg.get_frame_texture(0)
	var r_clr: CAImageResource = img_lib.load_sprite_candidates([DlgAntarcticResult.CLEAR_SPRITE_KEY])
	if r_clr != null and r_clr.is_valid():
		_clear_banner_tex = r_clr.get_frame_texture(0)
	_time_num_res = img_lib.load_sprite_candidates([DlgAntarcticResult.TIME_NUMBER_SPRITE_KEY])
	var r_daily: CAImageResource = img_lib.load_sprite_candidates([DlgAntarcticDailyRecord.BG_SPRITE_KEY])
	if r_daily != null and r_daily.is_valid():
		_bg_daily_tex = r_daily.get_frame_texture(0)
	queue_redraw()


func open_with_models(p_result: DlgAntarcticResult, p_daily: DlgAntarcticDailyRecord = null) -> void:
	_build_controls()
	result_model = p_result
	daily_model = p_daily
	visible = true
	_refresh_textures()
	queue_redraw()


func close_dialog() -> void:
	visible = false


func _draw() -> void:
	if not visible:
		return
	var font: Font = ThemeDB.fallback_font

	# 1. CDlgAntarcticResult panel at (54, 427, 514, 137)
	if _bg_result_tex != null:
		draw_texture_rect(_bg_result_tex, RESULT_RECT, false)
	else:
		draw_rect(RESULT_RECT, Color(0.06, 0.14, 0.28, 0.94), true)
		draw_rect(RESULT_RECT, Color(0.55, 0.85, 1.0, 0.95), false, 2.0)

	# Clear badge (Antarctic/Result_MissionClear)
	if result_model != null and result_model.cleared and _clear_banner_tex != null:
		var csz: Vector2 = _clear_banner_tex.get_size()
		draw_texture(_clear_banner_tex, Vector2(RESULT_RECT.position.x + 18.0, RESULT_RECT.position.y - csz.y * 0.55))

	# Inner control ID 3000 at local (227, 78, 192, 30)
	var ctrl3000_rect := Rect2(RESULT_RECT.position + INNER_CTRL_RECT.position, INNER_CTRL_RECT.size)
	draw_rect(ctrl3000_rect, Color(0.03, 0.08, 0.18, 0.62), true)
	draw_rect(ctrl3000_rect, Color(0.45, 0.78, 0.98, 0.65), false, 1.0)

	if result_model != null:
		var status_str: String = "MISSION CLEAR" if result_model.cleared else "MISSION FAILED"
		var status_col: Color = Color(0.45, 1.0, 0.72, 1.0) if result_model.cleared else Color(1.0, 0.45, 0.45, 1.0)
		draw_string(font, RESULT_RECT.position + Vector2(20.0, 32.0), status_str, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, status_col)
		var reward_str: String = "Lucci: +%d   EXP: +%d" % [result_model.reward_lucci, result_model.reward_exp]
		draw_string(font, RESULT_RECT.position + Vector2(20.0, 62.0), reward_str, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1.0, 0.95, 0.75, 1.0))
		var time_str: String = result_model.get_formatted_clear_time()
		if _time_num_res != null and _time_num_res.is_valid():
			var dx: float = ctrl3000_rect.position.x + 8.0
			var dy: float = ctrl3000_rect.position.y + 4.0
			for i: int in range(time_str.length()):
				var ch: int = int(time_str.unicode_at(i))
				if ch >= 48 and ch <= 57:
					var ftex: Texture2D = _time_num_res.get_frame_texture(ch - 48)
					if ftex != null:
						draw_texture(ftex, Vector2(dx, dy))
						dx += ftex.get_size().x
						continue
				draw_string(font, Vector2(dx, dy + 16.0), time_str.substr(i, 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)
				dx += 8.0
		else:
			draw_string(font, ctrl3000_rect.position + Vector2(10.0, 20.0), "Time: " + time_str, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)

	# 2. CDlgAntarcticDailyRecord panel at (628, 273, 173, 176)
	if daily_model != null:
		if _bg_daily_tex != null:
			draw_texture_rect(_bg_daily_tex, DAILY_RECT, false)
		else:
			draw_rect(DAILY_RECT, Color(0.05, 0.12, 0.25, 0.94), true)
			draw_rect(DAILY_RECT, Color(0.60, 0.85, 1.0, 0.9), false, 1.5)
		draw_string(font, DAILY_RECT.position + Vector2(10.0, 22.0), "Daily Record", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.75, 0.92, 1.0, 1.0))
		var row_y: float = DAILY_RECT.position.y + 44.0
		for i: int in range(mini(5, daily_model.rank_entries.size())):
			var e: Dictionary = daily_model.rank_entries[i]
			var ms: int = int(e.get("clear_time_ms", 0))
			var sec_total: int = int(ms / 1000)
			var line: String = "#%d %s %02d:%02d" % [
				int(e.get("rank", i + 1)),
				str(e.get("player_name", "Player")).left(8),
				int(sec_total / 60),
				sec_total % 60,
			]
			draw_string(font, Vector2(DAILY_RECT.position.x + 10.0, row_y), line, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(1.0, 0.97, 0.82, 1.0))
			row_y += 22.0
