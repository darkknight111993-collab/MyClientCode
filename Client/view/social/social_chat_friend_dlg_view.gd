# @orig_class: CFriendSearchDlg, CNMChatDlg, CNMSendGuildChatMessageFunc, CChatCommand, CChatIgnoreDlg, CAskChatIgnoreDlg, CDenyWhisperListDlg, CDenyWhisperPopupDlg, CSpeakerMultiLineDlg, CNoSpeakerDlg, CGOChatBalloon, CCAHeroChatBalloon, CGONpcCaptainChatWindow, CDominoText
# @port_phase: P5_SOCIAL_MODES
class_name SocialChatFriendDlgView
extends CAUIPanel

# Authentic Crazy Arcade Friends, Whisper/Ignore, Multi-Line Megaphone & Chat Balloon View mirroring:
#   - CFriendSearchDlg / CNMChatDlg / CNMSendGuildChatMessageFunc / CChatCommand
#   - CChatIgnoreDlg / CAskChatIgnoreDlg / CDenyWhisperListDlg / CDenyWhisperPopupDlg
#   - CSpeakerMultiLineDlg / CNoSpeakerDlg / CGOChatBalloon / CCAHeroChatBalloon / CGONpcCaptainChatWindow / CDominoText

signal friend_added(friend_name: String)
signal speaker_broadcasted(message: String)
signal whisper_sent(target: String, message: String)
signal dialog_closed

const CMD_ADD_FRIEND: int = 9701
const CMD_BLOCK_USER: int = 9702
const CMD_SEND_SPEAKER: int = 9703
const CMD_SEND_WHISPER: int = 9704
const CMD_CLOSE: int = 9705

var ctx: AppContext = null
var img_lib: CAImageLib = null
var ignored_users: Array[String] = []
var deny_all_whispers: bool = false
var _has_orig_bg: bool = false

var _frame: PanelContainer = null
var _body: PanelContainer = null
var _tabs: CACtrlTab = null
var _friend_list: CACtrlListCombo = null
var _edit_friend: CACtrlEdit = null
var _ignore_list: CACtrlListCombo = null
var _edit_ignore: CACtrlEdit = null
var _chk_deny_whisper: CACtrlToggle = null
var _speaker_img: CACtrlImage = null
var _speaker_edit: CACtrlMultiEdit = null
var _whisper_target: CACtrlEdit = null
var _whisper_msg: CACtrlEdit = null
var _balloon_preview: CACtrlLabel = null
var _status_lbl: CACtrlLabel = null


func _init() -> void:
	super._init(9700, Vector2(110.0, 74.0), Vector2(580.0, 448.0))
	visible = false
	draw_fallback_frame = false
	_build_ui()
	command_received.connect(_on_command)


func bind_context(p_ctx: AppContext, p_img_lib: CAImageLib) -> void:
	ctx = p_ctx
	img_lib = p_img_lib
	_has_orig_bg = false
	if img_lib != null:
		var bg: CAImageResource = img_lib.load_sprite_candidates([
			"Speaker/DlgSpeaker_main",
			"Square/SQ_DlgFriendSearch",
		])
		if bg != null and bg.is_valid():
			set_bg_image(bg)
			_has_orig_bg = true
		CAUISkinRegistry.bind_tree_buttons(self, img_lib, {
			CMD_ADD_FRIEND: "square_friend",
			CMD_SEND_WHISPER: "common_messenger",
			CMD_BLOCK_USER: "common_cancel",
			CMD_SEND_SPEAKER: "common_ok",
			CMD_CLOSE: "common_close",
		})
		if _speaker_img != null:
			_speaker_img.bind_sprite(img_lib, ["Speaker/Img_Speaker", "Speaker/DlgSpeaker_TextBar"], Vector2.ZERO, false, Vector2(44.0, 44.0), false)
	if _frame != null:
		if _has_orig_bg:
			_frame.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		else:
			CAOrigUI.style_dialog_panel(_frame)
	if _body != null:
		if _has_orig_bg:
			_body.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.95, 0.98, 1.0, 0.80), Color(0.56, 0.78, 0.96, 0.90), 8, 1, 8, 8, 0))
		else:
			CAOrigUI.style_inner_panel(_body)
	refresh_lists()


func open_social(tab_index: int = 0) -> void:
	refresh_lists()
	if _tabs != null:
		_tabs.select_tab(tab_index, false)
	visible = true
	move_spring_to(Vector2(110.0, 74.0), Vector2(110.0, 48.0))


func close_dialog() -> void:
	visible = false
	dialog_closed.emit()


func refresh_lists() -> void:
	if _friend_list != null:
		_friend_list.clear_items()
		var flist: Array[String] = []
		if ctx != null:
			flist = ctx.active_friends
		if flist.is_empty():
			_friend_list.add_entry("test02 (Online — Sảnh Chờ)")
			_friend_list.add_entry("test03 (Online — Phòng 04)")
		else:
			for fn: String in flist:
				_friend_list.add_entry("%s (Bạn bè)" % fn)
	if _ignore_list != null:
		_ignore_list.clear_items()
		for ig: String in ignored_users:
			_ignore_list.add_entry("%s [Đã chặn]" % ig)


func _build_ui() -> void:
	_frame = PanelContainer.new()
	_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	CAOrigUI.style_dialog_panel(_frame)
	add_child(_frame)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	_frame.add_child(vb)

	vb.add_child(CAOrigUI.make_dialog_header("BẠN BÈ, NHẮN MẬT, CHẶN CHAT & LOA THẾ GIỚI", Callable(self, "close_dialog")))

	_tabs = CACtrlTab.new(9710, Vector2.ZERO, Vector2(556.0, 30.0))
	_tabs.default_tab_size = Vector2(178.0, 28.0)
	vb.add_child(_tabs)

	_body = PanelContainer.new()
	_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(_body)
	vb.add_child(_body)

	# Tab 0: Friends & Whisper (CFriendSearchDlg / CNMChatDlg)
	var p_fr := VBoxContainer.new()
	p_fr.add_theme_constant_override("separation", 6)
	_body.add_child(p_fr)

	var f_row := HBoxContainer.new()
	f_row.add_theme_constant_override("separation", 6)
	p_fr.add_child(f_row)

	_edit_friend = CACtrlEdit.new(9711, 24, false)
	_edit_friend.placeholder_text = "Nhập tên nhân vật để tìm / kết bạn..."
	_edit_friend.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_edit_friend.custom_minimum_size = Vector2(0.0, 26.0)
	_edit_friend.apply_orig_style(false, 12)
	f_row.add_child(_edit_friend)

	var btn_add := CACtrlButton.new(CMD_ADD_FRIEND, Vector2.ZERO)
	btn_add.bind_sprite(null, [], Vector2.ZERO, "Kết bạn", Vector2(92.0, 26.0), "gold", false)
	btn_add.command_triggered.connect(_on_command)
	f_row.add_child(btn_add)

	_friend_list = CACtrlListCombo.new(9712, CACtrlListCombo.EListMode.MODE_LISTBOX, Vector2(536.0, 124.0))
	p_fr.add_child(_friend_list)

	var w_row := HBoxContainer.new()
	w_row.add_theme_constant_override("separation", 6)
	p_fr.add_child(w_row)

	_whisper_target = CACtrlEdit.new(9713, 24, false)
	_whisper_target.placeholder_text = "Người nhận..."
	_whisper_target.custom_minimum_size = Vector2(120.0, 26.0)
	_whisper_target.apply_orig_style(false, 12)
	w_row.add_child(_whisper_target)

	_whisper_msg = CACtrlEdit.new(9714, 96, false)
	_whisper_msg.placeholder_text = "Nội dung nhắn mật (/w)..."
	_whisper_msg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_whisper_msg.custom_minimum_size = Vector2(0.0, 26.0)
	_whisper_msg.apply_orig_style(false, 12)
	w_row.add_child(_whisper_msg)

	var btn_w := CACtrlButton.new(CMD_SEND_WHISPER, Vector2.ZERO)
	btn_w.bind_sprite(null, [], Vector2.ZERO, "Gửi mật", Vector2(88.0, 26.0), "blue", false)
	btn_w.command_triggered.connect(_on_command)
	w_row.add_child(btn_w)

	# Tab 1: Ignore & Deny Whisper (CChatIgnoreDlg / CDenyWhisperListDlg)
	var p_ig := VBoxContainer.new()
	p_ig.visible = false
	p_ig.add_theme_constant_override("separation", 6)
	_body.add_child(p_ig)

	_chk_deny_whisper = CACtrlToggle.new(9715, CACtrlToggle.EToggleMode.MODE_CHECKBOX, "Từ chối tất cả tin nhắn mật từ người lạ (CDenyWhisperPopupDlg)", false)
	_chk_deny_whisper.toggled_state.connect(func(v: bool) -> void: deny_all_whispers = v)
	p_ig.add_child(_chk_deny_whisper)

	var ig_row := HBoxContainer.new()
	ig_row.add_theme_constant_override("separation", 6)
	p_ig.add_child(ig_row)

	_edit_ignore = CACtrlEdit.new(9716, 24, false)
	_edit_ignore.placeholder_text = "Tên nhân vật muốn chặn chat..."
	_edit_ignore.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_edit_ignore.custom_minimum_size = Vector2(0.0, 26.0)
	_edit_ignore.apply_orig_style(false, 12)
	ig_row.add_child(_edit_ignore)

	var btn_blk := CACtrlButton.new(CMD_BLOCK_USER, Vector2.ZERO)
	btn_blk.bind_sprite(null, [], Vector2.ZERO, "Chặn", Vector2(84.0, 26.0), "red", false)
	btn_blk.command_triggered.connect(_on_command)
	ig_row.add_child(btn_blk)

	_ignore_list = CACtrlListCombo.new(9717, CACtrlListCombo.EListMode.MODE_LISTBOX, Vector2(536.0, 128.0))
	p_ig.add_child(_ignore_list)

	# Tab 2: Multi-line Speaker / Chat Balloon (CSpeakerMultiLineDlg / CGOChatBalloon)
	var p_sp := VBoxContainer.new()
	p_sp.visible = false
	p_sp.add_theme_constant_override("separation", 6)
	_body.add_child(p_sp)

	var sp_hb := HBoxContainer.new()
	sp_hb.add_theme_constant_override("separation", 8)
	p_sp.add_child(sp_hb)

	_speaker_img = CACtrlImage.new(9719, Vector2.ZERO, Vector2(44.0, 44.0))
	_speaker_img.custom_minimum_size = Vector2(44.0, 44.0)
	_speaker_img.fallback_fill = Color(1.0, 0.78, 0.22, 0.30)
	_speaker_img.fallback_border = Color(0.95, 0.62, 0.12, 0.75)
	sp_hb.add_child(_speaker_img)

	_balloon_preview = CACtrlLabel.new(9720, "Xem trước bóng chat (CGOChatBalloon): Sẵn sàng phát loa!")
	_balloon_preview.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_balloon_preview.apply_body_style(11, Color(0.14, 0.36, 0.72))
	sp_hb.add_child(_balloon_preview)

	_speaker_edit = CACtrlMultiEdit.new(9718, 160)
	_speaker_edit.custom_minimum_size = Vector2(536.0, 96.0)
	_speaker_edit.placeholder_text = "Nhập thông điệp phát Loa Thế Giới (CSpeakerMultiLineDlg)..."
	p_sp.add_child(_speaker_edit)

	var btn_sp := CACtrlButton.new(CMD_SEND_SPEAKER, Vector2.ZERO)
	btn_sp.bind_sprite(null, [], Vector2.ZERO, "PHÁT LOA THẾ GIỚI", Vector2(180.0, 30.0), "gold", false)
	btn_sp.command_triggered.connect(_on_command)
	p_sp.add_child(btn_sp)

	_tabs.add_tab("Bạn Bè & Nhắn Mật", null, [], p_fr)
	_tabs.add_tab("Chặn Chat", null, [], p_ig)
	_tabs.add_tab("Loa & Bóng Chat", null, [], p_sp)

	_status_lbl = CACtrlLabel.new(9721, "Quản lý danh sách bạn bè, nhắn mật và loa thế giới.")
	_status_lbl.apply_body_style(11, Color(1.0, 0.96, 0.78))
	vb.add_child(_status_lbl)

	var btn_close := CACtrlButton.new(CMD_CLOSE, Vector2.ZERO)
	btn_close.bind_sprite(null, [], Vector2.ZERO, "ĐÓNG", Vector2(110.0, 30.0), "blue", false)
	btn_close.command_triggered.connect(_on_command)
	vb.add_child(btn_close)


func _on_command(cid: int) -> void:
	match cid:
		CMD_CLOSE:
			close_dialog()
		CMD_ADD_FRIEND:
			var fn: String = _edit_friend.text.strip_edges() if _edit_friend != null else ""
			if fn.is_empty():
				return
			if ctx != null and not ctx.active_friends.has(fn):
				ctx.active_friends.append(fn)
			_edit_friend.text = ""
			refresh_lists()
			_set_status("Đã thêm '%s' vào danh sách bạn bè." % fn)
			friend_added.emit(fn)
		CMD_BLOCK_USER:
			var bn: String = _edit_ignore.text.strip_edges() if _edit_ignore != null else ""
			if bn.is_empty():
				return
			if not ignored_users.has(bn):
				ignored_users.append(bn)
			_edit_ignore.text = ""
			refresh_lists()
			_set_status("Đã chặn tin nhắn từ '%s'." % bn)
		CMD_SEND_WHISPER:
			var tgt: String = _whisper_target.text.strip_edges() if _whisper_target != null else ""
			var msg: String = _whisper_msg.text.strip_edges() if _whisper_msg != null else ""
			if tgt.is_empty() or msg.is_empty():
				_set_status("Vui lòng nhập đầy đủ người nhận và nội dung nhắn mật.")
				return
			_whisper_msg.text = ""
			_set_status("Đã gửi tin nhắn mật tới %s: %s" % [tgt, msg])
			whisper_sent.emit(tgt, msg)
		CMD_SEND_SPEAKER:
			var smsg: String = _speaker_edit.text.strip_edges() if _speaker_edit != null else ""
			if smsg.is_empty():
				return
			if _balloon_preview != null:
				_balloon_preview.text = "[Loa Thế Giới]: %s" % smsg
			_speaker_edit.text = ""
			_set_status("Đã phát Loa Thế Giới thành công!")
			speaker_broadcasted.emit(smsg)


func _set_status(msg: String) -> void:
	if _status_lbl != null:
		_status_lbl.text = msg
