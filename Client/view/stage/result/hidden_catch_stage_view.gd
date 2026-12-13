# @orig_class: CHiddenCatchGameStage, CHiddenCatchGameContext, CHiddenCatchExternContext, CHiddenCatchImgLib, CHiddenCatchPlayMap, CHiddenCatchStrategy, CHiddenCatchNormalComponent, CHiddenCatchSingleComponent, CHiddenCatchCompetitionComponent, CHiddenCatchSingleMapView, CHiddenCatchStageStartDlg, CHiddenCatchStartButtonView, CHiddenCatchTimeLineUI, CHiddenCatchCoinContinue, CHiddenCatchChangeThemePopup, CHiddenCatchSelectAutoJoinTypeDlg, CCreateHiddenCatchDlg, CGOHiddenCatchStageChangeEffect, HiddenCatchSingleModeTheme, CHiddenCatchSingleModeTheme1, CHiddenCatchSingleModeTheme2, CHiddenCatchSingleModeTheme3, CHiddenCatchSingleModeTheme4
# @port_phase: P3_5_RESULT_MODES
class_name HiddenCatchStageView
extends CAStageBaseView

# Authentic Crazy Arcade Hidden Catch (Tìm Điểm Khác Nhau) Stage View mirroring:
#   - CHiddenCatchGameStage + CHiddenCatchGameContext / CHiddenCatchImgLib / CHiddenCatchPlayMap
#   - Normal / Single / Competition components & SingleModeTheme 1..4
#   - CHiddenCatchTimeLineUI (countdown gauge), CHiddenCatchCoinContinue, CHiddenCatchChangeThemePopup

signal spot_found(spot_index: int, remaining_spots: int)
signal stage_cleared(theme_id: int, score: int)
signal stage_failed(theme_id: int)
signal exit_hidden_catch

const CMD_START: int = 8601
const CMD_HINT: int = 8602
const CMD_THEME: int = 8603
const CMD_COIN_CONTINUE: int = 8604
const CMD_EXIT: int = 8605

const THEME_TITLES: Array = [
	"Chủ đề 1: Làng Khò Khò (Theme 1)",
	"Chủ đề 2: Công Viên Nước (Theme 2)",
	"Chủ đề 3: Đảo Hải Tặc (Theme 3)",
	"Chủ đề 4: Vương Quốc Tuyết (Theme 4)",
]

var mode_name: String = "Single"
var active_theme_id: int = 1
var score: int = 0
var remaining_time: float = 60.0
var max_time: float = 60.0
var is_playing: bool = false
var coins_left: int = 3

var _spots: Array[Dictionary] = [] # {pos: Vector2, radius: float, found: bool}
var _timeline_bar: CACtrlBarSlider = null
var _header_lbl: Label = null
var _score_lbl: Label = null
var _status_lbl: Label = null
var _left_board: Control = null
var _right_board: Control = null
var _btn_start: CACtrlButton = null
var _btn_hint: CACtrlButton = null
var _btn_theme: CACtrlButton = null
var _btn_continue: CACtrlButton = null
var _btn_exit: CACtrlButton = null


func _init() -> void:
	super._init("HiddenCatch")
	_build_ui()
	command_received.connect(_on_command)
	_generate_theme_spots(1)


func bind_context(p_ctx: AppContext, p_img_lib: CAImageLib, p_win_man: CAWindowManagerView = null) -> void:
	bind_stage_services(p_ctx, p_img_lib, p_win_man)
	load_stage_background([
		"HiddenCatch/HC_Bg",
		"Prepare_HC/CAStageHiddenCatch",
	])
	if img_lib != null:
		CAUISkinRegistry.bind_tree_buttons(self, img_lib, {
			CMD_START: "hc_start",
			CMD_HINT: "common_help",
			CMD_THEME: "hc_map",
			CMD_COIN_CONTINUE: "common_ok",
			CMD_EXIT: "hc_close",
		})


func start_stage(theme_id: int = 1, p_mode: String = "Single") -> void:
	active_theme_id = clampi(theme_id, 1, 4)
	mode_name = p_mode
	remaining_time = max_time
	is_playing = true
	_generate_theme_spots(active_theme_id)
	_refresh_header()
	if _btn_continue != null:
		_btn_continue.visible = false
	if _status_lbl != null:
		_status_lbl.text = "Tìm đủ 5 điểm khác nhau giữa khung hình trái và phải!"


func _generate_theme_spots(theme_id: int) -> void:
	_spots.clear()
	var base_offsets: Array = [
		Vector2(62.0, 58.0),
		Vector2(180.0, 96.0),
		Vector2(290.0, 74.0),
		Vector2(118.0, 214.0),
		Vector2(256.0, 248.0),
	]
	for i in range(base_offsets.size()):
		var p: Vector2 = (base_offsets[i] as Vector2) + Vector2(float((theme_id - 1) * 14 % 40), float((theme_id - 1) * 10 % 30))
		_spots.append({"pos": p, "radius": 22.0, "found": false})
	_redraw_boards()


func _process(delta: float) -> void:
	if not is_playing:
		return
	remaining_time = maxf(0.0, remaining_time - delta)
	if _timeline_bar != null:
		_timeline_bar.set_bar_value((remaining_time / maxf(1.0, max_time)) * 100.0, false)
	if remaining_time <= 0.0:
		is_playing = false
		if _btn_continue != null:
			_btn_continue.visible = coins_left > 0
		if _status_lbl != null:
			_status_lbl.text = "Hết giờ! Dùng Coin Continue (+20s) hoặc thử lại."
		stage_failed.emit(active_theme_id)


func _on_board_click(local_pos: Vector2) -> void:
	if not is_playing:
		return
	var hit: bool = false
	var remaining: int = 0
	for i in range(_spots.size()):
		var sp: Dictionary = _spots[i]
		var found: bool = bool(sp.get("found", false))
		if not found:
			var p: Vector2 = sp.get("pos", Vector2.ZERO) as Vector2
			var rad: float = float(sp.get("radius", 22.0))
			if p.distance_to(local_pos) <= rad:
				sp["found"] = true
				hit = true
				score += 200
				spot_found.emit(i, _count_remaining_spots())
				break
	remaining = _count_remaining_spots()
	if not hit:
		remaining_time = maxf(0.0, remaining_time - 3.0)
		if _status_lbl != null:
			_status_lbl.text = "Chọn sai! Bị trừ 3 giây."
	else:
		if _status_lbl != null:
			_status_lbl.text = "Chính xác! Còn %d điểm khác nhau." % remaining
	_refresh_header()
	_redraw_boards()
	if remaining == 0:
		is_playing = false
		score += int(remaining_time * 10.0)
		_refresh_header()
		if _status_lbl != null:
			_status_lbl.text = "HOÀN THÀNH CHỦ ĐỀ %d! Tổng điểm: %d" % [active_theme_id, score]
		stage_cleared.emit(active_theme_id, score)


func _count_remaining_spots() -> int:
	var c: int = 0
	for sp: Dictionary in _spots:
		if not bool(sp.get("found", false)):
			c += 1
	return c


func _use_hint() -> void:
	if not is_playing:
		return
	for i in range(_spots.size()):
		var sp: Dictionary = _spots[i]
		if not bool(sp.get("found", false)):
			sp["found"] = true
			score += 50
			_refresh_header()
			_redraw_boards()
			if _count_remaining_spots() == 0:
				is_playing = false
				stage_cleared.emit(active_theme_id, score)
			return


func _refresh_header() -> void:
	var title: String = str(THEME_TITLES[clampi(active_theme_id - 1, 0, THEME_TITLES.size() - 1)])
	if _header_lbl != null:
		_header_lbl.text = "HIDDEN CATCH (%s) — %s" % [mode_name, title]
	if _score_lbl != null:
		_score_lbl.text = "Điểm: %d  |  Còn lại: %d/5  |  Coin: %d" % [score, _count_remaining_spots(), coins_left]


func _redraw_boards() -> void:
	if _left_board != null:
		_left_board.queue_redraw()
	if _right_board != null:
		_right_board.queue_redraw()


func _build_ui() -> void:
	var top_panel := PanelContainer.new()
	top_panel.position = Vector2(16.0, 12.0)
	top_panel.size = Vector2(768.0, 62.0)
	CAOrigUI.style_dialog_panel(top_panel)
	add_child(top_panel)

	var tvb := VBoxContainer.new()
	tvb.add_theme_constant_override("separation", 4)
	top_panel.add_child(tvb)

	var thb := HBoxContainer.new()
	tvb.add_child(thb)

	_header_lbl = Label.new()
	_header_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_label_title(_header_lbl, 14, Color(1.0, 0.94, 0.42))
	thb.add_child(_header_lbl)

	_score_lbl = Label.new()
	CAOrigUI.style_label_body(_score_lbl, 12, Color(0.90, 0.98, 1.0))
	thb.add_child(_score_lbl)

	_timeline_bar = CACtrlBarSlider.new(8610, CACtrlBarSlider.EBarMode.MODE_PROGRESS, Vector2(740.0, 14.0))
	_timeline_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_timeline_bar.fill_color = Color(0.28, 0.88, 0.44, 0.98)
	_timeline_bar.show_percent_text = true
	_timeline_bar.set_bar_value(100.0, false)
	tvb.add_child(_timeline_bar)

	# Dual comparison playboards (CHiddenCatchPlayMap / CHiddenCatchSingleMapView)
	var board_row := HBoxContainer.new()
	board_row.position = Vector2(20.0, 88.0)
	board_row.size = Vector2(760.0, 392.0)
	board_row.add_theme_constant_override("separation", 16)
	add_child(board_row)

	_left_board = _make_board(false)
	board_row.add_child(_left_board)

	_right_board = _make_board(true)
	board_row.add_child(_right_board)

	# Bottom status + controls
	var bot_panel := PanelContainer.new()
	bot_panel.position = Vector2(16.0, 492.0)
	bot_panel.size = Vector2(768.0, 94.0)
	CAOrigUI.style_dialog_panel(bot_panel)
	add_child(bot_panel)

	var bvb := VBoxContainer.new()
	bvb.add_theme_constant_override("separation", 6)
	bot_panel.add_child(bvb)

	_status_lbl = Label.new()
	_status_lbl.text = "Nhấn BẮT ĐẦU để chơi Hidden Catch."
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CAOrigUI.style_label_body(_status_lbl, 12, Color(1.0, 0.96, 0.78))
	bvb.add_child(_status_lbl)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 10)
	bvb.add_child(btn_row)

	_btn_start = CACtrlButton.new(CMD_START, Vector2.ZERO)
	_btn_start.bind_sprite(null, [], Vector2.ZERO, "BẮT ĐẦU", Vector2(116.0, 32.0), "gold", false)
	_btn_start.command_triggered.connect(_on_command)
	btn_row.add_child(_btn_start)

	_btn_hint = CACtrlButton.new(CMD_HINT, Vector2.ZERO)
	_btn_hint.bind_sprite(null, [], Vector2.ZERO, "GỢI Ý", Vector2(96.0, 32.0), "green", false)
	_btn_hint.command_triggered.connect(_on_command)
	btn_row.add_child(_btn_hint)

	_btn_theme = CACtrlButton.new(CMD_THEME, Vector2.ZERO)
	_btn_theme.bind_sprite(null, [], Vector2.ZERO, "ĐỔI CHỦ ĐỀ", Vector2(124.0, 32.0), "blue", false)
	_btn_theme.command_triggered.connect(_on_command)
	btn_row.add_child(_btn_theme)

	_btn_continue = CACtrlButton.new(CMD_COIN_CONTINUE, Vector2.ZERO)
	_btn_continue.bind_sprite(null, [], Vector2.ZERO, "TIẾP TỤC (+20s)", Vector2(138.0, 32.0), "gold", false)
	_btn_continue.visible = false
	_btn_continue.command_triggered.connect(_on_command)
	btn_row.add_child(_btn_continue)

	_btn_exit = CACtrlButton.new(CMD_EXIT, Vector2.ZERO)
	_btn_exit.bind_sprite(null, [], Vector2.ZERO, "THOÁT", Vector2(96.0, 32.0), "red", false)
	_btn_exit.command_triggered.connect(_on_command)
	btn_row.add_child(_btn_exit)

	_refresh_header()


func _make_board(is_right: bool) -> Control:
	var c := Control.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	c.mouse_default_cursor_shape = Control.CURSOR_CROSS
	c.draw.connect(func() -> void: _draw_board(c, is_right))
	c.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton:
			var mb: InputEventMouseButton = ev as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
				_on_board_click(mb.position)
	)
	return c


func _draw_board(board: Control, is_right: bool) -> void:
	var r := Rect2(Vector2.ZERO, board.size)
	var base_col := Color(0.16, 0.42, 0.68, 0.96) if active_theme_id % 2 == 1 else Color(0.20, 0.48, 0.36, 0.96)
	board.draw_rect(r, base_col, true)
	board.draw_rect(r, Color(1.0, 0.88, 0.32), false, 2.5)
	for sp: Dictionary in _spots:
		var p: Vector2 = sp.get("pos", Vector2.ZERO) as Vector2
		var found: bool = bool(sp.get("found", false))
		# Draw subtle visual diff marker on right panel
		if is_right:
			board.draw_circle(p, 8.0, Color(1.0, 0.84, 0.36, 0.55))
		if found:
			board.draw_arc(p, 18.0, 0.0, TAU, 24, Color(0.20, 1.0, 0.36), 3.0)


func _on_command(cid: int) -> void:
	if cid == CMD_START:
		start_stage(active_theme_id, mode_name)
	elif cid == CMD_HINT:
		_use_hint()
	elif cid == CMD_THEME:
		var nxt: int = (active_theme_id % 4) + 1
		start_stage(nxt, mode_name)
	elif cid == CMD_COIN_CONTINUE and coins_left > 0:
		coins_left -= 1
		remaining_time = 20.0
		is_playing = true
		if _btn_continue != null:
			_btn_continue.visible = false
		_refresh_header()
	elif cid == CMD_EXIT:
		is_playing = false
		exit_hidden_catch.emit()
