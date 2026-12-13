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
	},
	{
		"title": "2. Vật phẩm hỗ trợ & Thú cưỡi",
		"body": "Sử dụng Kim châm để tự thoát bóng nước, Khiên để miễn nhiễm trong thời gian ngắn, Phi tiêu để phá bóng từ xa, và cưỡi Rùa/Cú/UFO để nhận thêm một lớp giáp bảo vệ.",
	},
	{
		"title": "3. Các chế độ đặc biệt (Boss / Zombie / Cướp Cờ / RPG)",
		"body": "Thử sức cùng bạn bè hoặc máy AI qua các chế độ Săn Boss Mùa 1 & Mùa 2, Đại dịch Zombie, Bảo vệ Đội trưởng, Đột kích RPG và Tìm điểm khác biệt (Hidden Catch).",
	},
	{
		"title": "4. Cửa hàng, Kho đồ & Quà Tân Thủ",
		"body": "Nhận Lucci sau mỗi trận đấu để mua trang phục, bóng nước mới, hiệu ứng nền và trang bị trong Kho đồ (MyRoom). Nhấn 'Hoàn tất' để đóng hướng dẫn!",
	},
]

var current_page: int = 0
var _page_title: Label = null
var _page_body: Label = null
var _page_bar: CACtrlBarSlider = null
var _btn_prev: CACtrlButton = null
var _btn_next: CACtrlButton = null


func _init() -> void:
	super._init(3280, Vector2(165.0, 125.0), Vector2(470.0, 340.0))
	visible = false
	draw_fallback_frame = false
	_build_ui()


func bind_image_lib(p_img_lib: CAImageLib) -> void:
	if p_img_lib == null:
		return
	var bg: CAImageResource = p_img_lib.load_sprite_candidates([
		"Help/Help",
		"LobbySquare/GuideDlg_Img_BG",
	])
	if bg != null and bg.is_valid():
		set_bg_image(bg)
	CAUISkinRegistry.bind_tree_buttons(self, p_img_lib, {
		3281: "nav_prev",
		3282: "nav_next",
	})


func open_dialog(start_page: int = 0) -> void:
	current_page = clampi(start_page, 0, PAGES.size() - 1)
	_sync_page()
	visible = true
	move_spring_to(Vector2(165.0, 125.0), Vector2(165.0, 96.0))


func close_dialog() -> void:
	visible = false
	dialog_closed.emit()


func _build_ui() -> void:
	var frame := PanelContainer.new()
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	CAOrigUI.style_dialog_panel(frame)
	add_child(frame)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	frame.add_child(vb)

	vb.add_child(CAOrigUI.make_dialog_header("HƯỚNG DẪN TÂN THỦ (CTutorialDlg)", Callable(self, "close_dialog")))

	var inner := PanelContainer.new()
	inner.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(inner)
	vb.add_child(inner)

	var ivb := VBoxContainer.new()
	ivb.add_theme_constant_override("separation", 10)
	inner.add_child(ivb)

	_page_title = Label.new()
	CAOrigUI.style_label_title(_page_title, 15, Color(0.10, 0.36, 0.78))
	ivb.add_child(_page_title)

	_page_body = Label.new()
	_page_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_page_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_label_body(_page_body, 13, CAOrigUI.COL_TEXT_NAVY)
	ivb.add_child(_page_body)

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
