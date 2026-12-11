# @orig_class: CGOStartGlyph, CGODrawGlyph, CGOLoseGlyph, CGOPerfectGlyph, CGOBonusGlyph, CGOHurryUpGlyph, CGOMissionGlyph, CGORPGReadyGlyph, CGOConfusedFightWinLoseGlyph, COGSuperFighterWinLoseGlyph, CGOComboGlyphEffect, CGOKillGlyphEffect
# @port_phase: P1_GFX
class_name CAGlyphBannerView
extends Control

# Authentic Crazy Arcade animated HUD glyph banners mirroring ca_part1.c:
#   - CGOStartGlyph  (ca_part1.c:329246): S T A R T ! along y=249 (x=140, 185, 231, 277, 323, 369)
#   - CGODrawGlyph   (ca_part1.c:322634): D R A W at x=178, 244, 309, 374
#   - CGOHurryUpGlyph(ca_part1.c:323856): H U R R Y U P ! at x=202, 241, 281, 321, 371, 403, ...
#   - CGOLoseGlyph, CGOPerfectGlyph, CGOBonusGlyph, CGOMissionGlyph, CGORPGReadyGlyph
#   - CGOConfusedFightWinLoseGlyph, COGSuperFighterWinLoseGlyph
#   - CGOComboGlyphEffect, CGOKillGlyphEffect

signal banner_finished(kind: int)

enum EGlyphKind {
	GLYPH_NONE = 0,
	GLYPH_START = 1,
	GLYPH_DRAW = 2,
	GLYPH_LOSE = 3,
	GLYPH_PERFECT = 4,
	GLYPH_BONUS = 5,
	GLYPH_HURRY_UP = 6,
	GLYPH_MISSION = 7,
	GLYPH_RPG_READY = 8,
	GLYPH_WIN = 9,
	GLYPH_COMBO = 10,
	GLYPH_KILL = 11,
}

const GLYPH_PRESETS: Dictionary = {
	EGlyphKind.GLYPH_START: {
		"text": "START!",
		"sprite_cands": ["Game/StartGlyph", "Game/Glyph_Start", "Game/Start"],
		"color": Color(1.0, 0.88, 0.18),
		"y": 249.0,
		"letter_xs": [140.0, 185.0, 231.0, 277.0, 323.0, 369.0],
		"duration": 1.4,
	},
	EGlyphKind.GLYPH_DRAW: {
		"text": "DRAW",
		"sprite_cands": ["Game/DrawGlyph", "Game/Glyph_Draw", "Game/Draw"],
		"color": Color(0.60, 0.90, 1.0),
		"y": 240.0,
		"letter_xs": [178.0, 244.0, 309.0, 374.0],
		"duration": 2.0,
	},
	EGlyphKind.GLYPH_LOSE: {
		"text": "LOSE",
		"sprite_cands": ["Game/LoseGlyph", "Game/Glyph_Lose", "Game/Lose"],
		"color": Color(0.95, 0.36, 0.34),
		"y": 240.0,
		"letter_xs": [178.0, 244.0, 309.0, 374.0],
		"duration": 2.0,
	},
	EGlyphKind.GLYPH_PERFECT: {
		"text": "PERFECT!",
		"sprite_cands": ["Game/PerfectGlyph", "Game/Glyph_Perfect", "Game/Perfect"],
		"color": Color(1.0, 0.92, 0.24),
		"y": 236.0,
		"letter_xs": [],
		"duration": 2.0,
	},
	EGlyphKind.GLYPH_BONUS: {
		"text": "BONUS!",
		"sprite_cands": ["Game/BonusGlyph", "Game/Glyph_Bonus", "Game/Bonus"],
		"color": Color(0.42, 0.96, 0.44),
		"y": 236.0,
		"letter_xs": [],
		"duration": 1.6,
	},
	EGlyphKind.GLYPH_HURRY_UP: {
		"text": "HURRY UP!",
		"sprite_cands": ["Game/HurryUpGlyph", "Game/Glyph_HurryUp", "Game/HurryUp"],
		"color": Color(1.0, 0.34, 0.20),
		"y": 220.0,
		"letter_xs": [202.0, 241.0, 281.0, 321.0, 371.0, 403.0, 443.0, 483.0, 523.0],
		"duration": 1.8,
	},
	EGlyphKind.GLYPH_MISSION: {
		"text": "MISSION!",
		"sprite_cands": ["Game/MissionGlyph", "Game/Glyph_Mission", "Game/Mission"],
		"color": Color(1.0, 0.80, 0.26),
		"y": 236.0,
		"letter_xs": [],
		"duration": 1.8,
	},
	EGlyphKind.GLYPH_RPG_READY: {
		"text": "READY",
		"sprite_cands": ["Game/RPGReadyGlyph", "Game/ReadyGlyph", "Game/Ready"],
		"color": Color(0.45, 0.92, 1.0),
		"y": 244.0,
		"letter_xs": [],
		"duration": 1.4,
	},
	EGlyphKind.GLYPH_WIN: {
		"text": "WIN!",
		"sprite_cands": ["Game/WinGlyph", "Game/Glyph_Win", "Game/Win"],
		"color": Color(1.0, 0.90, 0.22),
		"y": 236.0,
		"letter_xs": [],
		"duration": 2.0,
	},
	EGlyphKind.GLYPH_COMBO: {
		"text": "COMBO!",
		"sprite_cands": ["Game/ComboGlyph", "Game/Glyph_Combo"],
		"color": Color(1.0, 0.64, 0.16),
		"y": 192.0,
		"letter_xs": [],
		"duration": 1.2,
	},
	EGlyphKind.GLYPH_KILL: {
		"text": "KO!",
		"sprite_cands": ["Game/KillGlyph", "Game/Glyph_Kill"],
		"color": Color(1.0, 0.28, 0.24),
		"y": 192.0,
		"letter_xs": [],
		"duration": 1.2,
	},
}

var img_lib: CAImageLib = null
var active_kind: int = EGlyphKind.GLYPH_NONE
var custom_text: String = ""
var elapsed: float = 0.0
var duration: float = 1.5
var _sprite_res: CAImageResource = null
var _frame_idx: int = 0
var _frame_accum: float = 0.0


func _init(p_img_lib: CAImageLib = null) -> void:
	img_lib = p_img_lib
	position = Vector2.ZERO
	size = Vector2(800.0, 600.0)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false


func play_glyph(kind: int, p_custom_text: String = "", p_duration: float = -1.0) -> void:
	if not GLYPH_PRESETS.has(kind):
		stop()
		return
	var preset: Dictionary = GLYPH_PRESETS[kind] as Dictionary
	active_kind = kind
	custom_text = p_custom_text if not p_custom_text.is_empty() else str(preset.get("text", ""))
	duration = p_duration if p_duration > 0.0 else float(preset.get("duration", 1.5))
	elapsed = 0.0
	_frame_idx = 0
	_frame_accum = 0.0
	_sprite_res = null
	if img_lib != null:
		var cands: Array = preset.get("sprite_cands", []) as Array
		_sprite_res = img_lib.load_sprite_candidates(cands)
	visible = true
	queue_redraw()


func play_combo(combo_count: int) -> void:
	play_glyph(EGlyphKind.GLYPH_COMBO, "%d COMBO!" % maxi(1, combo_count), 1.2)


func play_kill(kill_count: int) -> void:
	var lbl: String = "%d KILL!" % kill_count if kill_count > 1 else "KO!"
	play_glyph(EGlyphKind.GLYPH_KILL, lbl, 1.2)


func stop() -> void:
	active_kind = EGlyphKind.GLYPH_NONE
	_sprite_res = null
	visible = false
	queue_redraw()


func _process(delta: float) -> void:
	if active_kind == EGlyphKind.GLYPH_NONE or not visible:
		return
	elapsed += delta
	if _sprite_res != null and _sprite_res.get_frame_count() > 1:
		_frame_accum += delta
		var d: float = _sprite_res.get_frame_delay_sec(_frame_idx)
		if _frame_accum >= d:
			_frame_accum -= d
			_frame_idx = mini(_frame_idx + 1, _sprite_res.get_frame_count() - 1)
	if elapsed >= duration:
		var done_kind: int = active_kind
		stop()
		banner_finished.emit(done_kind)
		return
	queue_redraw()


func _draw() -> void:
	if active_kind == EGlyphKind.GLYPH_NONE or not GLYPH_PRESETS.has(active_kind):
		return
	var preset: Dictionary = GLYPH_PRESETS[active_kind] as Dictionary
	var base_y: float = float(preset.get("y", 240.0))
	var alpha: float = 1.0
	if elapsed > duration * 0.78:
		alpha = clampf(1.0 - (elapsed - duration * 0.78) / maxf(0.05, duration * 0.22), 0.0, 1.0)
	var mod := Color(1.0, 1.0, 1.0, alpha)

	# 1. Authentic sprite glyph if available in Assets/fx/Game/
	if _sprite_res != null and _sprite_res.is_valid():
		var tex: Texture2D = _sprite_res.get_frame_texture(_frame_idx)
		if tex != null:
			var sz: Vector2 = tex.get_size()
			var bounce: float = -absf(sin(elapsed * 8.0)) * 10.0 * maxf(0.0, 1.0 - elapsed * 1.4)
			var pos: Vector2 = Vector2((size.x - sz.x) * 0.5, base_y - sz.y * 0.5 + bounce)
			draw_texture_rect(tex, Rect2(pos, sz), false, mod)
			return

	# 2. Letter-by-letter Crazy Arcade arcade-bounce fallback using original X spacing
	var font: Font = ThemeDB.fallback_font
	if font == null or custom_text.is_empty():
		return
	var base_col: Color = (preset.get("color", Color(1.0, 0.88, 0.20)) as Color)
	base_col.a = alpha
	var outline_col := Color(0.06, 0.12, 0.28, alpha)
	var letter_xs: Array = preset.get("letter_xs", []) as Array
	var font_sz: int = 44
	var char_step: float = 38.0
	var start_x: float = (size.x - float(custom_text.length()) * char_step) * 0.5

	for i in range(custom_text.length()):
		var ch: String = custom_text.substr(i, 1)
		if ch == " ":
			continue
		var lx: float = float(letter_xs[i]) if i < letter_xs.size() else (start_x + float(i) * char_step)
		var delay_i: float = float(i) * 0.045
		var local_t: float = maxf(0.0, elapsed - delay_i)
		var drop: float = -maxf(0.0, 1.0 - local_t * 6.0) * 34.0
		var wave: float = sin(local_t * 7.0 + float(i) * 0.6) * 4.0 * maxf(0.0, 1.0 - local_t)
		var p := Vector2(lx, base_y + drop + wave)
		draw_string_outline(font, p, ch, HORIZONTAL_ALIGNMENT_LEFT, -1, font_sz, 7, outline_col)
		draw_string(font, p, ch, HORIZONTAL_ALIGNMENT_LEFT, -1, font_sz, base_col)
