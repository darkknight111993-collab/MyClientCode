# @orig_class: CTutorialDlg, CTutorialIntroDlg, CTutorialComponent, CTutorialPlayer, CPrepareStrategyTutorial, CNewUserGuideDlg, CNewUserGuideWelcomePopup, CNewUserGuideGuessPopup, CNewUserGuideQuestRewardPopup, CGOBeginnerGuide, CGOSquareNPCGuideBomber, CCAHeroGuideDlg, CLobbySquareGuideDlg, CHiddenCatchSingleModeGuideDlg, CStageClearGolemGuide, CItemEquipHelpMan, CCoupleHelper, CPetHelper, CCmdLobbyAskTutorial, CCmdLobbySquareAskTutorial
# @port_phase: P3_2_SERVER_COMMON
class_name GuideTutorialDlgView
extends CAUIPanel

# Interactive Beginner Guide, Mode Tips & Tutorial Viewer mirroring CTutorialDlg & CNewUserGuideDlg.

signal tutorial_completed
signal dialog_closed

const PAGES: Array[Dictionary] = [
	{
		"title": "1. Luật chơi Boom Online Cổ điển",
		"body": "Đặt bóng nước để phá gạch lấy vật phẩm tăng Tốc độ, Số bóng và Độ dài tia nước. Khi đối thủ bị kẹt trong bóng nước, chạm vào để hạ gục; nếu là đồng đội, chạm vào để giải cứu!",
		"sprite": "LobbySquare/GuideDlg_Img_Tip00",
	},
	{
		"title": "2. Vật phẩm hỗ trợ & Thú cưỡi",
		"body": "Sử dụng Kim châm để tự thoát bóng nước, Khiên để miễn nhiễm trong thời gian ngắn, Phi tiêu để phá bóng từ xa, và cưỡi Rùa/Cú/UFO để nhận thêm một lớp giáp bảo vệ.",
		"sprite": "LobbySquare/GuideDlg_Img_Tip01",
	},
	{
		"title": "3. Các chế độ đặc biệt (Boss / Zombie / Cướp Cờ / RPG)",
		"body": "Thử sức cùng bạn bè hoặc máy AI qua các chế độ Săn Boss Mùa 1 & Mùa 2, Đại dịch Zombie, Bảo vệ Đội trưởng, Đột kích RPG và Tìm điểm khác biệt (Hidden Catch).",
		"sprite": "LobbySquare/GuideDlg_Img_Tip02",
	},
	{
		"title": "4. Cửa hàng, Kho đồ & Quà Tân Thủ",
		"body": "Nhận Lucci sau mỗi trận đấu để mua trang phục, bóng nước mới, hiệu ứng nền và trang bị trong Kho đồ (MyRoom). Nhấn 'Hoàn tất' để đóng hướng dẫn!",
		"sprite": "LobbySquare/GuideDlg_Img_Tip03",
	},
]

var img_lib: CAImageLib = null
var current_page: int = 0
var _has_orig_bg: bool = false
var _frame: PanelContainer = null
var _inner: PanelContainer = null
var _tip_img: CACtrlImage = null
var _page_title: CACtrlLabel = null
var _page_body: CACtrlLabel = null
var _page_bar: CACtrlBarSlider = null
var _btn_prev: CACtrlButton = null
var _btn_next: CACtrlButton = null


func _init() -> void:
	super._init(3280, Vector2(165.0, 125.0), Vector2(470.0, 340.0))
	visible = false
	draw_fallback_frame = false
	_build_ui()


func bind_image_lib(p_img_lib: CAImageLib) -> void:
	img_lib = p_img_lib
	_has_orig_bg = false
	if img_lib != null:
		_has_orig_bg = apply_dialog_bg_skin(img_lib, "tutorial")
		if not _has_orig_bg:
			var bg: CAImageResource = img_lib.load_sprite_candidates([
				"Help/Help",
				"LobbySquare/GuideDlg_Img_BG",
			])
			if bg != null and bg.is_valid():
				set_bg_image(bg)
				_has_orig_bg = true
		CAUISkinRegistry.bind_tree_buttons(self, img_lib, {
			3281: "nav_prev",
			3282: "nav_next",
		})
	if _frame != null:
		if _has_orig_bg:
			_frame.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		else:
			CAOrigUI.style_dialog_panel(_frame)
	if _inner != null:
		if _has_orig_bg:
			_inner.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.95, 0.98, 1.0, 0.82), Color(0.56, 0.78, 0.96, 0.90), 8, 1, 8, 8, 0))
		else:
			CAOrigUI.style_inner_panel(_inner)
	_sync_page()


func open_dialog(start_page: int = 0) -> void:
	current_page = clampi(start_page, 0, PAGES.size() - 1)
	_sync_page()
	visible = true
	move_spring_to(Vector2(165.0, 125.0), Vector2(165.0, 96.0))


func close_dialog() -> void:
	visible = false
	dialog_closed.emit()


func _build_ui() -> void:
	_frame = PanelContainer.new()
	_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	CAOrigUI.style_dialog_panel(_frame)
	add_child(_frame)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	_frame.add_child(vb)

	vb.add_child(CAOrigUI.make_dialog_header("HƯỚNG DẪN TÂN THỦ (CTutorialDlg)", Callable(self, "close_dialog")))

	_inner = PanelContainer.new()
	_inner.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(_inner)
	vb.add_child(_inner)

	var ivb := VBoxContainer.new()
	ivb.add_theme_constant_override("separation", 8)
	_inner.add_child(ivb)

	var top_hb := HBoxContainer.new()
	top_hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	top_hb.add_theme_constant_override("separation", 10)
	ivb.add_child(top_hb)

	_tip_img = CACtrlImage.new(3283, Vector2.ZERO, Vector2(116.0, 116.0))
	_tip_img.custom_minimum_size = Vector2(116.0, 116.0)
	_tip_img.fallback_fill = Color(0.16, 0.42, 0.76, 0.25)
	_tip_img.fallback_border = Color(0.56, 0.80, 1.0, 0.75)
	top_hb.add_child(_tip_img)

	var txt_vb := VBoxContainer.new()
	txt_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	txt_vb.add_theme_constant_override("separation", 6)
	top_hb.add_child(txt_vb)

	_page_title = CACtrlLabel.new(3284, "")
	_page_title.apply_title_style(14, Color(0.10, 0.36, 0.78))
	txt_vb.add_child(_page_title)

	_page_body = CACtrlLabel.new(3285, "")
	_page_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_page_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_page_body.apply_body_style(12, CAOrigUI.COL_TEXT_NAVY)
	txt_vb.add_child(_page_body)

	_page_bar = CACtrlBarSlider.new(0, CACtrlBarSlider.EBarMode.MODE_PROGRESS, Vector2(420.0, 14.0))
	_page_bar.max_value = float(PAGES.size())
	ivb.add_child(_page_bar)

	var brow := HBoxContainer.new()
	brow.alignment = BoxContainer.ALIGNMENT_CENTER
	brow.add_theme_constant_override("separation", 12)
	vb.add_child(brow)

	_btn_prev = CACtrlButton.new(3281, Vector2.ZERO)
	_btn_prev.bind_sprite(null, [], Vector2.ZERO, "◀ TRƯỚC", Vector2(106.0, 32.0), "blue", false)
	_btn_prev.pressed.connect(func() -> void:
		current_page = maxi(0, current_page - 1)
		_sync_page()
	)
	brow.add_child(_btn_prev)

	_btn_next = CACtrlButton.new(3282, Vector2.ZERO)
	_btn_next.bind_sprite(null, [], Vector2.ZERO, "TIẾP THEO ▶", Vector2(126.0, 32.0), "gold", false)
	_btn_next.pressed.connect(func() -> void:
		if current_page + 1 < PAGES.size():
			current_page += 1
			_sync_page()
		else:
			tutorial_completed.emit()
			close_dialog()
	)
	brow.add_child(_btn_next)


func _sync_page() -> void:
	var p: Dictionary = PAGES[clampi(current_page, 0, PAGES.size() - 1)]
	_page_title.text = str(p.get("title", ""))
	_page_body.text = str(p.get("body", ""))
	_page_bar.set_bar_value(float(current_page + 1), false)
	_btn_prev.enable_btn(current_page > 0)
	_btn_next.text = "HOÀN TẤT" if current_page == PAGES.size() - 1 else "TIẾP THEO ▶"
	if _tip_img != null and img_lib != null:
		var sp: String = str(p.get("sprite", "LobbySquare/GuideDlg_Img_Tip00"))
		_tip_img.bind_sprite(img_lib, [sp, "Help/Help"], Vector2.ZERO, false, Vector2(116.0, 116.0), false)
