# @orig_class: CFontMan, CFxFontReal
# @port_phase: P1_GFX
class_name CAFontRenderer
extends RefCounted

# Mirrors CFontMan (ca_part2.c:822060) + 8-slot CFxFontReal (ca_part2.c:822040).
# Bridges Client/sim/system/font_man.gd to Godot Font drawing with outline & shadow presets.

const MAX_FONT_SLOTS: int = 8

var sim_font_man: FontMan = null
var _slots: Array[Dictionary] = []
var active_slot: int = 0


func _init(p_sim: FontMan = null) -> void:
	sim_font_man = p_sim
	_init_default_slots()
	if sim_font_man != null:
		sync_from_sim()


func _init_default_slots() -> void:
	_slots.clear()
	var presets: Array[Dictionary] = [
		{"id": 0, "name": "Body12", "size": 12, "color": Color(0.08, 0.20, 0.44), "outline_size": 0, "outline_color": Color(0.0, 0.0, 0.0, 0.0), "shadow": false},
		{"id": 1, "name": "BodyBold12", "size": 12, "color": Color(1.0, 0.98, 0.90), "outline_size": 2, "outline_color": Color(0.05, 0.14, 0.34), "shadow": true},
		{"id": 2, "name": "Title15", "size": 15, "color": Color(1.0, 0.96, 0.72), "outline_size": 3, "outline_color": Color(0.05, 0.14, 0.34), "shadow": true},
		{"id": 3, "name": "Banner24", "size": 24, "color": Color(1.0, 0.88, 0.22), "outline_size": 5, "outline_color": Color(0.08, 0.12, 0.28), "shadow": true},
		{"id": 4, "name": "Chat11", "size": 11, "color": Color(0.95, 0.98, 1.0), "outline_size": 1, "outline_color": Color(0.02, 0.08, 0.20), "shadow": false},
		{"id": 5, "name": "Nickname11", "size": 11, "color": Color(1.0, 1.0, 1.0), "outline_size": 2, "outline_color": Color(0.04, 0.08, 0.18), "shadow": false},
		{"id": 6, "name": "SystemGold13", "size": 13, "color": Color(1.0, 0.90, 0.32), "outline_size": 2, "outline_color": Color(0.18, 0.08, 0.02), "shadow": true},
		{"id": 7, "name": "Small10", "size": 10, "color": Color(0.90, 0.95, 1.0), "outline_size": 1, "outline_color": Color(0.04, 0.10, 0.22), "shadow": false},
	]
	for p: Dictionary in presets:
		p["font"] = ThemeDB.fallback_font
		_slots.append(p)


func sync_from_sim() -> void:
	if sim_font_man == null:
		return
	for raw_id in sim_font_man.loaded_fonts.keys():
		var fid: int = int(raw_id)
		var info: Dictionary = sim_font_man.loaded_fonts[raw_id] as Dictionary
		var sz: int = int(info.get("size", 12))
		var fam: String = str(info.get("family", ""))
		configure_slot(fid, sz, Color(1.0, 1.0, 1.0), 2, Color(0.04, 0.10, 0.24), null, fam)


func configure_slot(
	slot_id: int,
	size_px: int,
	color: Color = Color(1.0, 1.0, 1.0),
	outline_size: int = 0,
	outline_color: Color = Color(0.05, 0.12, 0.28),
	font_res: Font = null,
	family_name: String = ""
) -> void:
	var idx: int = clampi(slot_id, 0, MAX_FONT_SLOTS - 1)
	var rec: Dictionary = _slots[idx]
	rec["size"] = maxi(6, size_px)
	rec["color"] = color
	rec["outline_size"] = maxi(0, outline_size)
	rec["outline_color"] = outline_color
	if font_res != null:
		rec["font"] = font_res
	elif rec.get("font", null) == null:
		rec["font"] = ThemeDB.fallback_font
	if not family_name.is_empty():
		rec["name"] = family_name


func get_slot(slot_id: int = -1) -> Dictionary:
	var idx: int = clampi(active_slot if slot_id < 0 else slot_id, 0, MAX_FONT_SLOTS - 1)
	return _slots[idx]


func measure_text(text: String, slot_id: int = -1, override_size: int = -1) -> Vector2:
	var rec: Dictionary = get_slot(slot_id)
	var f: Font = rec.get("font", ThemeDB.fallback_font) as Font
	if f == null:
		return Vector2.ZERO
	var sz: int = override_size if override_size > 0 else int(rec.get("size", 12))
	return f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, sz)


func draw_text(
	canvas: CanvasItem,
	pos: Vector2,
	text: String,
	slot_id: int = -1,
	align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT,
	max_width: float = -1.0,
	override_color: Color = Color(-1.0, -1.0, -1.0, -1.0),
	override_size: int = -1
) -> void:
	if canvas == null or text.is_empty():
		return
	var rec: Dictionary = get_slot(slot_id)
	var f: Font = rec.get("font", ThemeDB.fallback_font) as Font
	if f == null:
		return
	var sz: int = override_size if override_size > 0 else int(rec.get("size", 12))
	var col: Color = (rec.get("color", Color.WHITE) as Color) if override_color.r < 0.0 else override_color
	var out_sz: int = int(rec.get("outline_size", 0))
	var out_col: Color = rec.get("outline_color", Color(0.05, 0.12, 0.28)) as Color
	var baseline: Vector2 = pos + Vector2(0.0, float(sz))
	if bool(rec.get("shadow", false)):
		canvas.draw_string(f, baseline + Vector2(1.0, 2.0), text, align, max_width, sz, Color(0.0, 0.0, 0.0, 0.42))
	if out_sz > 0 and out_col.a > 0.0:
		canvas.draw_string_outline(f, baseline, text, align, max_width, sz, out_sz, out_col)
	canvas.draw_string(f, baseline, text, align, max_width, sz, col)
