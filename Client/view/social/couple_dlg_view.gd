# @orig_class: CCoupleWnd, CCoupleManager, CCoupleProposeDlg, CCoupleProposeMsgDlg, CCoupleNeedRingDlg, CCoupleRingNameDlg, CCoupleMatchPopup, CCoupleCongratulateDlg, CCoupleAnniversaryCongratulateDlg, CFreeCoupleReqDlg, CFreeCoupleResDlg, COneTimeCoupleDlg, COneTimeCoupleReqDlg, COneTimeCoupleResDlg, CCmdGlobalCheckCoupleMsg, CCmdStageShowFreeCoupleDialog
# @port_phase: P5_SOCIAL_MODES
class_name CoupleDlgView
extends CAUIPanel

# Authentic Crazy Arcade Couple / Marriage & Ring Window mirroring:
#   - CCoupleWnd / CCoupleManager / CCoupleMatchPopup
#   - CCoupleProposeDlg / CCoupleProposeMsgDlg / CCoupleNeedRingDlg / CCoupleRingNameDlg
#   - CFreeCoupleReqDlg / CFreeCoupleResDlg / COneTimeCoupleDlg / CCoupleAnniversaryCongratulateDlg

signal couple_proposed(partner_name: String, ring_name: String, message: String)
signal couple_broken
signal dialog_closed

const CMD_PROPOSE: int = 9751
const CMD_BREAKUP: int = 9752
const CMD_CLOSE: int = 9753

var ctx: AppContext = null
var img_lib: CAImageLib = null
var partner_name: String = ""
var ring_name: String = "Nhẫn Kim Cương Boom"
var couple_level: int = 1
var heart_points: int = 120
var _has_orig_bg: bool = false

var _frame: PanelContainer = null
var _inner: PanelContainer = null
var _ring_img: CACtrlImage = null
var _event_icon_img: CACtrlImage = null
var _self_slot_view: CAGameSlotView = null
var _partner_slot_view: CAGameSlotView = null
var _summary_lbl: CACtrlLabel = null
var _heart_bar: CACtrlBarSlider = null
var _edit_partner: CACtrlEdit = null
var _edit_ring: CACtrlEdit = null
var _edit_msg: CACtrlEdit = null
var _status_lbl: CACtrlLabel = null

var couple_wnd_sim: CoupleWnd = CoupleWnd.new()


func _init() -> void:
	super._init(9750, Vector2(150.0, 96.0), Vector2(500.0, 396.0))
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
			"Couple/CC_BackMyinfoCouple",
			"Couple/CC_BackUserinfoCouple",
		])
		if bg != null and bg.is_valid():
			set_bg_image(bg)
			_has_orig_bg = true
		CAUISkinRegistry.bind_tree_buttons(self, img_lib, {
			CMD_PROPOSE: "couple_propose",
			CMD_BREAKUP: "couple_breakup",
			CMD_CLOSE: "couple_close",
		})
		if _ring_img != null:
			_ring_img.bind_sprite(img_lib, ["Couple/CC_CoupleRing", "Couple/CC_DlgRing"], Vector2.ZERO, false, Vector2(48.0, 48.0), false)
		if _event_icon_img != null:
			_event_icon_img.bind_sprite(img_lib, ["fx/Item/ItemEventIcon", "Item/ItemEventIcon"], Vector2.ZERO, false, Vector2(24.0, 24.0), false)
	if ctx != null and ctx.couple_mgr != null and couple_wnd_sim != null:
		couple_wnd_sim.sync_from_manager(ctx.couple_mgr)
		if ctx.couple_mgr.is_coupled():
			partner_name = ctx.couple_mgr.partner_name
			heart_points = ctx.couple_mgr.love_points
			couple_level = maxi(1, couple_wnd_sim.couple_level)
	if _frame != null:
		if _has_orig_bg:
			_frame.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		else:
			CAOrigUI.style_dialog_panel(_frame)
	if _inner != null:
		if _has_orig_bg:
			_inner.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.95, 0.98, 1.0, 0.80), Color(0.56, 0.78, 0.96, 0.90), 8, 1, 8, 8, 0))
		else:
			CAOrigUI.style_inner_panel(_inner)
	_refresh_ui()


func open_couple() -> void:
	_refresh_ui()
	visible = true
	move_spring_to(Vector2(150.0, 96.0), Vector2(150.0, 68.0))


func close_dialog() -> void:
	visible = false
	dialog_closed.emit()


func _refresh_ui() -> void:
	var me: String = ctx.player_name if ctx != null and not ctx.player_name.is_empty() else "Player1"
	var coupled: bool = not partner_name.is_empty()
	if _event_icon_img != null:
		_event_icon_img.visible = coupled
	if _self_slot_view != null:
		var char_id: int = ctx.selected_character_id if ctx != null else 0
		var loadout: Dictionary = ctx.get_active_cosmetic_loadout() if ctx != null else {}
		var lv: int = ctx.user_dynamic_info.level if (ctx != null and ctx.user_dynamic_info != null) else 1
		_self_slot_view.bind_slot(img_lib, null, char_id, loadout, me, "myinfo", -1, lv)
		if _self_slot_view.get_sim_game_slot() != null:
			_self_slot_view.get_sim_game_slot().couple_ring_active = coupled
		if coupled:
			_self_slot_view.play_fanfare(1, 60, true)
		else:
			_self_slot_view.stop_fanfare()
	if _partner_slot_view != null:
		_partner_slot_view.visible = coupled
		if coupled:
			_partner_slot_view.bind_slot(img_lib, null, 1, {}, partner_name, "myinfo", -1, couple_level)
			var partner_gs: GameSlot = _partner_slot_view.get_sim_game_slot()
			if partner_gs != null:
				partner_gs.couple_ring_active = true
				partner_gs.trigger_auto_emotion(GameSlotAutoEmotion.EMO_HAPPY, 60)
			_partner_slot_view.play_fanfare(1, 60, true)
		else:
			_partner_slot_view.stop_fanfare()
	if _summary_lbl != null:
		if not coupled:
			_summary_lbl.text = "Nhân vật: %s — Hiện đang độc thân.\nNhập tên đối phương và tên nhẫn để cầu hôn ghép đôi (CCoupleProposeDlg)!" % me
		else:
			_summary_lbl.text = "Cặp đôi: %s ♥ %s\nNhẫn đôi: %s  |  Cấp Đôi: Lv.%d (%d Điểm Trái Tim)" % [
				me, partner_name, ring_name, couple_level, heart_points
			]
	if _heart_bar != null:
		_heart_bar.set_bar_value(clampf(float(heart_points % 500) / 5.0, 0.0, 100.0), false)


func _build_ui() -> void:
	_frame = PanelContainer.new()
	_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	CAOrigUI.style_dialog_panel(_frame)
	add_child(_frame)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	_frame.add_child(vb)

	vb.add_child(CAOrigUI.make_dialog_header("CẶP ĐÔI & NHẪN KẾT ĐÔI (CCoupleWnd)", Callable(self, "close_dialog")))

	_inner = PanelContainer.new()
	_inner.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(_inner)
	vb.add_child(_inner)

	var ivb := VBoxContainer.new()
	ivb.add_theme_constant_override("separation", 8)
	_inner.add_child(ivb)

	var sum_hb := HBoxContainer.new()
	sum_hb.add_theme_constant_override("separation", 8)
	ivb.add_child(sum_hb)

	_ring_img = CACtrlImage.new(9760, Vector2.ZERO, Vector2(48.0, 48.0))
	_ring_img.custom_minimum_size = Vector2(48.0, 48.0)
	_ring_img.fallback_fill = Color(0.96, 0.46, 0.68, 0.25)
	_ring_img.fallback_border = Color(0.92, 0.26, 0.54, 0.75)
	sum_hb.add_child(_ring_img)

	_event_icon_img = CACtrlImage.new(9766, Vector2.ZERO, Vector2(24.0, 24.0))
	_event_icon_img.visible = false
	sum_hb.add_child(_event_icon_img)

	_self_slot_view = CAGameSlotView.new("myinfo", true, "bottom")
	sum_hb.add_child(_self_slot_view)

	_partner_slot_view = CAGameSlotView.new("myinfo", true, "bottom")
	_partner_slot_view.visible = false
	sum_hb.add_child(_partner_slot_view)

	_summary_lbl = CACtrlLabel.new(9761, "")
	_summary_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_summary_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_summary_lbl.apply_body_style(12, Color(0.66, 0.14, 0.36))
	sum_hb.add_child(_summary_lbl)

	_heart_bar = CACtrlBarSlider.new(9754, CACtrlBarSlider.EBarMode.MODE_PROGRESS, Vector2(440.0, 16.0))
	_heart_bar.fill_color = Color(0.96, 0.34, 0.56, 0.98)
	_heart_bar.show_percent_text = true
	ivb.add_child(_heart_bar)

	_edit_partner = _add_row(ivb, "Tên người ấy:", 9755, "vd: test02", 9762)
	_edit_ring = _add_row(ivb, "Tên Nhẫn Đôi:", 9756, "Nhẫn Kim Cương Boom", 9763)
	_edit_msg = _add_row(ivb, "Lời cầu hôn:", 9757, "Cùng chơi Boom với mình nhé!", 9764)

	_status_lbl = CACtrlLabel.new(9765, "Ghép đôi nhận thêm +20% EXP & Lucci khi chơi chung phòng.")
	_status_lbl.apply_body_style(11, Color(0.14, 0.36, 0.68))
	ivb.add_child(_status_lbl)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 10)
	vb.add_child(btn_row)

	var btn_prop := CACtrlButton.new(CMD_PROPOSE, Vector2.ZERO)
	btn_prop.bind_sprite(null, [], Vector2.ZERO, "CẦU HÔN / GHÉP ĐÔI", Vector2(166.0, 32.0), "gold", false)
	btn_prop.command_triggered.connect(_on_command)
	btn_row.add_child(btn_prop)

	var btn_brk := CACtrlButton.new(CMD_BREAKUP, Vector2.ZERO)
	btn_brk.bind_sprite(null, [], Vector2.ZERO, "HỦY CẶP ĐÔI", Vector2(124.0, 32.0), "red", false)
	btn_brk.command_triggered.connect(_on_command)
	btn_row.add_child(btn_brk)

	var btn_close := CACtrlButton.new(CMD_CLOSE, Vector2.ZERO)
	btn_close.bind_sprite(null, [], Vector2.ZERO, "ĐÓNG", Vector2(96.0, 32.0), "blue", false)
	btn_close.command_triggered.connect(_on_command)
	btn_row.add_child(btn_close)


func _add_row(parent: VBoxContainer, lbl: String, cid: int, ph: String, lid: int) -> CACtrlEdit:
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 6)
	parent.add_child(hb)
	var l := CACtrlLabel.new(lid, lbl)
	l.custom_minimum_size = Vector2(104.0, 0.0)
	l.apply_body_style(12, CAOrigUI.COL_TEXT_NAVY)
	hb.add_child(l)
	var ed := CACtrlEdit.new(cid, 48, false)
	ed.placeholder_text = ph
	ed.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ed.custom_minimum_size = Vector2(0.0, 26.0)
	ed.apply_orig_style(false, 12)
	hb.add_child(ed)
	return ed


func _on_command(cid: int) -> void:
	if cid == CMD_CLOSE:
		close_dialog()
	elif cid == CMD_PROPOSE:
		var pn: String = _edit_partner.text.strip_edges() if _edit_partner != null else ""
		var rn: String = _edit_ring.text.strip_edges() if _edit_ring != null else ""
		var msg: String = _edit_msg.text.strip_edges() if _edit_msg != null else ""
		if pn.is_empty():
			if _status_lbl != null:
				_status_lbl.text = "Vui lòng nhập tên nhân vật để cầu hôn."
			return
		partner_name = pn
		ring_name = rn if not rn.is_empty() else "Nhẫn Kim Cương Boom"
		couple_level = maxi(1, couple_level)
		heart_points += 100
		if ctx != null and ctx.couple_mgr != null:
			ctx.couple_mgr.partner_name = partner_name
			ctx.couple_mgr.love_points = heart_points
			if couple_wnd_sim != null:
				couple_wnd_sim.sync_from_manager(ctx.couple_mgr)
		_refresh_ui()
		if _status_lbl != null:
			_status_lbl.text = "Chúc mừng! Đã ghép đôi thành công với %s!" % partner_name
		couple_proposed.emit(partner_name, ring_name, msg)
	elif cid == CMD_BREAKUP:
		partner_name = ""
		if ctx != null and ctx.couple_mgr != null:
			ctx.couple_mgr.partner_name = ""
			ctx.couple_mgr.love_points = 0
			if couple_wnd_sim != null:
				couple_wnd_sim.sync_from_manager(ctx.couple_mgr)
		_refresh_ui()
		if _status_lbl != null:
			_status_lbl.text = "Đã hủy trạng thái cặp đôi."
		couple_broken.emit()
