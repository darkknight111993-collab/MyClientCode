# @orig_class: CGameResultRewardDlg, CDlgAIBattleResult, CDlgAntarcticResult, CWinningResultDlg, CBNBOlympicResultUI, CGOConfusedFightResultExtra, CGOSuperFighterResult, IMon2ResultUI, CMon2SelfExpComponentUI, CMon2OtherExpComponentUI, CLevelUpDlg, CGORPGLevelUp, CCmdStageLevelUpPopUp, CCmdStageLevelUpRewardPopUp, CCmdStageAIBattleSeason2LevelUp, CCmdStageSnowFightLevelUpPopUp, CCmdStageSnowFightRewardPopup, CCmdStageGiveBackBonusDlg, CGiveBackBonusDlg, CNewUserRewardDescDlg, COneClickNewUserRewardDlg, CSimpleGameUserTransRewardDlg, CBingGoRewarDlgImgBack, CGOBonusStageObject, CCheckBonusMapInfo_BonusBigReward01, CCheckBonusMapInfo_BonusBigReward02, CCheckBonusMapInfo_BonusBigReward03, CCheckBonusMapInfo_BonusBigReward04, CCheckBonusMapInfo_BonusBigReward05, CCheckBonusMapInfo_BonusBigReward06, CWndMsgReplayEntry
# @port_phase: P3_5_RESULT_MODES
class_name GameResultDlgView
extends CAUIPanel

# Unified Crazy Arcade Match Result, EXP/Lucci Breakdown, Level-Up, & Bonus Map Reward Dialog mirroring:
#   - CGameResultRewardDlg / CDlgAIBattleResult / CDlgAntarcticResult / CWinningResultDlg / CBNBOlympicResultUI
#   - Monster2 / SuperFighter / ConfusedFight EXP components (IMon2ResultUI, CMon2SelfExpComponentUI, CMon2OtherExpComponentUI)
#   - Level-Up & Give-Back / New-User / SnowFight / Bingo / BonusBigReward01..06 popups + CWndMsgReplayEntry

signal result_confirmed
signal replay_requested

enum EResultMode {
	MODE_NORMAL = 0,
	MODE_AI_BATTLE = 1,
	MODE_ANTARCTIC = 2,
	MODE_WINNING_STREAK = 3,
	MODE_BNB_OLYMPIC = 4,
	MODE_MONSTER2 = 5,
	MODE_SUPER_FIGHTER = 6,
	MODE_BONUS_MAP = 7,
}

const CMD_CONFIRM: int = 8501
const CMD_REPLAY: int = 8502

var img_lib: CAImageLib = null
var result_mode: int = EResultMode.MODE_NORMAL
var _headline_lbl: Label = null
var _mode_badge_lbl: Label = null
var _rows_box: VBoxContainer = null
var _exp_bar: CACtrlBarSlider = null
var _reward_lbl: Label = null
var _levelup_banner: PanelContainer = null
var _levelup_lbl: Label = null
var _bonus_reward_tier: int = 0
var _btn_ok: CACtrlButton = null
var _btn_replay: CACtrlButton = null


func _init() -> void:
	super._init(8500, Vector2(120.0, 76.0), Vector2(560.0, 444.0))
	visible = false
	draw_fallback_frame = false
	_build_ui()
	command_received.connect(_on_command)


func bind_image_lib(p_img_lib: CAImageLib) -> void:
	img_lib = p_img_lib
	if img_lib != null:
		var bg: CAImageResource = img_lib.load_sprite_candidates([
			"Game/RewResultDlg01_1p",
			"AIBattle/Dlg_Result_Back",
			"ConfusedFight/ResultBG",
			"Antarctic/Result_back",
		])
		if bg != null and bg.is_valid():
			set_bg_image(bg)
		CAUISkinRegistry.bind_tree_buttons(self, img_lib, {
			CMD_CONFIRM: "result_finish",
			CMD_REPLAY: "result_replay",
		})


func open_result(payload: Dictionary) -> void:
	result_mode = int(payload.get("mode", EResultMode.MODE_NORMAL))
	var outcome: String = str(payload.get("outcome", "WIN")).to_upper()
	var mode_title: String = str(payload.get("mode_title", _mode_label(result_mode)))
	var exp_gain: int = int(payload.get("exp_gain", 120))
	var lucci_gain: int = int(payload.get("lucci_gain", 350))
	var exp_ratio: float = clampf(float(payload.get("exp_ratio", 0.65)), 0.0, 1.0)
	var leveled_up: bool = bool(payload.get("leveled_up", false))
	var new_level: int = int(payload.get("new_level", 1))
	_bonus_reward_tier = clampi(int(payload.get("bonus_reward_tier", 0)), 0, 6)

	if _headline_lbl != null:
		match outcome:
			"WIN":
				_headline_lbl.text = "CHIẾN THẮNG! (VICTORY)"
				_headline_lbl.add_theme_color_override("font_color", Color(1.0, 0.90, 0.22))
			"DRAW":
				_headline_lbl.text = "HÒA NHAU! (DRAW)"
				_headline_lbl.add_theme_color_override("font_color", Color(0.76, 0.94, 1.0))
			_:
				_headline_lbl.text = "THẤT BẠI (DEFEAT)"
				_headline_lbl.add_theme_color_override("font_color", Color(1.0, 0.56, 0.50))

	if _mode_badge_lbl != null:
		_mode_badge_lbl.text = mode_title

	if _exp_bar != null:
		_exp_bar.set_bar_value(exp_ratio * 100.0, false)

	var bonus_txt: String = ""
	if _bonus_reward_tier > 0:
		bonus_txt = "  |  Bonus Big Reward #%02d!" % _bonus_reward_tier
	if _reward_lbl != null:
		_reward_lbl.text = "Phần thưởng: +%d EXP  •  +%d Lucci%s" % [exp_gain, lucci_gain, bonus_txt]

	if _levelup_banner != null:
		_levelup_banner.visible = leveled_up
	if _levelup_lbl != null and leveled_up:
		_levelup_lbl.text = "CHÚC MỪNG THĂNG CẤP LV.%d! (+Quà lên cấp & Bonus)" % new_level

	_populate_rows(payload.get("rows", []) as Array)
	visible = true
	move_spring_to(Vector2(120.0, 76.0), Vector2(120.0, 44.0))


func close_result() -> void:
	visible = false


func _populate_rows(rows: Array) -> void:
	if _rows_box == null:
		return
	for ch: Node in _rows_box.get_children():
		ch.queue_free()
	if rows.is_empty():
		var empty_lbl := Label.new()
		empty_lbl.text = "Không có dữ liệu bảng điểm chi tiết."
		CAOrigUI.style_label_body(empty_lbl, 12, CAOrigUI.COL_TEXT_NAVY)
		_rows_box.add_child(empty_lbl)
		return
	for i in range(rows.size()):
		var r: Dictionary = rows[i] as Dictionary if rows[i] is Dictionary else {}
		var row_panel := PanelContainer.new()
		var is_self: bool = bool(r.get("is_self", i == 0))
		row_panel.add_theme_stylebox_override(
			"panel",
			CAOrigUI.make_box(
				Color(0.98, 0.94, 0.76, 0.96) if is_self else Color(0.90, 0.95, 1.0, 0.92),
				Color(0.95, 0.72, 0.14) if is_self else Color(0.54, 0.74, 0.94),
				6, 1, 8, 4, 0
			)
		)
		_rows_box.add_child(row_panel)

		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 8)
		row_panel.add_child(hb)

		var rank_lbl := Label.new()
		rank_lbl.text = "#%d" % (i + 1)
		rank_lbl.custom_minimum_size = Vector2(30.0, 0.0)
		CAOrigUI.style_label_body(rank_lbl, 12, Color(0.10, 0.28, 0.62))
		hb.add_child(rank_lbl)

		var name_lbl := Label.new()
		name_lbl.text = str(r.get("name", "Player %d" % (i + 1)))
		name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		CAOrigUI.style_label_body(name_lbl, 12, CAOrigUI.COL_TEXT_NAVY)
		hb.add_child(name_lbl)

		var stat_lbl := Label.new()
		stat_lbl.text = "KO: %d  |  +%d EXP  |  +%d Lucci" % [
			int(r.get("kills", 0)),
			int(r.get("exp", 0)),
			int(r.get("lucci", 0)),
		]
		CAOrigUI.style_label_body(stat_lbl, 11, Color(0.12, 0.42, 0.20))
		hb.add_child(stat_lbl)


func _mode_label(m: int) -> String:
	match m:
		EResultMode.MODE_AI_BATTLE:
			return "AI Battle Season 2"
		EResultMode.MODE_ANTARCTIC:
			return "Antarctic / Snow Fight"
		EResultMode.MODE_WINNING_STREAK:
			return "Winning Streak"
		EResultMode.MODE_BNB_OLYMPIC:
			return "BnB Olympic"
		EResultMode.MODE_MONSTER2:
			return "Monster Mode 2"
		EResultMode.MODE_SUPER_FIGHTER:
			return "Super Fighter"
		EResultMode.MODE_BONUS_MAP:
			return "Bonus Map Big Reward"
		_:
			return "Classic Battle Result"


func _build_ui() -> void:
	var frame := PanelContainer.new()
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	CAOrigUI.style_dialog_panel(frame)
	add_child(frame)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	frame.add_child(vb)

	vb.add_child(CAOrigUI.make_dialog_header("KẾT QUẢ TRẬN ĐẤU & PHẦN THƯỞNG", Callable(self, "_on_confirm")))

	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 8)
	vb.add_child(top_bar)

	_headline_lbl = Label.new()
	_headline_lbl.text = "CHIẾN THẮNG!"
	_headline_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_label_title(_headline_lbl, 22, Color(1.0, 0.90, 0.22))
	top_bar.add_child(_headline_lbl)

	_mode_badge_lbl = Label.new()
	_mode_badge_lbl.text = "Classic Battle"
	CAOrigUI.style_label_body(_mode_badge_lbl, 12, Color(0.86, 0.96, 1.0))
	top_bar.add_child(_mode_badge_lbl)

	# Level-Up celebration banner (CLevelUpDlg / CGORPGLevelUp)
	_levelup_banner = PanelContainer.new()
	_levelup_banner.visible = false
	_levelup_banner.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.96, 0.76, 0.14, 0.96), Color(1.0, 0.96, 0.72), 8, 2, 10, 4, 2))
	vb.add_child(_levelup_banner)

	_levelup_lbl = Label.new()
	_levelup_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CAOrigUI.style_label_title(_levelup_lbl, 13, Color(0.28, 0.12, 0.02))
	_levelup_banner.add_child(_levelup_lbl)

	var inner := PanelContainer.new()
	inner.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(inner)
	vb.add_child(inner)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	inner.add_child(scroll)

	_rows_box = VBoxContainer.new()
	_rows_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rows_box.add_theme_constant_override("separation", 5)
	scroll.add_child(_rows_box)

	var exp_row := HBoxContainer.new()
	exp_row.add_theme_constant_override("separation", 8)
	vb.add_child(exp_row)

	var exp_lbl := Label.new()
	exp_lbl.text = "Tiến độ EXP:"
	CAOrigUI.style_label_body(exp_lbl, 12, Color(0.92, 0.98, 1.0))
	exp_row.add_child(exp_lbl)

	_exp_bar = CACtrlBarSlider.new(8510, CACtrlBarSlider.EBarMode.MODE_PROGRESS, Vector2(360.0, 18.0))
	_exp_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_exp_bar.fill_color = Color(0.24, 0.86, 0.42, 0.98)
	_exp_bar.show_percent_text = true
	exp_row.add_child(_exp_bar)

	_reward_lbl = Label.new()
	_reward_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CAOrigUI.style_label_title(_reward_lbl, 13, Color(1.0, 0.94, 0.56))
	vb.add_child(_reward_lbl)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 12)
	vb.add_child(btn_row)

	_btn_ok = CACtrlButton.new(CMD_CONFIRM, Vector2.ZERO)
	_btn_ok.bind_sprite(null, [], Vector2.ZERO, "VỀ PHÒNG CHỜ", Vector2(154.0, 34.0), "gold", false)
	_btn_ok.command_triggered.connect(_on_command)
	btn_row.add_child(_btn_ok)

	_btn_replay = CACtrlButton.new(CMD_REPLAY, Vector2.ZERO)
	_btn_replay.bind_sprite(null, [], Vector2.ZERO, "LƯU REPLAY", Vector2(130.0, 34.0), "blue", false)
	_btn_replay.command_triggered.connect(_on_command)
	btn_row.add_child(_btn_replay)


func _on_confirm() -> void:
	close_result()
	result_confirmed.emit()


func _on_command(cid: int) -> void:
	if cid == CMD_CONFIRM:
		_on_confirm()
	elif cid == CMD_REPLAY:
		replay_requested.emit()
