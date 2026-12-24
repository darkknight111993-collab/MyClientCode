# @orig_class: CGameStage::HordeEvent_ChallengeNextStage popup
# @c_ref: ca_part1.c:sub_7190C6 (L643881-643906): opens HordeEvent_ChallengeNextStage when stage_idx + 1 == 3 || 6;
#   choice 3 = accept (sends Packet 184 accept=1 & advances), choice 1 = decline (sends Packet 184 accept=0),
#   choice 2 = cancel/dismiss (does NOT send Packet 184).
class_name HordeChallengePopupView
extends Control

signal choice_selected(choice: int)

const CHOICE_DECLINE: int = 1
const CHOICE_CANCEL: int = 2
const CHOICE_ACCEPT: int = 3

var _panel: Panel = null
var _title_lbl: Label = null
var _body_lbl: Label = null
var _btn_accept: Button = null
var _btn_decline: Button = null
var _btn_cancel: Button = null


func _init() -> void:
	position = Vector2.ZERO
	size = Vector2(800.0, 600.0)
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP


func _ready() -> void:
	_build_ui()


func _build_ui() -> void:
	if _panel != null:
		return
	var dim := ColorRect.new()
	dim.position = Vector2.ZERO
	dim.size = Vector2(800.0, 600.0)
	dim.color = Color(0.0, 0.0, 0.0, 0.45)
	add_child(dim)

	_panel = Panel.new()
	_panel.position = Vector2(210.0, 200.0)
	_panel.size = Vector2(380.0, 168.0)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.09, 0.13, 0.24, 0.96)
	sb.border_color = Color(1.0, 0.78, 0.28, 1.0)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	_panel.add_theme_stylebox_override("panel", sb)
	add_child(_panel)

	_title_lbl = Label.new()
	_title_lbl.position = Vector2(16.0, 14.0)
	_title_lbl.size = Vector2(348.0, 26.0)
	_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_lbl.add_theme_font_size_override("font_size", 15)
	_title_lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.45, 1.0))
	_title_lbl.text = "Horde Challenge (HordeEvent_ChallengeNextStage)"
	_panel.add_child(_title_lbl)

	_body_lbl = Label.new()
	_body_lbl.position = Vector2(20.0, 48.0)
	_body_lbl.size = Vector2(340.0, 56.0)
	_body_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_body_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body_lbl.add_theme_font_size_override("font_size", 13)
	_body_lbl.add_theme_color_override("font_color", Color(0.95, 0.97, 1.0, 1.0))
	_panel.add_child(_body_lbl)

	_btn_accept = Button.new()
	_btn_accept.text = "Thử thách tiếp"
	_btn_accept.position = Vector2(24.0, 120.0)
	_btn_accept.size = Vector2(114.0, 30.0)
	_btn_accept.pressed.connect(func() -> void: _emit_choice(CHOICE_ACCEPT))
	_panel.add_child(_btn_accept)

	_btn_decline = Button.new()
	_btn_decline.text = "Dừng & Nhận thưởng"
	_btn_decline.position = Vector2(146.0, 120.0)
	_btn_decline.size = Vector2(132.0, 30.0)
	_btn_decline.pressed.connect(func() -> void: _emit_choice(CHOICE_DECLINE))
	_panel.add_child(_btn_decline)

	_btn_cancel = Button.new()
	_btn_cancel.text = "Đóng"
	_btn_cancel.position = Vector2(286.0, 120.0)
	_btn_cancel.size = Vector2(70.0, 30.0)
	_btn_cancel.pressed.connect(func() -> void: _emit_choice(CHOICE_CANCEL))
	_panel.add_child(_btn_cancel)


func _emit_choice(choice: int) -> void:
	visible = false
	choice_selected.emit(choice)


func open_challenge(stage_no: int, next_map_code: String = "") -> void:
	_build_ui()
	var next_suffix: String = " (%s)" % next_map_code if not next_map_code.is_empty() else ""
	_body_lbl.text = "Bạn đã vượt qua chặng %d!\nBạn có muốn tiếp tục thử thách chặng kế tiếp%s không?" % [stage_no, next_suffix]
	visible = true


func close_popup() -> void:
	visible = false
