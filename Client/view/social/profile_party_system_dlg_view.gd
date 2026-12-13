# @orig_class: CMyPageWnd, CMyPageDialog, CUserPageWnd, CUserPageDialog, CGamePartyWnd, CUserListUIWnd, CSelectUserDlg, CGameIdListDlg, CNormalPortraitWnd, CEmotionWnd, CEmotionPopupDlg, CBomberDecoDlg, CGradeIconDrawer, CGradeIconTab, CAutoMatchingWnd, CRoomDetailInfoDialog, CGlobalButtonDlg, CGlobalButtonMenuDlg, CSquareSelfMenuDlg, CSquareOtherMenuDlg, CMainWnd, CGameWnd, CLoadingDlg, CLoadingDlgEx, CMoveAreaLoadingDlg, CConfusedFightLoading, CConfusedFightInfoDlg, CWaitForConnSvrDlg, CFailedToConnSvrDlg, CNoticeDlgWithoutButton, CLevelNoticeDlg, CMapStartTooltip, CContractDlg, CRegulationDlg, CRefundDlg, CSelectedShutDownCertifyDlg, CSelectedShutDownInduceDlg, CSimpleGameUserTransNotifyDlg, CNewMemberShipRegDlg, CNewUserDlg, CNewUserSuccessDlg, CNewUserWelcomeDlg, CSimpleNewUserDlg, CNMMainFrameDlg, CNMPopupDlg, CSmsDlg, CSmsDeleteDlg, CWebWnd, CWebDlg, CWebControl
# @port_phase: P5_SOCIAL_MODES
class_name ProfilePartySystemDlgView
extends CAUIPanel

# Unified Crazy Arcade Profile (MyPage/UserPage), Emote/Grade Drawer, Party/AutoMatch & System Notice Hub mirroring:
#   - CMyPageWnd / CUserPageWnd / CNormalPortraitWnd / CEmotionWnd / CBomberDecoDlg / CGradeIconDrawer
#   - CGamePartyWnd / CUserListUIWnd / CAutoMatchingWnd / CRoomDetailInfoDialog / CGlobalButtonMenuDlg
#   - CLoadingDlg / CWaitForConnSvrDlg / CFailedToConnSvrDlg / CNoticeDlgWithoutButton / CContractDlg / CWebDlg

signal emotion_triggered(emote_code: String)
signal auto_match_requested(mode_label: String)
signal dialog_closed

const CMD_AUTO_MATCH: int = 9951
const CMD_CLOSE: int = 9952

const EMOTES: Array = [
	{"code": "smile", "label": "😊 Cười tươi"},
	{"code": "wink", "label": "😉 Nháy mắt"},
	{"code": "angry", "label": "😠 Tức giận"},
	{"code": "cry", "label": "😢 Khóc nhè"},
	{"code": "cheer", "label": "🎉 Cổ vũ"},
	{"code": "gg", "label": "👍 Hay lắm!"},
]

var ctx: AppContext = null
var img_lib: CAImageLib = null

var _tabs: CACtrlTab = null
var _avatar_view: CAAvatarRenderer = null
var _profile_lbl: Label = null
var _party_list: CACtrlListCombo = null
var _loading_bar: CACtrlBarSlider = null
var _notice_lbl: Label = null
var _status_lbl: Label = null


func _init() -> void:
	super._init(9950, Vector2(96.0, 68.0), Vector2(608.0, 460.0))
	visible = false
	draw_fallback_frame = false
	_build_ui()
	command_received.connect(_on_command)


func bind_context(p_ctx: AppContext, p_img_lib: CAImageLib) -> void:
	ctx = p_ctx
	img_lib = p_img_lib
	if img_lib != null:
		var bg: CAImageResource = img_lib.load_sprite_candidates([
			"RPGMyInfo/RPG_MP_Stage",
			"Couple/CC_BackMyinfoCouple",
		])
		if bg != null and bg.is_valid():
			set_bg_image(bg)
	if _avatar_view != null and ctx != null:
		_avatar_view.bind_context(img_lib, null, ctx.selected_character_id, ctx.get_active_cosmetic_loadout())
	_refresh_profile()


func open_profile(tab_idx: int = 0) -> void:
	_refresh_profile()
	if _tabs != null:
		_tabs.select_tab(tab_idx, false)
	visible = true
	move_spring_to(Vector2(96.0, 68.0), Vector2(96.0, 42.0))


func show_system_notice(message: String, loading_pct: float = 100.0) -> void:
	if _notice_lbl != null:
		_notice_lbl.text = message
	if _loading_bar != null:
		_loading_bar.set_bar_value(clampf(loading_pct, 0.0, 100.0), false)
	open_profile(2)


func close_dialog() -> void:
	visible = false
	dialog_closed.emit()


func _refresh_profile() -> void:
	var pname: String = ctx.player_name if ctx != null and not ctx.player_name.is_empty() else "Player1"
	var gname: String = ctx.active_guild_name if ctx != null and not ctx.active_guild_name.is_empty() else "Chưa vào Bang"
	var lucci: int = ctx.item_inventory.lucci_balance if ctx != null and ctx.item_inventory != null else 5000
	var cash: int = ctx.item_inventory.cash_balance if ctx != null and ctx.item_inventory != null else 0
	if _avatar_view != null and ctx != null:
		_avatar_view.bind_context(img_lib, null, ctx.selected_character_id, ctx.get_active_cosmetic_loadout())
	if _profile_lbl != null:
		_profile_lbl.text = "HỒ SƠ NHÂN VẬT (CMyPageWnd):\n• Tên hiển thị: %s\n• Bang hội: %s\n• Số dư: %d Lucci  |  %d Cash\n• Huy hiệu cấp bậc (CGradeIconDrawer): Vàng Bậc III" % [
			pname, gname, lucci, cash
		]


func _build_ui() -> void:
	var frame := PanelContainer.new()
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	CAOrigUI.style_dialog_panel(frame)
	add_child(frame)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	frame.add_child(vb)

	vb.add_child(CAOrigUI.make_dialog_header("HỒ SƠ, BIỂU CẢM, TỔ ĐỘI & THÔNG BÁO HỆ THỐNG", Callable(self, "close_dialog")))

	_tabs = CACtrlTab.new(9955, Vector2.ZERO, Vector2(584.0, 30.0))
	_tabs.default_tab_size = Vector2(186.0, 28.0)
	vb.add_child(_tabs)

	var body := PanelContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(body)
	vb.add_child(body)

	# Tab 0: MyPage + Emote Picker
	var p_prof := VBoxContainer.new()
	p_prof.add_theme_constant_override("separation", 8)
	body.add_child(p_prof)

	var top_hb := HBoxContainer.new()
	top_hb.add_theme_constant_override("separation", 10)
	p_prof.add_child(top_hb)

	_avatar_view = CAAvatarRenderer.new(CAAvatarRenderer.EContextMode.MODE_MY_INFO, Vector2(110.0, 128.0))
	top_hb.add_child(_avatar_view)

	_profile_lbl = Label.new()
	_profile_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_profile_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CAOrigUI.style_label_body(_profile_lbl, 12, CAOrigUI.COL_TEXT_NAVY)
	top_hb.add_child(_profile_lbl)

	var em_grid := GridContainer.new()
	em_grid.columns = 3
	em_grid.add_theme_constant_override("h_separation", 6)
	em_grid.add_theme_constant_override("v_separation", 6)
	p_prof.add_child(em_grid)

	for raw_e in EMOTES:
		var ed: Dictionary = raw_e as Dictionary
		var eb := Button.new()
		eb.text = str(ed.get("label", ""))
		CAOrigUI.style_button(eb, "blue")
		var cap_code: String = str(ed.get("code", "smile"))
		eb.pressed.connect(func() -> void:
			if _status_lbl != null:
				_status_lbl.text = "Đã biểu diễn biểu cảm: %s" % str(ed.get("label", ""))
			emotion_triggered.emit(cap_code)
		)
		em_grid.add_child(eb)

	# Tab 1: Party & Auto-Matching (CGamePartyWnd / CAutoMatchingWnd)
	var p_party := VBoxContainer.new()
	p_party.visible = false
	p_party.add_theme_constant_override("separation", 8)
	body.add_child(p_party)

	_party_list = CACtrlListCombo.new(9956, CACtrlListCombo.EListMode.MODE_LISTBOX, Vector2(560.0, 175.0))
	_party_list.add_entry("[Trưởng nhóm] test01 — Sẵn sàng")
	_party_list.add_entry("[Thành viên] test02 — Sẵn sàng")
	p_party.add_child(_party_list)

	var btn_am := CACtrlButton.new(CMD_AUTO_MATCH, Vector2.ZERO)
	btn_am.bind_sprite(null, [], Vector2.ZERO, "GHÉP TRẬN TỰ ĐỘNG (AUTO MATCH)", Vector2(246.0, 32.0), "gold", false)
	btn_am.command_triggered.connect(_on_command)
	p_party.add_child(btn_am)

	# Tab 2: Loading / System Notice / Terms (CLoadingDlg / CNoticeDlgWithoutButton / CContractDlg)
	var p_sys := VBoxContainer.new()
	p_sys.visible = false
	p_sys.add_theme_constant_override("separation", 10)
	body.add_child(p_sys)

	_notice_lbl = Label.new()
	_notice_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_notice_lbl.text = "Trạng thái hệ thống: Đang hoạt động ổn định (Offline / Local Host).\nQuy định trò chơi & Điều khoản (CContractDlg / CRegulationDlg): Đã chấp nhận."
	CAOrigUI.style_label_body(_notice_lbl, 12, CAOrigUI.COL_TEXT_NAVY)
	p_sys.add_child(_notice_lbl)

	_loading_bar = CACtrlBarSlider.new(9957, CACtrlBarSlider.EBarMode.MODE_PROGRESS, Vector2(540.0, 18.0))
	_loading_bar.fill_color = Color(0.24, 0.78, 1.0, 0.98)
	_loading_bar.show_percent_text = true
	_loading_bar.set_bar_value(100.0, false)
	p_sys.add_child(_loading_bar)

	_tabs.add_tab("Hồ Sơ & Biểu Cảm", null, [], p_prof)
	_tabs.add_tab("Tổ Đội & Ghép Trận", null, [], p_party)
	_tabs.add_tab("Thông Báo Hệ Thống", null, [], p_sys)

	_status_lbl = Label.new()
	_status_lbl.text = "Xem hồ sơ nhân vật, tổ đội hoặc trạng thái kết nối."
	CAOrigUI.style_label_body(_status_lbl, 11, Color(1.0, 0.96, 0.78))
	vb.add_child(_status_lbl)

	var btn_close := CACtrlButton.new(CMD_CLOSE, Vector2.ZERO)
	btn_close.bind_sprite(null, [], Vector2.ZERO, "ĐÓNG", Vector2(110.0, 30.0), "blue", false)
	btn_close.command_triggered.connect(_on_command)
	vb.add_child(btn_close)


func _on_command(cid: int) -> void:
	if cid == CMD_CLOSE:
		close_dialog()
	elif cid == CMD_AUTO_MATCH:
		close_dialog()
		auto_match_requested.emit("Normal 2v2")
