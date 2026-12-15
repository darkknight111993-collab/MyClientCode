# @orig_class: CGameResultRewardDlg, CDlgAIBattleResult, CDlgAntarcticResult, CGOSuperFighterResult
# @port_phase: P3_5_RESULT_MODES
class_name GameResultDlgView
extends CAUIPanel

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
var _last_outcome: String = "WIN"

var _outcome_img: CACtrlImage = null
var _headline_lbl: CACtrlLabel = null
var _mode_badge_lbl: CACtrlLabel = null
var _rows_box: VBoxContainer = null
var _reward_icon_img: CACtrlImage = null
var _reward_lbl: CACtrlLabel = null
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
	if img_lib != null:
		var bg: CAImageResource = img_lib.load_sprite_candidates(_bg_candidates_for_mode(result_mode))
		if bg != null and bg.is_valid():
			set_bg_image(bg)
		else:
			set_bg_image(null)
		if _btn_ok != null:
			_btn_ok.bind_sprite(img_lib, ["Game/BT_RewFinish_1P", "Etc/BtOk", "GlobalUI/BtBack"], Vector2(304.0, 392.0), "VỀ PHÒNG", Vector2(124.0, 34.0), "gold", true)
		if _btn_replay != null:
			_btn_replay.bind_sprite(img_lib, ["Game/BT_RewChallenge", "Game/BT_RewChallenge_1P", "Etc/BtOk"], Vector2(132.0, 392.0), "CHƠI LẠI", Vector2(124.0, 34.0), "blue", true)
	_refresh_result_sprites()


func open_result(payload: Dictionary) -> void:
	result_mode = int(payload.get("mode", EResultMode.MODE_NORMAL))
	_last_outcome = str(payload.get("outcome", "WIN")).to_upper()
	var mode_title: String = str(payload.get("mode_title", _mode_label(result_mode)))
	var exp_gain: int = int(payload.get("exp_gain", 0))
	var lucci_gain: int = int(payload.get("lucci_gain", 0))
	var leveled_up: bool = bool(payload.get("leveled_up", false))
	var new_level: int = int(payload.get("new_level", 1))
	_bonus_reward_tier = clampi(int(payload.get("bonus_reward_tier", 0)), 0, 6)

	if img_lib != null:
		var bg: CAImageResource = img_lib.load_sprite_candidates(_bg_candidates_for_mode(result_mode))
		if bg != null and bg.is_valid():
			set_bg_image(bg)

	if _headline_lbl != null:
		match _last_outcome:
			"WIN":
				_headline_lbl.text = "WIN"
				_headline_lbl.set_text_color(Color(1.0, 0.90, 0.22))
			"DRAW":
				_headline_lbl.text = "DRAW"
				_headline_lbl.set_text_color(Color(0.76, 0.94, 1.0))
			_:
				_headline_lbl.text = "LOSE"
				_headline_lbl.set_text_color(Color(1.0, 0.56, 0.50))

	if _mode_badge_lbl != null:
		_mode_badge_lbl.text = mode_title

	if _reward_lbl != null:
		_reward_lbl.text = "+%d EXP   +%d Lucci" % [exp_gain, lucci_gain]

	if _levelup_lbl != null:
		_levelup_lbl.visible = leveled_up
		if leveled_up:
			_levelup_lbl.text = "LEVEL UP LV.%d" % new_level

	_refresh_result_sprites()
	_populate_rows(payload.get("rows", []) as Array)
	visible = true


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
			return ["Game/RewResultDlg01_1p", "Game/RewResultDlg01", "AIBattle/Dlg_Result_Back", "Antarctic/Result_back"]


func _refresh_result_sprites() -> void:
	if img_lib == null:
		return
	if _outcome_img != null:
		var out_cands: Array[String] = ["Game/Win", "Game/Perfect"]
		if _last_outcome == "DRAW":
			out_cands = ["Game/Draw", "Game/Tie"]
		elif _last_outcome != "WIN":
			out_cands = ["Game/Lose", "RPG/RPG_Result_Lose"]
		_outcome_img.bind_sprite(img_lib, out_cands, Vector2(24.0, 18.0), false, Vector2(96.0, 44.0), false)
	if _reward_icon_img != null:
		var rew_cands: Array[String] = ["Game/CoinEffImg", "Game/LucciPocketEffect"]
		if _bonus_reward_tier > 0:
			rew_cands = ["Game/Icon_BigReward01", "Game/CoinEffImg"]
		_reward_icon_img.bind_sprite(img_lib, rew_cands, Vector2(180.0, 344.0), false, Vector2(28.0, 28.0), false)


func _populate_rows(rows: Array) -> void:
	if _rows_box == null:
		return
	for ch: Node in _rows_box.get_children():
		ch.queue_free()
	for i in range(mini(rows.size(), 8)):
		var r: Dictionary = rows[i] as Dictionary if rows[i] is Dictionary else {}
		var is_self: bool = bool(r.get("is_self", i == 0))
		var row_lbl := CACtrlLabel.new(
			8560 + i,
			"%d. %-14s   KO: %d   +%d EXP   +%d Lucci" % [
				i + 1,
				str(r.get("name", "Player %d" % (i + 1))),
				int(r.get("kills", 0)),
				int(r.get("exp", 0)),
				int(r.get("lucci", 0)),
			]
		)
		row_lbl.apply_title_style(12, Color(1.0, 0.92, 0.28) if is_self else Color(1.0, 1.0, 1.0))
		_rows_box.add_child(row_lbl)


func _mode_label(m: int) -> String:
	match m:
		EResultMode.MODE_AI_BATTLE:
			return "AI Battle"
		EResultMode.MODE_ANTARCTIC:
			return "Antarctic"
		EResultMode.MODE_MONSTER2:
			return "Monster Mode 2"
		EResultMode.MODE_SUPER_FIGHTER:
			return "Super Fighter"
		_:
			return "Classic Battle"


func _build_ui() -> void:
	_outcome_img = CACtrlImage.new(8520, Vector2(24.0, 18.0), Vector2(96.0, 44.0))
	add_child(_outcome_img)

	_headline_lbl = CACtrlLabel.new(8521, "")
	_headline_lbl.position = Vector2(130.0, 20.0)
	_headline_lbl.size = Vector2(260.0, 36.0)
	_headline_lbl.apply_title_style(22, Color(1.0, 0.90, 0.22))
	add_child(_headline_lbl)

	_mode_badge_lbl = CACtrlLabel.new(8522, "")
	_mode_badge_lbl.position = Vector2(396.0, 26.0)
	_mode_badge_lbl.size = Vector2(144.0, 22.0)
	_mode_badge_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_mode_badge_lbl.apply_title_style(12, Color(0.92, 0.98, 1.0))
	add_child(_mode_badge_lbl)

	_levelup_lbl = CACtrlLabel.new(8524, "")
	_levelup_lbl.position = Vector2(28.0, 66.0)
	_levelup_lbl.size = Vector2(504.0, 22.0)
	_levelup_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_levelup_lbl.visible = false
	_levelup_lbl.apply_title_style(13, Color(1.0, 0.92, 0.28))
	add_child(_levelup_lbl)

	_rows_box = VBoxContainer.new()
	_rows_box.position = Vector2(36.0, 96.0)
	_rows_box.size = Vector2(488.0, 232.0)
	_rows_box.add_theme_constant_override("separation", 6)
	add_child(_rows_box)

	_reward_icon_img = CACtrlImage.new(8526, Vector2(180.0, 344.0), Vector2(28.0, 28.0))
	add_child(_reward_icon_img)

	_reward_lbl = CACtrlLabel.new(8527, "")
	_reward_lbl.position = Vector2(214.0, 348.0)
	_reward_lbl.size = Vector2(280.0, 22.0)
	_reward_lbl.apply_title_style(13, Color(1.0, 0.94, 0.56))
	add_child(_reward_lbl)

	_btn_replay = CACtrlButton.new(CMD_REPLAY, Vector2(132.0, 392.0))
	_btn_replay.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
	_btn_replay.no_fallback_draw = true
	_btn_replay.fixed_hitbox_size = Vector2(124.0, 34.0)
	_btn_replay.hover_sound_wave = "Bt_r_Default"
	_btn_replay.click_sound_wave = "Bt_p_Default"
	_btn_replay.command_triggered.connect(_on_command)
	add_child(_btn_replay)

	_btn_ok = CACtrlButton.new(CMD_CONFIRM, Vector2(304.0, 392.0))
	_btn_ok.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
	_btn_ok.no_fallback_draw = true
	_btn_ok.fixed_hitbox_size = Vector2(124.0, 34.0)
	_btn_ok.hover_sound_wave = "Bt_r_Default"
	_btn_ok.click_sound_wave = "Bt_c_Out"
	_btn_ok.command_triggered.connect(_on_command)
	add_child(_btn_ok)


func _on_command(cid: int) -> void:
	if cid == CMD_CONFIRM:
		close_result()
		result_confirmed.emit()
	elif cid == CMD_REPLAY:
		close_result()
		replay_requested.emit()
