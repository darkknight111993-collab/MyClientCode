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
var _has_orig_bg: bool = false
var _last_outcome: String = "WIN"

var _frame: PanelContainer = null
var _inner: PanelContainer = null
var _outcome_img: CACtrlImage = null
var _headline_lbl: CACtrlLabel = null
var _mode_badge_lbl: CACtrlLabel = null
var _rows_box: VBoxContainer = null
var _exp_bar: CACtrlBarSlider = null
var _reward_icon_img: CACtrlImage = null
var _reward_lbl: CACtrlLabel = null
var _levelup_banner: PanelContainer = null
var _levelup_img: CACtrlImage = null
var _levelup_lbl: CACtrlLabel = null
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
	_has_orig_bg = false
	if img_lib != null:
		var bg: CAImageResource = img_lib.load_sprite_candidates(_bg_candidates_for_mode(result_mode))
		if bg != null and bg.is_valid():
			set_bg_image(bg)
			_has_orig_bg = true
		CAUISkinRegistry.bind_tree_buttons(self, img_lib, {
			CMD_CONFIRM: "result_finish",
			CMD_REPLAY: "result_replay",
		})
	_apply_bg_panel_styles()
	_refresh_result_sprites()


func open_result(payload: Dictionary) -> void:
	result_mode = int(payload.get("mode", EResultMode.MODE_NORMAL))
	_last_outcome = str(payload.get("outcome", "WIN")).to_upper()
	var mode_title: String = str(payload.get("mode_title", _mode_label(result_mode)))
	var exp_gain: int = int(payload.get("exp_gain", 120))
	var lucci_gain: int = int(payload.get("lucci_gain", 350))
	var exp_ratio: float = clampf(float(payload.get("exp_ratio", 0.65)), 0.0, 1.0)
	var leveled_up: bool = bool(payload.get("leveled_up", false))
	var new_level: int = int(payload.get("new_level", 1))
	_bonus_reward_tier = clampi(int(payload.get("bonus_reward_tier", 0)), 0, 6)

	if img_lib != null:
		var bg: CAImageResource = img_lib.load_sprite_candidates(_bg_candidates_for_mode(result_mode))
		if bg != null and bg.is_valid():
			set_bg_image(bg)
			_has_orig_bg = true
			_apply_bg_panel_styles()

	if _headline_lbl != null:
		match _last_outcome:
			"WIN":
				_headline_lbl.text = "CHIẾN THẮNG! (VICTORY)"
				_headline_lbl.set_text_color(Color(1.0, 0.90, 0.22))
			"DRAW":
				_headline_lbl.text = "HÒA NHAU! (DRAW)"
				_headline_lbl.set_text_color(Color(0.76, 0.94, 1.0))
			_:
				_headline_lbl.text = "THẤT BẠI (DEFEAT)"
				_headline_lbl.set_text_color(Color(1.0, 0.56, 0.50))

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

	_refresh_result_sprites()
	_populate_rows(payload.get("rows", []) as Array)
	visible = true
	move_spring_to(Vector2(120.0, 76.0), Vector2(120.0, 44.0))


func close_result() -> void:
	visible = false


func _bg_candidates_for_mode(m: int) -> Array[String]:
	match m:
		EResultMode.MODE_AI_BATTLE:
			return ["AIBattle/Dlg_Result_Back", "Game/RewResultDlg01_1p"]
		EResultMode.MODE_ANTARCTIC:
			return ["Antarctic/Result_back", "Game/RewResultDlg01_1p"]
		EResultMode.MODE_SUPER_FIGHTER:
			return ["Game/SF_ResultImg", "Game/RewResultDlg01_1p", "AIBattle/Dlg_Result_Back"]
		_:
			return ["Game/RewResultDlg01_1p", "AIBattle/Dlg_Result_Back", "ConfusedFight/ResultBG", "Antarctic/Result_back"]


func _apply_bg_panel_styles() -> void:
	if _frame != null:
		if _has_orig_bg:
			_frame.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		else:
			CAOrigUI.style_dialog_panel(_frame)
	if _inner != null:
		if _has_orig_bg:
			_inner.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.95, 0.98, 1.0, 0.80), Color(0.56, 0.78, 0.96, 0.90), 8, 1, 6, 6, 0))
		else:
			CAOrigUI.style_inner_panel(_inner)


func _refresh_result_sprites() -> void:
	if img_lib == null:
		return
	if _outcome_img != null:
		var out_cands: Array[String] = ["Game/Win", "Game/Perfect", "Game/Effect_FireCracker"]
		if _last_outcome == "DRAW":
			out_cands = ["Game/Draw", "Game/Tie"]
		elif _last_outcome != "WIN":
			out_cands = ["Game/Lose", "RPG/RPG_Result_Lose"]
		_outcome_img.bind_sprite(img_lib, out_cands, Vector2.ZERO, false, Vector2(64.0, 44.0), true)
	if _reward_icon_img != null:
		var rew_cands: Array[String] = ["Game/CoinEffImg", "Game/LucciPocketEffect"]
		if _bonus_reward_tier > 0:
			rew_cands = ["Game/Icon_BigReward01", "Game/Icon_BigReward02", "Game/CoinEffImg"]
		_reward_icon_img.bind_sprite(img_lib, rew_cands, Vector2.ZERO, false, Vector2(28.0, 28.0), true)
	if _levelup_img != null:
		_levelup_img.bind_sprite(img_lib, ["RPG/RPG_LevelUp", "AIBattle/LayerPopup_SuperStarLevelUp"], Vector2.ZERO, false, Vector2(36.0, 26.0), true)


func _populate_rows(rows: Array) -> void:
	if _rows_box == null:
		return
	for ch: Node in _rows_box.get_children():
		ch.queue_free()
	if rows.is_empty():
		var empty_lbl := CACtrlLabel.new(8550, "Không có dữ liệu bảng điểm chi tiết.")
		empty_lbl.apply_body_style(12, CAOrigUI.COL_TEXT_NAVY)
		_rows_box.add_child(empty_lbl)
		return
	for i in range(rows.size()):
		var r: Dictionary = rows[i] as Dictionary if rows[i] is Dictionary else {}
		var row_panel := PanelContainer.new()
		var is_self: bool = bool(r.get("is_self", i == 0))
		row_panel.add_theme_stylebox_override(
			"panel",
			CAOrigUI.make_box(
				Color(0.98, 0.94, 0.76, 0.94) if is_self else Color(0.90, 0.95, 1.0, 0.88),
				Color(0.95, 0.72, 0.14) if is_self else Color(0.54, 0.74, 0.94),
				6, 1, 8, 4, 0
			)
		)
		_rows_box.add_child(row_panel)

		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 8)
		row_panel.add_child(hb)

		var rank_lbl := CACtrlLabel.new(8560 + i * 4, "#%d" % (i + 1))
		rank_lbl.custom_minimum_size = Vector2(30.0, 0.0)
		rank_lbl.apply_body_style(12, Color(0.10, 0.28, 0.62))
		hb.add_child(rank_lbl)

		var name_lbl := CACtrlLabel.new(8561 + i * 4, str(r.get("name", "Player %d" % (i + 1))))
		name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_lbl.apply_body_style(12, CAOrigUI.COL_TEXT_NAVY)
		hb.add_child(name_lbl)

		var stat_lbl := CACtrlLabel.new(8562 + i * 4, "KO: %d  |  +%d EXP  |  +%d Lucci" % [
			int(r.get("kills", 0)),
			int(r.get("exp", 0)),
			int(r.get("lucci", 0)),
		])
		stat_lbl.apply_body_style(11, Color(0.12, 0.42, 0.20))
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
	_frame = PanelContainer.new()
	_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	CAOrigUI.style_dialog_panel(_frame)
	add_child(_frame)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	_frame.add_child(vb)

	vb.add_child(CAOrigUI.make_dialog_header("KẾT QUẢ TRẬN ĐẤU & PHẦN THƯỞNG", Callable(self, "_on_confirm")))

	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 8)
	vb.add_child(top_bar)

	_outcome_img = CACtrlImage.new(8520, Vector2.ZERO, Vector2(64.0, 44.0))
	_outcome_img.custom_minimum_size = Vector2(64.0, 44.0)
	_outcome_img.fallback_fill = Color(1.0, 0.84, 0.22, 0.25)
	_outcome_img.fallback_border = Color(1.0, 0.90, 0.28, 0.65)
	top_bar.add_child(_outcome_img)

	_headline_lbl = CACtrlLabel.new(8521, "CHIẾN THẮNG!")
	_headline_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_headline_lbl.apply_title_style(22, Color(1.0, 0.90, 0.22))
	top_bar.add_child(_headline_lbl)

	_mode_badge_lbl = CACtrlLabel.new(8522, "Classic Battle")
	_mode_badge_lbl.apply_body_style(12, Color(0.86, 0.96, 1.0))
	top_bar.add_child(_mode_badge_lbl)

	# Level-Up celebration banner (CLevelUpDlg / CGORPGLevelUp)
	_levelup_banner = PanelContainer.new()
	_levelup_banner.visible = false
	_levelup_banner.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.96, 0.76, 0.14, 0.96), Color(1.0, 0.96, 0.72), 8, 2, 10, 4, 2))
	vb.add_child(_levelup_banner)

	var lhb := HBoxContainer.new()
	lhb.alignment = BoxContainer.ALIGNMENT_CENTER
	lhb.add_theme_constant_override("separation", 8)
	_levelup_banner.add_child(lhb)

	_levelup_img = CACtrlImage.new(8523, Vector2.ZERO, Vector2(36.0, 26.0))
	_levelup_img.custom_minimum_size = Vector2(36.0, 26.0)
	_levelup_img.fallback_fill = Color(1.0, 0.88, 0.30, 0.35)
	_levelup_img.fallback_border = Color(0.68, 0.42, 0.06, 0.75)
	lhb.add_child(_levelup_img)

	_levelup_lbl = CACtrlLabel.new(8524, "")
	_levelup_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_levelup_lbl.apply_title_style(13, Color(0.28, 0.12, 0.02))
	lhb.add_child(_levelup_lbl)

	_inner = PanelContainer.new()
	_inner.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(_inner)
	vb.add_child(_inner)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_inner.add_child(scroll)

	_rows_box = VBoxContainer.new()
	_rows_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rows_box.add_theme_constant_override("separation", 5)
	scroll.add_child(_rows_box)

	var exp_row := HBoxContainer.new()
	exp_row.add_theme_constant_override("separation", 8)
	vb.add_child(exp_row)

	var exp_lbl := CACtrlLabel.new(8525, "Tiến độ EXP:")
	exp_lbl.apply_body_style(12, Color(0.92, 0.98, 1.0))
	exp_row.add_child(exp_lbl)

	_exp_bar = CACtrlBarSlider.new(8510, CACtrlBarSlider.EBarMode.MODE_PROGRESS, Vector2(360.0, 18.0))
	_exp_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_exp_bar.fill_color = Color(0.24, 0.86, 0.42, 0.98)
	_exp_bar.show_percent_text = true
	exp_row.add_child(_exp_bar)

	var rew_row := HBoxContainer.new()
	rew_row.alignment = BoxContainer.ALIGNMENT_CENTER
	rew_row.add_theme_constant_override("separation", 8)
	vb.add_child(rew_row)

	_reward_icon_img = CACtrlImage.new(8526, Vector2.ZERO, Vector2(28.0, 28.0))
	_reward_icon_img.custom_minimum_size = Vector2(28.0, 28.0)
	_reward_icon_img.fallback_fill = Color(1.0, 0.84, 0.22, 0.35)
	_reward_icon_img.fallback_border = Color(1.0, 0.92, 0.45, 0.75)
	rew_row.add_child(_reward_icon_img)

	_reward_lbl = CACtrlLabel.new(8527, "")
	_reward_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_reward_lbl.apply_title_style(13, Color(1.0, 0.94, 0.56))
	rew_row.add_child(_reward_lbl)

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
