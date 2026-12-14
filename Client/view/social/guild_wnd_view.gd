# @orig_class: CGuildWnd, CMyGuildWnd, CMakeGuildDlg, CFindGuildDlg, CGuildInfoDlg, CGuildInfoWnd, CGuildUserListWnd, CGuildAdminWnd, CGuildBBSWnd, CGuildMarkDrawer, CGuildMarkEditorDlg, CGuildMessageManager, CGuildNameChange, CGuildNoticeDlg, CGuildPopUpMenuDlg, CGOGuildTag, COneClickGameGuildPopup, CNMDownloadGuildMarkFileFunc, CNMGuildMemberLevelInfo, CNMMonitorGuildOnlineInfoFunc, CNMMonitorGuildOnlineInfoExFunc, CItemLockQuestionMan
# @port_phase: P5_SOCIAL_MODES
class_name GuildWndView
extends CAUIPanel

# Authentic Crazy Arcade Guild Hub & Pixel Mark Editor mirroring:
#   - CGuildWnd / CMyGuildWnd / CMakeGuildDlg / CFindGuildDlg / CGuildInfoDlg
#   - CGuildUserListWnd / CGuildAdminWnd / CGuildBBSWnd / CGuildNoticeDlg / CGuildNameChange
#   - CGuildMarkDrawer / CGuildMarkEditorDlg (interactive 8x8 pixel emblem editor!)

signal guild_created(guild_name: String)
signal guild_notice_posted(notice: String)
signal dialog_closed

const CMD_CREATE_GUILD: int = 9801
const CMD_POST_NOTICE: int = 9802
const CMD_CLEAR_MARK: int = 9803
const CMD_CLOSE: int = 9804

var ctx: AppContext = null
var img_lib: CAImageLib = null
var guild_name: String = "BoomLegends"
var guild_notice: String = "Chào mừng thành viên Bang hội BoomLegends! Thi đấu vui vẻ mỗi ngày!"
var guild_members: Array[Dictionary] = [
	{"name": "test01", "rank": "Bang Chủ", "level": 32, "online": true},
	{"name": "test02", "rank": "Phó Bang", "level": 24, "online": true},
	{"name": "test03", "rank": "Thành viên", "level": 18, "online": false},
]
var mark_pixels: PackedInt32Array = PackedInt32Array()

var _frame: PanelContainer = null
var _body: PanelContainer = null
var _tabs: CACtrlTab = null
var _guild_symbol_img: CACtrlImage = null
var _info_lbl: CACtrlLabel = null
var _member_list: CACtrlListCombo = null
var _edit_guild_name: CACtrlEdit = null
var _edit_notice: CACtrlEdit = null
var _mark_canvas: Control = null
var _status_lbl: CACtrlLabel = null


func _init() -> void:
	super._init(9800, Vector2(90.0, 62.0), Vector2(620.0, 474.0))
	visible = false
	draw_fallback_frame = false
	mark_pixels.resize(64)
	for i in range(64):
		var x: int = i % 8
		var y: int = i / 8
		mark_pixels[i] = 1 if (x == 0 or x == 7 or y == 0 or y == 7 or (x == y)) else 0
	_build_ui()
	command_received.connect(_on_command)


func bind_context(p_ctx: AppContext, p_img_lib: CAImageLib) -> void:
	ctx = p_ctx
	img_lib = p_img_lib
	if img_lib != null:
		var bg: CAImageResource = img_lib.load_sprite_candidates([
			"Guild/G_back00",
			"Guild/Dlg_GuildMarkEditor",
		])
		if bg != null and bg.is_valid():
			set_bg_image(bg)
		if _guild_symbol_img != null:
			_guild_symbol_img.bind_sprite(img_lib, [
				"Guild/G_Symbol00",
				"Guild/G_Symbol01",
				"Guild/G_Frame00",
			], Vector2.ZERO)
		CAUISkinRegistry.bind_tree_buttons(self, img_lib, {
			CMD_POST_NOTICE: "guild_notice",
			CMD_CREATE_GUILD: "guild_change",
			CMD_CLEAR_MARK: "common_cancel",
			CMD_CLOSE: "common_close",
		})
	if has_valid_bg_sprite():
		if _frame != null:
			_frame.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.0, 0.0, 0.0, 0.0), Color(0.0, 0.0, 0.0, 0.0), 0, 0, 10, 10, 0))
		if _body != null:
			CAOrigUI.style_inner_panel(_body, Color(0.95, 0.99, 1.0, 0.76))
	if ctx != null and not ctx.active_guild_name.is_empty():
		guild_name = ctx.active_guild_name
	_refresh_guild_ui()


func open_guild(tab_idx: int = 0) -> void:
	_refresh_guild_ui()
	if _tabs != null:
		_tabs.select_tab(tab_idx, false)
	visible = true
	move_spring_to(Vector2(90.0, 62.0), Vector2(90.0, 38.0))


func close_dialog() -> void:
	visible = false
	dialog_closed.emit()


func _refresh_guild_ui() -> void:
	if _info_lbl != null:
		_info_lbl.text = "Bang hội: [%s]  |  Thành viên: %d\nThông báo Bang (CGuildNoticeDlg): %s" % [
			guild_name, guild_members.size(), guild_notice
		]
	if _member_list != null:
		_member_list.clear_items()
		for m: Dictionary in guild_members:
			var st: String = "Online" if bool(m.get("online", false)) else "Offline"
			_member_list.add_entry("%s — %s (Lv.%d) [%s]" % [
				str(m.get("name", "")), str(m.get("rank", "")), int(m.get("level", 1)), st
			])
	if _mark_canvas != null:
		_mark_canvas.queue_redraw()


func _build_ui() -> void:
	_frame = PanelContainer.new()
	_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	CAOrigUI.style_dialog_panel(_frame)
	add_child(_frame)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	_frame.add_child(vb)

	vb.add_child(CAOrigUI.make_dialog_header("BANG HỘI & BIỂU TƯỢNG BANG (CGuildWnd)", Callable(self, "close_dialog")))

	_tabs = CACtrlTab.new(9810, Vector2.ZERO, Vector2(596.0, 30.0))
	_tabs.default_tab_size = Vector2(190.0, 28.0)
	vb.add_child(_tabs)

	_body = PanelContainer.new()
	_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(_body)
	vb.add_child(_body)

	# Tab 0: My Guild + Members + BBS Notice
	var p_my := VBoxContainer.new()
	p_my.add_theme_constant_override("separation", 6)
	_body.add_child(p_my)

	var hdr_row := HBoxContainer.new()
	hdr_row.add_theme_constant_override("separation", 8)
	p_my.add_child(hdr_row)

	_guild_symbol_img = CACtrlImage.new(9808, Vector2.ZERO, Vector2(36.0, 36.0))
	_guild_symbol_img.set_playing(true, true)
	hdr_row.add_child(_guild_symbol_img)

	_info_lbl = CACtrlLabel.new(9809, "")
	_info_lbl.custom_minimum_size = Vector2(500.0, 38.0)
	_info_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_info_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CAOrigUI.style_label_body(_info_lbl, 12, CAOrigUI.COL_TEXT_NAVY)
	hdr_row.add_child(_info_lbl)

	_member_list = CACtrlListCombo.new(9811, CACtrlListCombo.EListMode.MODE_LISTBOX, Vector2(572.0, 144.0))
	p_my.add_child(_member_list)

	var n_row := HBoxContainer.new()
	n_row.add_theme_constant_override("separation", 6)
	p_my.add_child(n_row)

	_edit_notice = CACtrlEdit.new(9812, 96, false)
	_edit_notice.placeholder_text = "Cập nhật bảng tin / thông báo Bang hội (CGuildBBSWnd)..."
	_edit_notice.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_edit_notice.custom_minimum_size = Vector2(0.0, 26.0)
	_edit_notice.apply_orig_style(false, 12)
	n_row.add_child(_edit_notice)

	var btn_post := CACtrlButton.new(CMD_POST_NOTICE, Vector2.ZERO)
	btn_post.bind_sprite(null, [], Vector2.ZERO, "Đăng tin", Vector2(96.0, 26.0), "gold", false)
	btn_post.command_triggered.connect(_on_command)
	n_row.add_child(btn_post)

	# Tab 1: Create / Rename Guild (CMakeGuildDlg / CGuildNameChange)
	var p_mk := VBoxContainer.new()
	p_mk.visible = false
	p_mk.add_theme_constant_override("separation", 10)
	_body.add_child(p_mk)

	var mk_hint := CACtrlLabel.new(9814, "Tạo Bang hội mới hoặc đổi tên Bang hội hiện tại (CMakeGuildDlg / CGuildNameChange):")
	CAOrigUI.style_label_body(mk_hint, 12, CAOrigUI.COL_TEXT_NAVY)
	p_mk.add_child(mk_hint)

	_edit_guild_name = CACtrlEdit.new(9813, 24, false)
	_edit_guild_name.placeholder_text = "Nhập tên Bang hội mới (4-20 ký tự)..."
	_edit_guild_name.custom_minimum_size = Vector2(0.0, 28.0)
	_edit_guild_name.apply_orig_style(false, 12)
	p_mk.add_child(_edit_guild_name)

	var btn_mk := CACtrlButton.new(CMD_CREATE_GUILD, Vector2.ZERO)
	btn_mk.bind_sprite(null, [], Vector2.ZERO, "TẠO / ĐỔI TÊN BANG", Vector2(180.0, 32.0), "gold", false)
	btn_mk.command_triggered.connect(_on_command)
	p_mk.add_child(btn_mk)

	# Tab 2: Interactive 8x8 Pixel Guild Mark Editor (CGuildMarkEditorDlg)
	var p_mark := VBoxContainer.new()
	p_mark.visible = false
	p_mark.add_theme_constant_override("separation", 8)
	_body.add_child(p_mark)

	var m_hint := CACtrlLabel.new(9815, "Nhấp vào các ô lưới 8x8 để vẽ biểu tượng Bang hội (CGuildMarkEditorDlg):")
	CAOrigUI.style_label_body(m_hint, 12, CAOrigUI.COL_TEXT_NAVY)
	p_mark.add_child(m_hint)

	_mark_canvas = Control.new()
	_mark_canvas.custom_minimum_size = Vector2(160.0, 160.0)
	_mark_canvas.draw.connect(_draw_mark_editor)
	_mark_canvas.gui_input.connect(_on_mark_input)
	var mc := CenterContainer.new()
	mc.add_child(_mark_canvas)
	p_mark.add_child(mc)

	var btn_clr := CACtrlButton.new(CMD_CLEAR_MARK, Vector2.ZERO)
	btn_clr.bind_sprite(null, [], Vector2.ZERO, "Xóa biểu tượng", Vector2(138.0, 28.0), "blue", false)
	btn_clr.command_triggered.connect(_on_command)
	p_mark.add_child(btn_clr)

	_tabs.add_tab("Bang Của Tôi", null, [], p_my)
	_tabs.add_tab("Tạo / Đổi Tên Bang", null, [], p_mk)
	_tabs.add_tab("Vẽ Biểu Tượng", null, [], p_mark)

	_status_lbl = CACtrlLabel.new(9816, "Quản lý Bang hội, bảng tin và biểu tượng.")
	CAOrigUI.style_label_body(_status_lbl, 11, Color(1.0, 0.96, 0.78))
	vb.add_child(_status_lbl)

	var btn_close := CACtrlButton.new(CMD_CLOSE, Vector2.ZERO)
	btn_close.bind_sprite(null, [], Vector2.ZERO, "ĐÓNG", Vector2(110.0, 30.0), "blue", false)
	btn_close.command_triggered.connect(_on_command)
	vb.add_child(btn_close)


func _draw_mark_editor() -> void:
	if _mark_canvas == null:
		return
	var cell: float = 20.0
	for y in range(8):
		for x in range(8):
			var on: bool = mark_pixels[y * 8 + x] != 0
			var rect := Rect2(Vector2(float(x) * cell, float(y) * cell), Vector2(cell, cell))
			_mark_canvas.draw_rect(rect, Color(1.0, 0.84, 0.18) if on else Color(0.10, 0.24, 0.50), true)
			_mark_canvas.draw_rect(rect, Color(0.54, 0.80, 1.0, 0.65), false, 1.0)


func _on_mark_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton:
		var mb: InputEventMouseButton = ev as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			var gx: int = int(mb.position.x / 20.0)
			var gy: int = int(mb.position.y / 20.0)
			if gx >= 0 and gx < 8 and gy >= 0 and gy < 8:
				var idx: int = gy * 8 + gx
				mark_pixels[idx] = 0 if mark_pixels[idx] != 0 else 1
				_mark_canvas.queue_redraw()


func _on_command(cid: int) -> void:
	if cid == CMD_CLOSE:
		close_dialog()
	elif cid == CMD_POST_NOTICE:
		var txt: String = _edit_notice.text.strip_edges() if _edit_notice != null else ""
		if txt.is_empty():
			return
		guild_notice = txt
		_edit_notice.text = ""
		_refresh_guild_ui()
		if _status_lbl != null:
			_status_lbl.text = "Đã cập nhật bảng tin Bang hội!"
		guild_notice_posted.emit(guild_notice)
	elif cid == CMD_CREATE_GUILD:
		var gn: String = _edit_guild_name.text.strip_edges() if _edit_guild_name != null else ""
		if gn.length() < 3:
			if _status_lbl != null:
				_status_lbl.text = "Tên Bang hội phải có ít nhất 3 ký tự."
			return
		guild_name = gn
		if ctx != null:
			ctx.active_guild_name = gn
		_edit_guild_name.text = ""
		_refresh_guild_ui()
		if _status_lbl != null:
			_status_lbl.text = "Đã cập nhật Bang hội: [%s]!" % gn
		guild_created.emit(gn)
	elif cid == CMD_CLEAR_MARK:
		for i in range(64):
			mark_pixels[i] = 0
		if _mark_canvas != null:
			_mark_canvas.queue_redraw()
