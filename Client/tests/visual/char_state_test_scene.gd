# Parameterized Character State Visual Test Screen (800x600, 6x4 grid of 24 authentic GOBomber states).
class_name CharStateTestScene
extends Control

const VIEWPORT_WIDTH: int = 800
const VIEWPORT_HEIGHT: int = 600
const GRID_COLS: int = 6
const GRID_ROWS: int = 4
const GRID_MARGIN_X: int = 9
const GRID_TOP_Y: int = 36
const CELL_WIDTH: int = 127
const CELL_HEIGHT: int = 136
const CELL_GAP_X: int = 4
const CELL_GAP_Y: int = 4
const BOMBER_ANCHOR_X: int = 43
const BOMBER_ANCHOR_Y: int = 96

const TEST_STATES: Array[Dictionary] = [
	{"state": GOBomber.STATE_BLINK, "label": "0:Blink", "dir": GOBomberBase.DIR_DOWN},
	{"state": GOBomber.STATE_DIE, "label": "1:Die", "dir": GOBomberBase.DIR_DOWN, "dead": true},
	{"state": GOBomber.STATE_FAINT, "label": "2:Faint", "dir": GOBomberBase.DIR_DOWN},
	{"state": GOBomber.STATE_HURRAH, "label": "3:Hurrah", "dir": GOBomberBase.DIR_DOWN},
	{"state": GOBomber.STATE_STOP_BASE + GOBomberBase.DIR_LEFT, "label": "12:StopL", "dir": GOBomberBase.DIR_LEFT},
	{"state": GOBomber.STATE_STOP_BASE + GOBomberBase.DIR_UP, "label": "13:StopU", "dir": GOBomberBase.DIR_UP},
	{"state": GOBomber.STATE_STOP_BASE + GOBomberBase.DIR_RIGHT, "label": "14:StopR", "dir": GOBomberBase.DIR_RIGHT},
	{"state": GOBomber.STATE_STOP_BASE + GOBomberBase.DIR_DOWN, "label": "15:StopD", "dir": GOBomberBase.DIR_DOWN},
	{"state": GOBomber.STATE_WALK_BASE + GOBomberBase.DIR_LEFT, "label": "20:WalkL", "dir": GOBomberBase.DIR_LEFT},
	{"state": GOBomber.STATE_WALK_BASE + GOBomberBase.DIR_UP, "label": "21:WalkU", "dir": GOBomberBase.DIR_UP},
	{"state": GOBomber.STATE_WALK_BASE + GOBomberBase.DIR_RIGHT, "label": "22:WalkR", "dir": GOBomberBase.DIR_RIGHT},
	{"state": GOBomber.STATE_WALK_BASE + GOBomberBase.DIR_DOWN, "label": "23:WalkD", "dir": GOBomberBase.DIR_DOWN},
	{"state": GOBomber.STATE_RIDE_BASE + GOBomberBase.DIR_LEFT, "label": "4:RideL", "dir": GOBomberBase.DIR_LEFT, "ride": true},
	{"state": GOBomber.STATE_RIDE_BASE + GOBomberBase.DIR_UP, "label": "5:RideU", "dir": GOBomberBase.DIR_UP, "ride": true},
	{"state": GOBomber.STATE_RIDE_BASE + GOBomberBase.DIR_RIGHT, "label": "6:RideR", "dir": GOBomberBase.DIR_RIGHT, "ride": true},
	{"state": GOBomber.STATE_RIDE_BASE + GOBomberBase.DIR_DOWN, "label": "7:RideD", "dir": GOBomberBase.DIR_DOWN, "ride": true},
	{"state": GOBomber.STATE_THROW_BASE + GOBomberBase.DIR_LEFT, "label": "16:ThrowL", "dir": GOBomberBase.DIR_LEFT},
	{"state": GOBomber.STATE_THROW_BASE + GOBomberBase.DIR_DOWN, "label": "19:ThrowD", "dir": GOBomberBase.DIR_DOWN},
	{"state": GOBomber.STATE_START, "label": "24:Start", "dir": GOBomberBase.DIR_DOWN},
	{"state": GOBomber.STATE_LOCKED_IN, "label": "25:Trap", "dir": GOBomberBase.DIR_DOWN, "trap": true},
	{"state": GOBomber.STATE_SLIDE_BASE, "label": "27:Slide", "dir": GOBomberBase.DIR_DOWN},
	{"state": GOBomber.STATE_DRILL_BASE, "label": "35:Drill", "dir": GOBomberBase.DIR_DOWN},
	{"state": GOBomber.STATE_GHOST_APPEAR, "label": "43:GhostIn", "dir": GOBomberBase.DIR_DOWN, "ghost_appear": true},
	{"state": GOBomber.STATE_GHOST_WALK_BASE, "label": "44:GhostWalk", "dir": GOBomberBase.DIR_LEFT, "ghost_walk": true},
]

@export var char_code: String = "C01"
@export var team_color: int = GameplayEnums.ETeamColor.TEAM_RED

var _catalog: CatalogDB = null
var _header_label: Label = null
var _grid_root: Control = null
var _cell_records: Array[Dictionary] = []
var _chrome_built: bool = false


func _ready() -> void:
	_ensure_chrome()
	var parsed: Dictionary = parse_cli_args(OS.get_cmdline_user_args())
	var codes: Array[String] = parsed.get("codes", []) as Array[String]
	if parsed.has("team"):
		team_color = int(parsed.get("team", team_color))
	var out_dir: String = str(parsed.get("out", ""))
	if codes.is_empty():
		codes = [char_code]
	rebuild_for_char(codes[0])
	if not out_dir.is_empty() and is_inside_tree() and get_tree().current_scene == self:
		_capture_batch_and_quit(codes, out_dir)


func set_catalog_for_test(db: CatalogDB) -> void:
	_catalog = db


func _ensure_catalog() -> CatalogDB:
	if _catalog == null:
		_catalog = CatalogDB.new()
		_catalog.load_all()
	return _catalog


func _ensure_chrome() -> void:
	custom_minimum_size = Vector2(float(VIEWPORT_WIDTH), float(VIEWPORT_HEIGHT))
	size = Vector2(float(VIEWPORT_WIDTH), float(VIEWPORT_HEIGHT))
	clip_contents = true
	if _chrome_built:
		return
	_chrome_built = true

	var bg := ColorRect.new()
	bg.color = Color(0.09, 0.11, 0.15, 1.0)
	bg.position = Vector2.ZERO
	bg.size = Vector2(float(VIEWPORT_WIDTH), float(VIEWPORT_HEIGHT))
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	var header_bg := ColorRect.new()
	header_bg.color = Color(0.14, 0.18, 0.25, 1.0)
	header_bg.position = Vector2.ZERO
	header_bg.size = Vector2(float(VIEWPORT_WIDTH), 32.0)
	header_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(header_bg)

	_header_label = Label.new()
	_header_label.position = Vector2(12.0, 5.0)
	_header_label.size = Vector2(float(VIEWPORT_WIDTH - 24), 22.0)
	_header_label.add_theme_font_size_override("font_size", 14)
	_header_label.add_theme_color_override("font_color", Color(0.95, 0.97, 1.0, 1.0))
	_header_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_header_label)

	_grid_root = Control.new()
	_grid_root.position = Vector2.ZERO
	_grid_root.size = Vector2(float(VIEWPORT_WIDTH), float(VIEWPORT_HEIGHT))
	_grid_root.clip_contents = true
	_grid_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_grid_root)


static func parse_cli_args(args: PackedStringArray) -> Dictionary:
	var codes: Array[String] = []
	var out_dir: String = ""
	var has_team: bool = false
	var team_val: int = 0
	var i: int = 0
	while i < args.size():
		var tok: String = str(args[i]).strip_edges()
		if tok == "--out" and i + 1 < args.size():
			out_dir = str(args[i + 1]).strip_edges()
			i += 2
			continue
		if tok.begins_with("--out="):
			out_dir = tok.substr("--out=".length()).strip_edges()
			i += 1
			continue
		if tok == "--team" and i + 1 < args.size():
			has_team = true
			team_val = int(args[i + 1])
			i += 2
			continue
		if tok.begins_with("--team="):
			has_team = true
			team_val = int(tok.substr("--team=".length()))
			i += 1
			continue
		if not tok.begins_with("-"):
			codes.append(tok)
		i += 1
	var res: Dictionary = {"codes": codes, "out": out_dir}
	if has_team:
		res["team"] = team_val
	return res


static func format_visible_slot_diagnostics(bv: GOBomberView) -> String:
	if bv == null:
		return "none"
	var parts: Array[String] = []
	for slot_i in range(GOAvatar.AVATAR_SLOT_COUNT):
		var sp_s: Sprite2D = bv._avatar_static_sprites[slot_i] if slot_i < bv._avatar_static_sprites.size() else null
		var sp_a: Sprite2D = bv._avatar_adjust_sprites[slot_i] if slot_i < bv._avatar_adjust_sprites.size() else null
		var vis_s: bool = (sp_s != null and sp_s.visible and sp_s.texture != null)
		var vis_a: bool = (sp_a != null and sp_a.visible and sp_a.texture != null)
		if vis_s or vis_a:
			var tag: String = "%s%s" % ["S" if vis_s else "", "A" if vis_a else ""]
			parts.append("%d(%s)" % [slot_i, tag])
	if parts.is_empty():
		return "none"
	return ",".join(parts)


func _clear_grid() -> void:
	_cell_records.clear()
	if _grid_root == null:
		return
	for ch in _grid_root.get_children():
		_grid_root.remove_child(ch)
		ch.queue_free()


func _build_cell_bomber_and_view(cid: int, spec: Dictionary, db: CatalogDB) -> Dictionary:
	var dir_idx: int = int(spec.get("dir", GOBomberBase.DIR_DOWN))
	var st_idx: int = int(spec.get("state", GOBomber.STATE_BLINK))

	var b := GOBomber.new()
	b.set_char_id_and_avatar(cid, team_color)
	b.set_valid(true)
	b.set_pos(BOMBER_ANCHOR_X, BOMBER_ANCHOR_Y)
	b.sync_last_update_pos()
	b.custom_state_name = ""
	b.anim_index = 0
	b.anim_tick = 0
	b.move_dir = dir_idx
	b.state = st_idx

	if bool(spec.get("dead", false)):
		b.is_dead = true

	if bool(spec.get("ride", false)):
		b.ship = GOShip.new(b)
		b.ship.init_ship(AssetEnums.EShipId.SHIP_OWL, 0, {"attr_speed": [5, 4]}, "Ship/Owl", [])
		db.bind_game_object(b.ship, "Ship/Owl")
		b.ship.set_state_and_reset(dir_idx)
		b.ship.set_pos(b.pos_x, b.pos_y)
		b.ship.sync_last_update_pos()
		b.ship.set_valid(true)
		b.is_mounted_ship = true

	var bubble: GOBubble = null
	if bool(spec.get("trap", false)):
		b.is_trapped = true
		bubble = GOBubble.new(-1, 150)
		bubble.attach_to_bomber(b, 150)
		db.bind_game_object(bubble, "Bomb/Bubble")

	if bool(spec.get("ghost_walk", false)):
		b.ghost_flag = true

	var bv := GOBomberView.new()
	bv._ready()
	bv.is_ally_of_local_viewer = true
	bv.bind_bomber(b, db)
	if bubble != null:
		bv.bound_bubble = bubble
	bv.sync_from_sim(0)
	bv.z_index = 0

	var diag: String = format_visible_slot_diagnostics(bv)
	return {
		"label": str(spec.get("label", "")),
		"state": st_idx,
		"bomber": b,
		"view": bv,
		"bubble": bubble,
		"diag": diag,
	}


func rebuild_for_char(p_char_code: String) -> void:
	_ensure_chrome()
	_clear_grid()
	var db: CatalogDB = _ensure_catalog()
	var requested: String = p_char_code.strip_edges()
	var cid: int = CharacterCatalog.get_char_id_for_code(requested)
	if cid < 0:
		cid = CharacterCatalog.CHAR_BAZZI
	char_code = CharacterCatalog.get_char_code(cid)

	if _header_label != null:
		var cname: String = CharacterCatalog.get_char_name_vn(cid)
		var mode_tag: String = "3-part" if GOAvatar.is_three_part_char_code(char_code) else "1-part"
		_header_label.text = "CHAR STATE TEST | %s (%s, id=%d, %s) | Team=%d | 24 States" % [char_code, cname, cid, mode_tag, team_color]

	for idx in range(TEST_STATES.size()):
		var spec: Dictionary = TEST_STATES[idx]
		var col: int = idx % GRID_COLS
		var row: int = int(idx / GRID_COLS)
		var cx: float = float(GRID_MARGIN_X + col * (CELL_WIDTH + CELL_GAP_X))
		var cy: float = float(GRID_TOP_Y + row * (CELL_HEIGHT + CELL_GAP_Y))

		var cell := Control.new()
		cell.position = Vector2(cx, cy)
		cell.size = Vector2(float(CELL_WIDTH), float(CELL_HEIGHT))
		cell.clip_contents = true
		cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_grid_root.add_child(cell)

		var cell_bg := ColorRect.new()
		cell_bg.color = Color(0.15, 0.19, 0.25, 1.0)
		cell_bg.position = Vector2.ZERO
		cell_bg.size = Vector2(float(CELL_WIDTH), float(CELL_HEIGHT))
		cell_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.add_child(cell_bg)

		var footer_bg := ColorRect.new()
		footer_bg.color = Color(0.10, 0.13, 0.18, 0.92)
		footer_bg.position = Vector2(0.0, float(CELL_HEIGHT - 20))
		footer_bg.size = Vector2(float(CELL_WIDTH), 20.0)
		footer_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.add_child(footer_bg)

		var anchor_h := ColorRect.new()
		anchor_h.color = Color(0.35, 0.45, 0.58, 0.45)
		anchor_h.position = Vector2(float(BOMBER_ANCHOR_X + 12), float(BOMBER_ANCHOR_Y))
		anchor_h.size = Vector2(16.0, 1.0)
		anchor_h.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.add_child(anchor_h)

		var rec: Dictionary = _build_cell_bomber_and_view(cid, spec, db)
		var bv: GOBomberView = rec.get("view", null) as GOBomberView
		if bv != null:
			cell.add_child(bv)

		var title_lbl := Label.new()
		title_lbl.position = Vector2(4.0, 2.0)
		title_lbl.size = Vector2(float(CELL_WIDTH - 8), 16.0)
		title_lbl.text = str(rec.get("label", ""))
		title_lbl.add_theme_font_size_override("font_size", 11)
		title_lbl.add_theme_color_override("font_color", Color(0.95, 0.88, 0.55, 1.0))
		title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.add_child(title_lbl)

		var diag_lbl := Label.new()
		diag_lbl.position = Vector2(4.0, float(CELL_HEIGHT - 18))
		diag_lbl.size = Vector2(float(CELL_WIDTH - 8), 16.0)
		diag_lbl.text = str(rec.get("diag", "none"))
		diag_lbl.add_theme_font_size_override("font_size", 10)
		diag_lbl.add_theme_color_override("font_color", Color(0.68, 0.90, 0.78, 1.0))
		diag_lbl.clip_text = true
		diag_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.add_child(diag_lbl)

		rec["cell"] = cell
		rec["diag_label"] = diag_lbl
		_cell_records.append(rec)


func get_cell_count() -> int:
	return _cell_records.size()


func get_cell_labels() -> Array[String]:
	var out: Array[String] = []
	for rec: Dictionary in _cell_records:
		out.append(str(rec.get("label", "")))
	return out


func get_cell_slot_diagnostics() -> Array[String]:
	var out: Array[String] = []
	for rec: Dictionary in _cell_records:
		out.append(str(rec.get("diag", "")))
	return out


func get_cell_record(idx: int) -> Dictionary:
	if idx < 0 or idx >= _cell_records.size():
		return {}
	return _cell_records[idx]


func _capture_batch_and_quit(codes: Array[String], out_dir: String) -> void:
	var abs_out: String = ProjectSettings.globalize_path(out_dir) if out_dir.begins_with("res://") or out_dir.begins_with("user://") else out_dir
	DirAccess.make_dir_recursive_absolute(abs_out)
	for raw_code: String in codes:
		rebuild_for_char(raw_code)
		await get_tree().process_frame
		await get_tree().process_frame
		var vp_tex: ViewportTexture = get_viewport().get_texture()
		if vp_tex != null:
			var img: Image = vp_tex.get_image()
			if img != null:
				img.save_png(abs_out.path_join("%s.png" % char_code))
	get_tree().quit(0)
