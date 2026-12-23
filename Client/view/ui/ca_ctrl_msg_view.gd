# @orig_class: CCtrlMsgView, CAdminMsgViewIME
# @port_phase: P2_UI_CORE
class_name CACtrlMsgView
extends PanelContainer

# Scrollable color-coded chat & system/admin message log mirroring:
#   - CCtrlMsgView    (lobby/prepare/game chat transcript, bridged to Client/sim/ui/ui_text_box.gd)
#   - CAdminMsgViewIME (highlighted GM / system broadcast banner lines)

enum EMsgKind {
	MSG_NORMAL = 0,
	MSG_TEAM = 1,
	MSG_WHISPER = 2,
	MSG_GUILD = 3,
	MSG_SYSTEM = 4,
	MSG_ADMIN = 5,
}

const KIND_HEX: Dictionary = {
	EMsgKind.MSG_NORMAL: "#F4FAFF",
	EMsgKind.MSG_TEAM: "#66E0FF",
	EMsgKind.MSG_WHISPER: "#FFA8F0",
	EMsgKind.MSG_GUILD: "#8CFF88",
	EMsgKind.MSG_SYSTEM: "#FFE066",
	EMsgKind.MSG_ADMIN: "#FF6B5A",
}

var control_id: int = 0
var sim_text_box: UITextBox = null
var max_lines: int = 120
var _entries: Array[Dictionary] = []
var _rtl: RichTextLabel = null
var no_fallback_draw: bool = false
var normal_text_hex: String = ""


func _init(p_id: int = 0, p_size: Vector2 = Vector2(360.0, 120.0)) -> void:
	control_id = p_id
	size = p_size
	custom_minimum_size = p_size
	add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.05, 0.14, 0.30, 0.78), Color(0.40, 0.72, 0.98, 0.85), 6, 1, 6, 4, 0))

	_rtl = RichTextLabel.new()
	_rtl.bbcode_enabled = true
	_rtl.scroll_following = true
	_rtl.fit_content = false
	_rtl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rtl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_rtl.add_theme_font_size_override("normal_font_size", 12)
	add_child(_rtl)


func set_orig_rect(x: float, y: float, w: float, h: float) -> void:
	position = Vector2(x, y)
	size = Vector2(w, h)
	custom_minimum_size = size


func bind_sim_text_box(p_sim: UITextBox) -> void:
	sim_text_box = p_sim
	if sim_text_box != null:
		max_lines = sim_text_box.max_lines
		sync_from_sim()


func sync_from_sim() -> void:
	if sim_text_box == null:
		return
	_entries.clear()
	for line: String in sim_text_box.lines:
		_entries.append({"sender": "", "text": line, "kind": EMsgKind.MSG_NORMAL})
	_rebuild_bbcode()


func append_message(sender: String, body: String, kind: int = EMsgKind.MSG_NORMAL) -> void:
	var plain: String = ("%s: %s" % [sender, body]) if not sender.is_empty() else body
	_entries.append({"sender": sender, "text": body, "kind": kind})
	if _entries.size() > max_lines:
		_entries.pop_front()
	if sim_text_box != null:
		sim_text_box.append_line(plain)
	_rebuild_bbcode()


func append_admin_broadcast(body: String) -> void:
	append_message("[GM]", body, EMsgKind.MSG_ADMIN)


func clear_messages() -> void:
	_entries.clear()
	if sim_text_box != null:
		sim_text_box.clear_lines()
	if _rtl != null:
		_rtl.clear()


func get_line_count() -> int:
	return _entries.size()


func get_v_scroll_bar() -> VScrollBar:
	if _rtl == null:
		return null
	return _rtl.get_v_scroll_bar()


func set_no_fallback_draw(flag: bool, font_size: int = 11) -> void:
	no_fallback_draw = flag
	set_transparent_over_sprite(flag, font_size)


func set_transparent_over_sprite(transparent: bool, font_size: int = 11) -> void:
	if transparent or no_fallback_draw:
		var empty := StyleBoxEmpty.new()
		empty.content_margin_left = 4.0
		empty.content_margin_right = 4.0
		empty.content_margin_top = 2.0
		empty.content_margin_bottom = 2.0
		add_theme_stylebox_override("panel", empty)
	else:
		add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.05, 0.14, 0.30, 0.78), Color(0.40, 0.72, 0.98, 0.85), 6, 1, 6, 4, 0))
	if _rtl != null:
		_rtl.add_theme_font_size_override("normal_font_size", font_size)
		var vsb: VScrollBar = _rtl.get_v_scroll_bar()
		if vsb != null:
			vsb.visible = not (transparent or no_fallback_draw)


func set_normal_text_color(col: Color) -> void:
	normal_text_hex = "#" + col.to_html(false)
	_rebuild_bbcode()


func _rebuild_bbcode() -> void:
	if _rtl == null:
		return
	var out: PackedStringArray = PackedStringArray()
	for e: Dictionary in _entries:
		var kind: int = int(e.get("kind", EMsgKind.MSG_NORMAL))
		var hex: String = normal_text_hex if (kind == EMsgKind.MSG_NORMAL and not normal_text_hex.is_empty()) else str(KIND_HEX.get(kind, "#F4FAFF"))
		var sender: String = _escape_bbcode(str(e.get("sender", "")))
		var text_str: String = _escape_bbcode(str(e.get("text", "")))
		if kind == EMsgKind.MSG_ADMIN:
			out.append("[color=%s][b]%s %s[/b][/color]" % [hex, sender, text_str])
		elif not sender.is_empty():
			out.append("[color=%s][b]%s:[/b] %s[/color]" % [hex, sender, text_str])
		else:
			out.append("[color=%s]%s[/color]" % [hex, text_str])
	_rtl.text = "\n".join(out)


static func _escape_bbcode(raw: String) -> String:
	return raw.replace("[", "[lb]")
