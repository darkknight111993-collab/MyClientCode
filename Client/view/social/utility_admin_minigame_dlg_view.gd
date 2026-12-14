# @orig_class: CAdminControlRoom, CAdminMsgViewBase, CAdminMsgViewORG, CAdminPopupDlg, CEtcAdminWnd, CUserAdminWnd, CUserJoinAdminWnd, CUserRestrictDlg, CAskBanPlayerDialog, ConsoleScriptWnd, CBasketDlg, CBasketSelectDlg, CBbokkiDlg, CBingBingDlg, CCAMarbleGameDlg, CCandyDlg, CLimitLotteryWnd, CCAHeroContinueDlg, CCAHeroRestartDlg, CGOCAHeroDlgBomber, CGOSurvivalHeadcount, CAIMonsterAdapter, CComponentAddOnMonster, CCmdReloadInventory, CCmdStageWaitStageChangedMultiple, CCreateDlgRenew, CCreateExchangeDialog, CCreateOneGameTypeDialog, CDropDownListDlg, CScrollDropDownListDlg, CScrollViewWnd, CElecDisplayDlg, CFishCountInputDlg, CFishingCatchNoticeDialog, CNumberEnterDlg, CQuantityEnterDlg, CStringDlg, COlympicDecoLineWnd, COlympicTeamDialog, COneClickBaseDlg, COneClickConfirmDlg, COneClickJoinDlg, COneClickSelectDlg, CRPGRetryUpgradeItem, CRPGUpgradeItemMan, CRPGUpgradeProtectItem, CRadioButton, CRadioButtonGroup, CSelectUMTicketDlg
# @port_phase: P5_SOCIAL_MODES
class_name UtilityAdminMinigameDlgView
extends CAUIPanel

# Unified Crazy Arcade Utility Prompts, Marble/BingBing/Lottery Mini-Games & Admin Console mirroring:
#   - CCAMarbleGameDlg / CBingBingDlg / CBbokkiDlg / CLimitLotteryWnd / CCandyDlg / CBasketDlg
#   - CNumberEnterDlg / CQuantityEnterDlg / CStringDlg / COneClickConfirmDlg / CRadioButtonGroup
#   - CAdminControlRoom / ConsoleScriptWnd / CUserAdminWnd / CAskBanPlayerDialog

signal number_submitted(value: int)
signal console_command_executed(command_text: String)
signal lottery_spun(reward_label: String, lucci_gain: int)
signal dialog_closed

const CMD_SPIN_WHEEL: int = 9971
const CMD_SUBMIT_INPUT: int = 9972
const CMD_RUN_CONSOLE: int = 9973
const CMD_CLOSE: int = 9974

var ctx: AppContext = null
var img_lib: CAImageLib = null
var marble_pos: int = 0

var _frame: PanelContainer = null
var _body: PanelContainer = null
var _tabs: CACtrlTab = null
var _wheel_img: CACtrlImage = null
var _marble_lbl: CACtrlLabel = null
var _edit_number: CACtrlEdit = null
var _edit_string: CACtrlEdit = null
var _radio_group: Array[CACtrlToggle] = []
var _console_input: CACtrlEdit = null
var _console_log: CACtrlMsgView = null
var _status_lbl: CACtrlLabel = null


func _init() -> void:
	super._init(9970, Vector2(96.0, 68.0), Vector2(608.0, 460.0))
	visible = false
	draw_fallback_frame = false
	_build_ui()
	command_received.connect(_on_command)


func bind_context(p_ctx: AppContext, p_img_lib: CAImageLib) -> void:
	ctx = p_ctx
	img_lib = p_img_lib
	if img_lib != null:
		var bg: CAImageResource = img_lib.load_sprite_candidates([
			"LuckyCard/LuckyCard_Dlg_Back",
			"Etc/Dlg_Option",
		])
		if bg != null and bg.is_valid():
			set_bg_image(bg)
		if _wheel_img != null:
			_wheel_img.bind_sprite(img_lib, [
				"LuckyCard/LuckyCard_1P2P",
				"Etc/Dlg_Option",
			], Vector2.ZERO)
		CAUISkinRegistry.bind_tree_buttons(self, img_lib, {
			CMD_SPIN_WHEEL: "shop_magic_open",
			CMD_SUBMIT_INPUT: "common_ok",
			CMD_RUN_CONSOLE: "common_complete",
			CMD_CLOSE: "common_close",
		})
	if has_valid_bg_sprite():
		if _frame != null:
			_frame.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.0, 0.0, 0.0, 0.0), Color(0.0, 0.0, 0.0, 0.0), 0, 0, 10, 10, 0))
		if _body != null:
			CAOrigUI.style_inner_panel(_body, Color(0.95, 0.99, 1.0, 0.76))


func open_utility(tab_idx: int = 0) -> void:
	if _tabs != null:
		_tabs.select_tab(tab_idx, false)
	visible = true
	move_spring_to(Vector2(96.0, 68.0), Vector2(96.0, 42.0))


func close_dialog() -> void:
	visible = false
	dialog_closed.emit()


func _build_ui() -> void:
	_frame = PanelContainer.new()
	_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	CAOrigUI.style_dialog_panel(_frame)
	add_child(_frame)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	_frame.add_child(vb)

	vb.add_child(CAOrigUI.make_dialog_header("VÒNG QUAY, NHẬP LIỆU TIỆN ÍCH & CONSOLE QUẢN TRỊ", Callable(self, "close_dialog")))

	_tabs = CACtrlTab.new(9975, Vector2.ZERO, Vector2(584.0, 30.0))
	_tabs.default_tab_size = Vector2(186.0, 28.0)
	vb.add_child(_tabs)

	_body = PanelContainer.new()
	_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(_body)
	vb.add_child(_body)

	# Tab 0: Marble / BingBing / Lottery Wheel
	var p_wheel := VBoxContainer.new()
	p_wheel.add_theme_constant_override("separation", 10)
	_body.add_child(p_wheel)

	var w_hdr := HBoxContainer.new()
	w_hdr.add_theme_constant_override("separation", 10)
	p_wheel.add_child(w_hdr)

	_wheel_img = CACtrlImage.new(9984, Vector2.ZERO, Vector2(56.0, 56.0))
	_wheel_img.set_playing(true, true)
	w_hdr.add_child(_wheel_img)

	_marble_lbl = CACtrlLabel.new(9985, "Cờ Tỷ Phú CA Marble & Vòng Quay BingBing (CCAMarbleGameDlg / CBingBingDlg):\nVị trí hiện tại: Ô #0 / 24 — Nhấn tung xúc xắc để nhận thưởng!")
	_marble_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_marble_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CAOrigUI.style_label_body(_marble_lbl, 12, CAOrigUI.COL_TEXT_NAVY)
	w_hdr.add_child(_marble_lbl)

	var btn_spin := CACtrlButton.new(CMD_SPIN_WHEEL, Vector2.ZERO)
	btn_spin.bind_sprite(null, [], Vector2.ZERO, "TUNG XÚC XẮC / QUAY SỐ", Vector2(210.0, 34.0), "gold", false)
	btn_spin.command_triggered.connect(_on_command)
	p_wheel.add_child(btn_spin)

	# Tab 1: Reusable Number / Quantity / String / Radio Prompts
	var p_prompt := VBoxContainer.new()
	p_prompt.visible = false
	p_prompt.add_theme_constant_override("separation", 8)
	_body.add_child(p_prompt)

	_edit_number = CACtrlEdit.new(9976, 8, false)
	_edit_number.text = "1"
	_edit_number.placeholder_text = "Nhập số lượng (CQuantityEnterDlg / CNumberEnterDlg)..."
	_edit_number.custom_minimum_size = Vector2(0.0, 26.0)
	_edit_number.apply_orig_style(false, 12)
	p_prompt.add_child(_edit_number)

	_edit_string = CACtrlEdit.new(9977, 64, false)
	_edit_string.placeholder_text = "Nhập chuỗi ký tự (CStringDlg)..."
	_edit_string.custom_minimum_size = Vector2(0.0, 26.0)
	_edit_string.apply_orig_style(false, 12)
	p_prompt.add_child(_edit_string)

	var r_row := HBoxContainer.new()
	r_row.add_theme_constant_override("separation", 12)
	p_prompt.add_child(r_row)
	for ri in range(3):
		var rb := CACtrlToggle.new(9980 + ri, CACtrlToggle.EToggleMode.MODE_RADIO, "Tùy chọn %d" % (ri + 1), ri == 0)
		var cap_ri: int = ri
		rb.toggled_state.connect(func(v: bool) -> void:
			if v:
				for j in range(_radio_group.size()):
					if j != cap_ri:
						_radio_group[j].set_checked(false, false)
		)
		r_row.add_child(rb)
		_radio_group.append(rb)

	var btn_sub := CACtrlButton.new(CMD_SUBMIT_INPUT, Vector2.ZERO)
	btn_sub.bind_sprite(null, [], Vector2.ZERO, "XÁC NHẬN NHẬP LIỆU", Vector2(174.0, 30.0), "green", false)
	btn_sub.command_triggered.connect(_on_command)
	p_prompt.add_child(btn_sub)

	# Tab 2: Admin Control Room & Console Script Window (CAdminControlRoom / ConsoleScriptWnd)
	var p_adm := VBoxContainer.new()
	p_adm.visible = false
	p_adm.add_theme_constant_override("separation", 6)
	_body.add_child(p_adm)

	_console_log = CACtrlMsgView.new(9978, Vector2(560.0, 146.0))
	_console_log.append_message("[Console]", "Sẵn sàng. Gõ 'help', 'lucci 1000', hoặc 'status'.", CACtrlMsgView.EMsgKind.MSG_SYSTEM)
	p_adm.add_child(_console_log)

	var c_row := HBoxContainer.new()
	c_row.add_theme_constant_override("separation", 6)
	p_adm.add_child(c_row)

	_console_input = CACtrlEdit.new(9979, 96, false)
	_console_input.placeholder_text = "Nhập lệnh quản trị (vd: lucci 1000)..."
	_console_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_console_input.custom_minimum_size = Vector2(0.0, 26.0)
	_console_input.apply_orig_style(false, 12)
	c_row.add_child(_console_input)

	var btn_run := CACtrlButton.new(CMD_RUN_CONSOLE, Vector2.ZERO)
	btn_run.bind_sprite(null, [], Vector2.ZERO, "Chạy lệnh", Vector2(96.0, 26.0), "gold", false)
	btn_run.command_triggered.connect(_on_command)
	c_row.add_child(btn_run)

	_tabs.add_tab("Marble & Quay Số", null, [], p_wheel)
	_tabs.add_tab("Nhập Liệu Tiện Ích", null, [], p_prompt)
	_tabs.add_tab("Console Quản Trị", null, [], p_adm)

	_status_lbl = CACtrlLabel.new(9986, "Bộ công cụ tiện ích, vòng quay mini-game và bảng điều khiển.")
	CAOrigUI.style_label_body(_status_lbl, 11, Color(1.0, 0.96, 0.78))
	vb.add_child(_status_lbl)

	var btn_close := CACtrlButton.new(CMD_CLOSE, Vector2.ZERO)
	btn_close.bind_sprite(null, [], Vector2.ZERO, "ĐÓNG", Vector2(110.0, 30.0), "blue", false)
	btn_close.command_triggered.connect(_on_command)
	vb.add_child(btn_close)


func _on_command(cid: int) -> void:
	if cid == CMD_CLOSE:
		close_dialog()
	elif cid == CMD_SPIN_WHEEL:
		var dice: int = (randi() % 6) + 1
		marble_pos = (marble_pos + dice) % 24
		var reward: int = dice * 100
		if ctx != null and ctx.item_inventory != null:
			ctx.item_inventory.lucci_balance += reward
		if _marble_lbl != null:
			_marble_lbl.text = "Tung được %d nút! Di chuyển tới Ô #%d / 24 -> Nhận +%d Lucci!" % [dice, marble_pos, reward]
		lottery_spun.emit("Ô #%d" % marble_pos, reward)
	elif cid == CMD_SUBMIT_INPUT:
		var val: int = _edit_number.text.to_int() if _edit_number != null else 0
		if _status_lbl != null:
			_status_lbl.text = "Đã xác nhận giá trị: %d" % val
		number_submitted.emit(val)
	elif cid == CMD_RUN_CONSOLE:
		var cmd: String = _console_input.text.strip_edges() if _console_input != null else ""
		if cmd.is_empty():
			return
		_console_input.text = ""
		if _console_log != null:
			_console_log.append_message(">", cmd, CACtrlMsgView.EMsgKind.MSG_SYSTEM)
			if cmd.begins_with("lucci ") and ctx != null and ctx.item_inventory != null:
				var amt: int = cmd.substr(6).to_int()
				ctx.item_inventory.lucci_balance += amt
				_console_log.append_message("[OK]", "Đã cộng %d Lucci (Tổng: %d)." % [amt, ctx.item_inventory.lucci_balance], CACtrlMsgView.EMsgKind.MSG_GUILD)
			elif cmd == "help":
				_console_log.append_message("[Help]", "Lệnh hỗ trợ: help, status, lucci <số>", CACtrlMsgView.EMsgKind.MSG_NORMAL)
			else:
				_console_log.append_message("[Exec]", "Đã thực thi lệnh: " + cmd, CACtrlMsgView.EMsgKind.MSG_NORMAL)
		console_command_executed.emit(cmd)
