# @orig_class: CSelectServerStage, CSelectServerDlg, CSelectServerMan, CChannelInfo, CChannelCache, CChannelEnterTimer, CCandyExitDlg
# @port_phase: P3_2_SERVER_COMMON
class_name SelectServerStageView
extends CAStageBaseView

# Authentic 800x600 Crazy Arcade Server & Channel Selection Screen mirroring CSelectServerStage.
# Built on CAStageBaseView (G3.0), CAImageLib (G1.1), CACtrlButton & CACtrlBarSlider (G2).

signal channel_entered(channel_def: Dictionary)
signal back_to_login_requested
signal open_option_requested
signal open_guide_requested
signal hidden_catch_requested

var channel_defs: Array[Dictionary] = [
	{"id": 1, "channel_id": 1, "type": StageEnums.EChannelType.CHANNEL_NOVICE, "sprite": "SelectServerStage/CH_ChBar_Novice", "variant": "green", "name": "Kênh Tân Thủ 01", "sub": "Dành cho người mới — Tốc độ chuẩn", "users": 28, "max_users": 200},
	{"id": 2, "channel_id": 2, "type": StageEnums.EChannelType.CHANNEL_FREE, "sprite": "SelectServerStage/CH_ChBar_Free", "variant": "blue", "name": "Kênh Tự Do 01 (Cổ Điển)", "sub": "PvP Cổ điển, Cướp Cờ, Zombie, Đội Trưởng", "users": 96, "max_users": 200},
	{"id": 3, "channel_id": 3, "type": StageEnums.EChannelType.CHANNEL_LADDER, "sprite": "SelectServerStage/CH_ChBar_Ladder", "variant": "gold", "name": "Kênh Đấu Hạng (Ladder)", "sub": "Thi đấu tính điểm xếp hạng mùa giải", "users": 42, "max_users": 200},
	{"id": 4, "channel_id": 4, "type": StageEnums.EChannelType.CHANNEL_SPECIAL, "sprite": "SelectServerStage/CH_ChBar_Special", "variant": "purple", "name": "Kênh Săn Boss / RPG Raid", "sub": "Săn Quái vật Mùa 1, Mùa 2, Đột kích RPG", "users": 64, "max_users": 200},
	{"id": 5, "channel_id": 5, "type": StageEnums.EChannelType.CHANNEL_EVENT, "sprite": "SelectServerStage/CH_ChBar_Event", "variant": "orange", "name": "Kênh Sự Kiện & Mạng LAN", "sub": "Tổ chức phòng chơi nội bộ UDP :27015", "users": 15, "max_users": 200},
]

var selected_idx: int = 0
var enter_cooldown_sec: float = 0.0
var _cards_box: VBoxContainer = null
var _status_lbl: Label = null
var _btn_opt: CACtrlButton = null
var _btn_guide: CACtrlButton = null
var _btn_enter: CACtrlButton = null
var _btn_back: CACtrlButton = null


func _init() -> void:
	super._init("SelectServerStage")
	_build_ui()


func refresh_assets() -> void:
	load_stage_background(CAUISkinRegistry.get_stage_backgrounds("server"))
	if img_lib != null:
		CAUISkinRegistry.bind_button(_btn_opt, img_lib, "server_option", "Cài đặt", Vector2(96.0, 34.0), "blue", false)
		CAUISkinRegistry.bind_button(_btn_guide, img_lib, "server_guide", "Hướng dẫn", Vector2(104.0, 34.0), "green", false)
		CAUISkinRegistry.bind_button(_btn_enter, img_lib, "server_enter", "VÀO KÊNH", Vector2(148.0, 34.0), "gold", false)
		CAUISkinRegistry.bind_button(_btn_back, img_lib, "server_exit", "ĐĂNG XUẤT", Vector2(118.0, 34.0), "red", false)
	_rebuild_channel_cards()


func _build_ui() -> void:
	var frame := PanelContainer.new()
	frame.position = Vector2(56.0, 26.0)
	frame.size = Vector2(688.0, 548.0)
	CAOrigUI.style_dialog_panel(frame)
	add_child(frame)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	frame.add_child(vb)

	vb.add_child(CAOrigUI.make_dialog_header("CHỌN MÁY CHỦ & KÊNH THI ĐẤU (CSelectServerStage)", Callable(self, "_on_back_pressed")))

	var mode_row := HBoxContainer.new()
	mode_row.add_theme_constant_override("separation", 8)
	vb.add_child(mode_row)

	var btn_ca := Button.new()
	btn_ca.text = "BOOM CỔ ĐIỂN (15 Chế độ đấu)"
	btn_ca.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_ca.custom_minimum_size = Vector2(0.0, 34.0)
	CAOrigUI.style_button(btn_ca, "blue")
	btn_ca.pressed.connect(_on_enter_pressed)
	mode_row.add_child(btn_ca)

	var btn_hc := Button.new()
	btn_hc.text = "TRUY TÌM ẨN SỐ (Hidden Catch)"
	btn_hc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_hc.custom_minimum_size = Vector2(0.0, 34.0)
	CAOrigUI.style_button(btn_hc, "purple")
	btn_hc.pressed.connect(func() -> void: hidden_catch_requested.emit())
	mode_row.add_child(btn_hc)

	var inner := PanelContainer.new()
	inner.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(inner)
	vb.add_child(inner)

	_cards_box = VBoxContainer.new()
	_cards_box.add_theme_constant_override("separation", 7)
	inner.add_child(_cards_box)

	_status_lbl = Label.new()
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CAOrigUI.style_label_body(_status_lbl, 12, Color(0.12, 0.34, 0.68))
	vb.add_child(_status_lbl)

	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_CENTER
	footer.add_theme_constant_override("separation", 10)
	vb.add_child(footer)

	_btn_opt = CACtrlButton.new(3201, Vector2.ZERO)
	_btn_opt.click_sound_wave = "Bt_c_Pop"
	_btn_opt.bind_sprite(null, [], Vector2.ZERO, "Cài đặt", Vector2(96.0, 34.0), "blue", false)
	_btn_opt.pressed.connect(func() -> void: open_option_requested.emit())
	footer.add_child(_btn_opt)

	_btn_guide = CACtrlButton.new(3202, Vector2.ZERO)
	_btn_guide.click_sound_wave = "Bt_c_Pop"
	_btn_guide.bind_sprite(null, [], Vector2.ZERO, "Hướng dẫn", Vector2(104.0, 34.0), "green", false)
	_btn_guide.pressed.connect(func() -> void: open_guide_requested.emit())
	footer.add_child(_btn_guide)

	_btn_enter = CACtrlButton.new(3203, Vector2.ZERO)
	_btn_enter.click_sound_wave = "Bt_c_Success"
	_btn_enter.bind_sprite(null, [], Vector2.ZERO, "VÀO KÊNH", Vector2(148.0, 34.0), "gold", false)
	_btn_enter.pressed.connect(_on_enter_pressed)
	footer.add_child(_btn_enter)

	_btn_back = CACtrlButton.new(3204, Vector2.ZERO)
	_btn_back.click_sound_wave = "Bt_c_Out"
	_btn_back.bind_sprite(null, [], Vector2.ZERO, "ĐĂNG XUẤT", Vector2(118.0, 34.0), "red", false)
	_btn_back.pressed.connect(_on_back_pressed)
	footer.add_child(_btn_back)

	_rebuild_channel_cards()


func _rebuild_channel_cards() -> void:
	if _cards_box == null:
		return
	for ch in _cards_box.get_children():
		ch.queue_free()

	for i in range(channel_defs.size()):
		var cd: Dictionary = channel_defs[i]
		var is_sel: bool = (i == selected_idx)
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", CAOrigUI.make_box(
			Color(0.90, 0.96, 1.0, 0.98) if is_sel else Color(0.97, 0.99, 1.0, 0.92),
			Color(1.0, 0.72, 0.12) if is_sel else Color(0.32, 0.62, 0.92),
			10, 3 if is_sel else 1, 10, 6, 2
		))
		_cards_box.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		card.add_child(row)

		var idx_cap: int = i
		var sel_btn := Button.new()
		sel_btn.text = ("★ " if is_sel else "") + str(cd.get("name", ""))
		sel_btn.custom_minimum_size = Vector2(210.0, 36.0)
		CAOrigUI.style_button(sel_btn, str(cd.get("variant", "blue")))
		sel_btn.pressed.connect(func() -> void:
			if selected_idx == idx_cap:
				_on_enter_pressed()
			else:
				selected_idx = idx_cap
				_rebuild_channel_cards()
		)
		row.add_child(sel_btn)

		var desc := Label.new()
		desc.text = str(cd.get("sub", ""))
		desc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		CAOrigUI.style_label_body(desc, 12, CAOrigUI.COL_TEXT_NAVY)
		row.add_child(desc)

		var load_vb := VBoxContainer.new()
		load_vb.custom_minimum_size = Vector2(118.0, 0.0)
		row.add_child(load_vb)

		var users: int = int(cd.get("users", 0))
		var max_u: int = maxi(1, int(cd.get("max_users", 200)))
		var u_lbl := Label.new()
		u_lbl.text = "%d / %d người" % [users, max_u]
		u_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		CAOrigUI.style_label_body(u_lbl, 11, Color(0.14, 0.36, 0.66))
		load_vb.add_child(u_lbl)

		var bar := CACtrlBarSlider.new(0, CACtrlBarSlider.EBarMode.MODE_PROGRESS, Vector2(114.0, 10.0))
		bar.max_value = float(max_u)
		bar.set_bar_value(float(users), false)
		load_vb.add_child(bar)

	if _status_lbl != null and selected_idx >= 0 and selected_idx < channel_defs.size():
		_status_lbl.text = "Đang chọn: %s" % str(channel_defs[selected_idx].get("name", ""))


func _on_enter_pressed() -> void:
	if enter_cooldown_sec > 0.0 or selected_idx < 0 or selected_idx >= channel_defs.size():
		return
	enter_cooldown_sec = 0.4
	channel_entered.emit(channel_defs[selected_idx])


func _on_back_pressed() -> void:
	back_to_login_requested.emit()


func _process(delta: float) -> void:
	if enter_cooldown_sec > 0.0:
		enter_cooldown_sec = maxf(0.0, enter_cooldown_sec - delta)
