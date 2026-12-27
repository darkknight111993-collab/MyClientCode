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
const RESULT_PANEL_SIZE: Vector2 = Vector2(560.0, 444.0)
const RESULT_ROW_SIZE: Vector2 = Vector2(356.0, 18.0)
const GameResultBoardView := preload("res://view/ui/game_result_board_view.gd")

var img_lib: CAImageLib = null
var _board_view: GameResultBoardView = null
var result_mode: int = EResultMode.MODE_NORMAL
var _last_outcome: String = "WIN"
var _last_rows: Array = []

var _summary_bg: ColorRect = null
var _pat_bg_img: CACtrlImage = null
var _pat_detail_holder: Control = null
var _pat_exp_lbl: CACtrlLabel = null
var _pat_lucci_lbl: CACtrlLabel = null
var _bottom_bg_img: CACtrlImage = null
var _outcome_holder: Control = null
var _outcome_glyphs: Array[CACtrlImage] = []
var _outcome_img: CACtrlImage = null
var _headline_lbl: CACtrlLabel = null
var _mode_badge_lbl: CACtrlLabel = null
var _header_bar_img: CACtrlImage = null
var _header_fallback_labels: Array[CACtrlLabel] = []
var _rows_header: Control = null
var _rows_box: VBoxContainer = null
var _reward_icon_img: CACtrlImage = null
var _lucky_box_imgs: Array[CACtrlImage] = []
var _reward_dlg_model: GameResultRewardDlg = null
var _show_reward_boxes: bool = true
var _reward_lbl: CACtrlLabel = null
var _levelup_lbl: CACtrlLabel = null
var _bonus_reward_tier: int = 0
var _btn_ok: CACtrlButton = null
var _btn_replay: CACtrlButton = null


func _init() -> void:
	super._init(8500, Vector2(40.0, 68.0), RESULT_PANEL_SIZE)
	visible = false
	draw_fallback_frame = false
	_build_ui()
	command_received.connect(_on_command)


func bind_image_lib(p_img_lib: CAImageLib) -> void:
	img_lib = p_img_lib
	if img_lib != null:
		var bg: CAImageResource = img_lib.load_sprite_candidates(_bg_candidates_for_mode(result_mode))
		_apply_dialog_bg(bg)
		_bind_action_buttons()
	else:
		_apply_dialog_bg(null)
	_refresh_result_sprites()
	if not _last_rows.is_empty():
		_populate_rows(_last_rows)


func _bind_action_buttons() -> void:
	if img_lib == null:
		return
	var ok_cands: Array[String] = ["Etc/BtOk", "GlobalUI/BtBack"]
	var replay_cands: Array[String] = ["Etc/BtOk", "GlobalUI/BtBack"]
	if result_mode != EResultMode.MODE_NORMAL:
		ok_cands = ["Etc/BtOk", "GlobalUI/BtBack"]
		replay_cands = ["Game/BT_RewChallenge", "Game/BT_RewChallenge_1P", "Etc/BtOk"]
	if _btn_ok != null:
		_btn_ok.bind_sprite(img_lib, ok_cands, Vector2(304.0, 392.0), "VỀ PHÒNG", Vector2(124.0, 34.0), "gold", true)
	if _btn_replay != null:
		_btn_replay.bind_sprite(img_lib, replay_cands, Vector2(132.0, 392.0), "CHƠI LẠI", Vector2(124.0, 34.0), "blue", true)


func _apply_dialog_bg(bg: CAImageResource) -> void:
	if bg == null or not bg.is_valid():
		set_bg_image(null)
		if _bottom_bg_img != null:
			_bottom_bg_img.bind_image(null)
			_bottom_bg_img.visible = false
		return
	var nat_sz: Vector2 = bg.get_frame_size(0)
	if nat_sz.y > 0.0 and nat_sz.y <= 260.0:
		# CGameResultRewardDlg RewResultDlg01_1p (560x161) is only the bottom reward box; never stretch to 560x444.
		set_bg_image(null)
		if _bottom_bg_img != null:
			var bx: float = (RESULT_PANEL_SIZE.x - nat_sz.x) * 0.5
			var by: float = RESULT_PANEL_SIZE.y - nat_sz.y
			_bottom_bg_img.set_fit_size(nat_sz)
			_bottom_bg_img.bind_image(bg, Vector2(bx, by), true, false)
			_bottom_bg_img.visible = true
	else:
		if _bottom_bg_img != null:
			_bottom_bg_img.bind_image(null)
			_bottom_bg_img.visible = false
		set_bg_image(bg)


func open_from_document(
	doc: RefCounted,
	local_player_count: int = 1,
	elapsed_ticks: int = 0,
	mode_key: String = "normal",
	mode_title: String = "",
	show_outcome_banner: bool = true
) -> void:
	if doc == null:
		return
	z_as_relative = false
	z_index = 4096
	var self_row: Dictionary = {}
	for r in doc.player_rows:
		if r is Dictionary and bool(r.get("is_self", false)):
			self_row = r as Dictionary
			break
	if self_row.is_empty() and not doc.player_rows.is_empty():
		self_row = doc.player_rows[0] as Dictionary
	var outcome_str: String = "WIN"
	if int(doc.winning_team) < 0:
		outcome_str = "DRAW"
	elif int(self_row.get("team_or_rank", 0)) != int(doc.winning_team):
		outcome_str = "LOSE"
	var res_payload: Dictionary = {
		"outcome": outcome_str,
		"player_count": local_player_count,
		"exp_gain": int(self_row.get("exp_gain", 0)),
		"lucci_gain": int(self_row.get("lucci_reward", 0)),
		"leveled_up": bool(self_row.get("leveled_up", false)),
		"new_level": int(self_row.get("level", 1)),
		"rows": doc.player_rows,
	}
	if not mode_title.is_empty():
		res_payload["mode_title"] = mode_title
	open_result(res_payload)
	if not show_outcome_banner:
		if _outcome_holder != null:
			_outcome_holder.visible = false
		if _headline_lbl != null:
			_headline_lbl.visible = false
	if _board_view == null:
		_board_view = GameResultBoardView.new(img_lib)
		_board_view.position = Vector2(0.0, 96.0)
		add_child(_board_view)
	# Hide legacy duplicate rows/reward/levelup/button chrome when GameResultBoardView renders them
	if _summary_bg != null:
		_summary_bg.visible = false
	if _bottom_bg_img != null:
		_bottom_bg_img.visible = false
	if _pat_bg_img != null:
		_pat_bg_img.visible = false
	if _pat_detail_holder != null:
		_pat_detail_holder.visible = false
	if _btn_ok != null:
		_btn_ok.visible = false
	if _btn_replay != null:
		_btn_replay.visible = false
	if _rows_header != null:
		_rows_header.visible = false
	if _rows_box != null:
		_rows_box.visible = false
	if _reward_lbl != null:
		_reward_lbl.visible = false
	if _levelup_lbl != null:
		_levelup_lbl.visible = false
	if _reward_icon_img != null:
		_reward_icon_img.visible = false
	if _mode_badge_lbl != null:
		_mode_badge_lbl.visible = false
	for box_img in _lucky_box_imgs:
		if box_img != null:
			box_img.visible = false
	_board_view.set_document(doc, elapsed_ticks, local_player_count, mode_key)
	_board_view.visible = true


func open_result(payload: Dictionary) -> void:
	result_mode = int(payload.get("mode", EResultMode.MODE_NORMAL))
	_last_outcome = str(payload.get("outcome", "WIN")).to_upper()
	var mode_title: String = str(payload.get("mode_title", _mode_label(result_mode)))
	var exp_gain: int = int(payload.get("exp_gain", 0))
	var lucci_gain: int = int(payload.get("lucci_gain", 0))
	var leveled_up: bool = bool(payload.get("leveled_up", false))
	var new_level: int = int(payload.get("new_level", 1))
	_bonus_reward_tier = clampi(int(payload.get("bonus_reward_tier", 0)), 0, 6)
	_show_reward_boxes = bool(payload.get("show_reward_boxes", true))
	var rc: int = 0 if _last_outcome == "WIN" else (3 if _last_outcome == "DRAW" else 1)
	_reward_dlg_model = GameResultRewardDlg.new(0, {
		"result_code": int(payload.get("result_code", rc)),
		"player_count": int(payload.get("player_count", 1)),
	})

	if img_lib != null:
		var bg: CAImageResource = img_lib.load_sprite_candidates(_bg_candidates_for_mode(result_mode))
		_apply_dialog_bg(bg)
		_bind_action_buttons()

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

	if _summary_bg != null:
		_summary_bg.visible = not _show_reward_boxes
	if _bottom_bg_img != null and not _show_reward_boxes:
		_bottom_bg_img.visible = false
	elif _bottom_bg_img != null and _bottom_bg_img.image_res != null and _bottom_bg_img.image_res.is_valid():
		_bottom_bg_img.visible = true
	if _pat_bg_img != null:
		if not _show_reward_boxes and img_lib != null:
			var pat_res: CAImageResource = img_lib.load_sprite_candidates(["Game/PatResultDlg_1p", "Game/PatResultDlg"])
			if pat_res != null and pat_res.is_valid():
				_pat_bg_img.set_fit_size(Vector2(428.0, 94.0))
				_pat_bg_img.bind_image(pat_res, Vector2(66.0, 326.0), true, false)
				_pat_bg_img.set_frame(0)
				_pat_bg_img.visible = true
			else:
				_pat_bg_img.visible = false
		else:
			_pat_bg_img.visible = false
	if _pat_detail_holder != null:
		_pat_detail_holder.visible = not _show_reward_boxes
	if _pat_exp_lbl != null:
		_pat_exp_lbl.text = "EXP   %04.1f%%\nPREMIUM EXP+\nTHÚ CƯNG 100%%" % minf(float(exp_gain), 100.0)
	if _pat_lucci_lbl != null:
		_pat_lucci_lbl.text = "VÀNG  %06d\nPREMIUM VÀNG+" % lucci_gain
	if _reward_icon_img != null:
		_reward_icon_img.visible = _show_reward_boxes
	if _reward_lbl != null:
		_reward_lbl.visible = _show_reward_boxes
	if _rows_header != null:
		_rows_header.position = Vector2(102.0, 66.0 if _show_reward_boxes else 118.0)
	if _rows_box != null:
		_rows_box.position = Vector2(102.0, 88.0 if _show_reward_boxes else 140.0)
	if _btn_ok != null:
		_btn_ok.visible = _show_reward_boxes
	if _btn_replay != null:
		_btn_replay.visible = _show_reward_boxes
	if _mode_badge_lbl != null:
		_mode_badge_lbl.visible = _show_reward_boxes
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
		EResultMode.MODE_MONSTER2:
			# @c_ref: sub_524976 (0xC29398 MonsterSeason2/UI_Mon2Result_BG0), sub_525C72 (MonsterSeason2/UI_Mon2Result_BG)
			return ["MonsterSeason2/UI_Mon2Result_BG0", "MonsterSeason2/UI_Mon2Result_BG", "Game/RewResultDlg01_1p"]
		_:
			return ["Game/RewResultDlg01_1p", "Game/RewResultDlg01", "AIBattle/Dlg_Result_Back", "Antarctic/Result_back"]


func _refresh_result_sprites() -> void:
	var out_res: CAImageResource = null
	if img_lib != null:
		var out_cands: Array[String] = ["Game/Win", "Game/Perfect"]
		if _last_outcome == "DRAW":
			out_cands = ["Game/Draw", "Game/Tie"]
		elif _last_outcome != "WIN":
			out_cands = ["Game/Lose", "RPG/RPG_Result_Lose"]
		out_res = img_lib.load_sprite_candidates(out_cands)

	if _outcome_holder != null:
		_outcome_holder.visible = _show_reward_boxes
		for g: CACtrlImage in _outcome_glyphs:
			g.visible = false
		if not _show_reward_boxes:
			if _headline_lbl != null:
				_headline_lbl.visible = false
		elif out_res != null and out_res.is_valid():
			var fcnt: int = maxi(out_res.get_frame_count(), 1)
			while _outcome_glyphs.size() < fcnt:
				var g_new := CACtrlImage.new(8520 + _outcome_glyphs.size(), Vector2.ZERO, Vector2.ZERO)
				g_new.use_frame_offset = false
				_outcome_holder.add_child(g_new)
				_outcome_glyphs.append(g_new)
			var gap: float = 4.0
			var total_w: float = 0.0
			var max_h: float = 0.0
			var frame_sizes: Array[Vector2] = []
			for i in range(fcnt):
				var fsz: Vector2 = out_res.get_frame_size(i)
				if fsz == Vector2.ZERO:
					fsz = Vector2(36.0, 44.0)
				frame_sizes.append(fsz)
				total_w += fsz.x
				if i > 0:
					total_w += gap
				max_h = maxf(max_h, fsz.y)
			var cur_x: float = (RESULT_PANEL_SIZE.x - total_w) * 0.5
			for i in range(fcnt):
				var g_ctrl: CACtrlImage = _outcome_glyphs[i]
				var fsz: Vector2 = frame_sizes[i]
				var gy: float = 12.0 + (max_h - fsz.y) * 0.5
				g_ctrl.set_fit_size(Vector2.ZERO)
				g_ctrl.bind_image(out_res, Vector2(cur_x, gy), true, false)
				g_ctrl.set_frame(i)
				g_ctrl.visible = true
				cur_x += fsz.x + gap
			_outcome_img = _outcome_glyphs[0] if not _outcome_glyphs.is_empty() else null
			if _headline_lbl != null:
				_headline_lbl.visible = false
		else:
			if _headline_lbl != null:
				_headline_lbl.visible = true
	var bar_res: CAImageResource = img_lib.load_sprite_candidates(["Game/ResultInfoBar"]) if img_lib != null else null
	var has_hdr_bar: bool = (bar_res != null and bar_res.is_valid())
	if _header_bar_img != null:
		if has_hdr_bar:
			_header_bar_img.set_fit_size(RESULT_ROW_SIZE)
			_header_bar_img.bind_image(bar_res, Vector2.ZERO, true, false)
			_header_bar_img.set_frame(0)
			_header_bar_img.visible = true
		else:
			_header_bar_img.bind_image(null)
			_header_bar_img.visible = false
	for h_lbl: CACtrlLabel in _header_fallback_labels:
		h_lbl.visible = not has_hdr_bar
	if img_lib != null and _reward_icon_img != null:
		var rew_cands: Array[String] = ["Game/CoinEffImg", "Game/LucciPocketEffect"]
		if _bonus_reward_tier > 0:
			rew_cands = ["Game/Icon_BigReward01", "Game/CoinEffImg"]
		_reward_icon_img.bind_sprite(img_lib, rew_cands, Vector2(180.0, 276.0), false, Vector2(28.0, 28.0), false)
	if img_lib != null and _lucky_box_imgs.size() == GameResultRewardDlg.REWARD_BOX_COUNT:
		var box_tpl: String = _reward_dlg_model.get_lucky_reward_sprite() if _reward_dlg_model != null else "Item/LuckyReward01"
		var show_boxes: bool = (_show_reward_boxes and _last_outcome == "WIN" and result_mode != EResultMode.MODE_NORMAL and not box_tpl.is_empty())
		for bi: int in range(GameResultRewardDlg.REWARD_BOX_COUNT):
			var bimg: CACtrlImage = _lucky_box_imgs[bi]
			if show_boxes:
				# 5 chests matching sub_9DC18E(this + 117, 784, 5, sub_6FC015) centered inside 560px dialog
				var bx: float = 86.0 + float(bi) * 81.0
				bimg.bind_sprite(img_lib, [box_tpl], Vector2(bx, 310.0), true, Vector2(63.0, 65.0), false)
				bimg.set_frame(0)
				bimg.visible = true
			else:
				bimg.visible = false


func _populate_rows(rows: Array) -> void:
	_last_rows = rows.duplicate()
	if _rows_box == null:
		return
	for ch: Node in _rows_box.get_children():
		ch.queue_free()
	for i in range(mini(rows.size(), 8)):
		var r: Dictionary = rows[i] as Dictionary if rows[i] is Dictionary else {}
		var is_self: bool = bool(r.get("is_self", i == 0))
		var col: Color = Color(1.0, 0.92, 0.28) if is_self else Color.WHITE

		var row_ctrl := Control.new()
		row_ctrl.name = "ResultRow_%d" % i
		row_ctrl.custom_minimum_size = RESULT_ROW_SIZE
		row_ctrl.size = RESULT_ROW_SIZE
		row_ctrl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if not _show_reward_boxes:
			var rbg := ColorRect.new()
			rbg.color = Color(0.18, 0.56, 0.88, 0.86) if is_self else Color(0.10, 0.30, 0.52, 0.78)
			rbg.position = Vector2(0.0, 0.0)
			rbg.size = RESULT_ROW_SIZE
			rbg.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row_ctrl.add_child(rbg)

		# Aligned strictly beneath Game/ResultInfoBar (356x18): NHÂN VẬT | BẬT | CỨU | EXP | VÀNG
		_add_row_cell(row_ctrl, 8560 + i * 5 + 0, str(r.get("name", "Player %d" % (i + 1))), Rect2(8.0, 0.0, 128.0, 18.0), col, HORIZONTAL_ALIGNMENT_LEFT, true)
		_add_row_cell(row_ctrl, 8560 + i * 5 + 1, "%d" % int(r.get("kills", 0)), Rect2(142.0, 0.0, 40.0, 18.0), col, HORIZONTAL_ALIGNMENT_CENTER)
		_add_row_cell(row_ctrl, 8560 + i * 5 + 2, "%d" % int(r.get("rescues", r.get("bonus", 0))), Rect2(188.0, 0.0, 40.0, 18.0), col, HORIZONTAL_ALIGNMENT_CENTER)
		_add_row_cell(row_ctrl, 8560 + i * 5 + 3, "+%d" % int(r.get("exp", 0)), Rect2(236.0, 0.0, 56.0, 18.0), col, HORIZONTAL_ALIGNMENT_RIGHT)
		_add_row_cell(row_ctrl, 8560 + i * 5 + 4, "+%d" % int(r.get("lucci", 0)), Rect2(298.0, 0.0, 54.0, 18.0), col, HORIZONTAL_ALIGNMENT_RIGHT)
		_rows_box.add_child(row_ctrl)


func _add_row_cell(
	parent: Control,
	cid: int,
	txt: String,
	rect: Rect2,
	col: Color,
	h_align: int,
	clip_txt: bool = false
) -> CACtrlLabel:
	var lbl := CACtrlLabel.new(cid, txt, rect.position)
	lbl.size = rect.size
	lbl.clip_text = clip_txt
	lbl.apply_outline_style(11, col, Color(0.0, 0.0, 0.0), 1, h_align, VERTICAL_ALIGNMENT_CENTER)
	parent.add_child(lbl)
	return lbl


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
	_summary_bg = ColorRect.new()
	_summary_bg.color = Color(0.05, 0.14, 0.24, 0.58)
	_summary_bg.position = Vector2(24.0, 102.0)
	_summary_bg.size = Vector2(512.0, 336.0)
	_summary_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_summary_bg.visible = false
	add_child(_summary_bg)

	_pat_bg_img = CACtrlImage.new(8518, Vector2(66.0, 326.0), Vector2(428.0, 94.0))
	_pat_bg_img.use_frame_offset = false
	_pat_bg_img.visible = false
	add_child(_pat_bg_img)

	_pat_detail_holder = Control.new()
	_pat_detail_holder.position = Vector2(66.0, 326.0)
	_pat_detail_holder.size = Vector2(428.0, 94.0)
	_pat_detail_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pat_detail_holder.visible = false
	add_child(_pat_detail_holder)

	_pat_exp_lbl = CACtrlLabel.new(8548, "")
	_pat_exp_lbl.position = Vector2(108.0, 10.0)
	_pat_exp_lbl.size = Vector2(162.0, 74.0)
	_pat_exp_lbl.apply_outline_style(11, Color(0.95, 0.98, 1.0), Color.BLACK, 1, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_TOP)
	_pat_detail_holder.add_child(_pat_exp_lbl)

	_pat_lucci_lbl = CACtrlLabel.new(8549, "")
	_pat_lucci_lbl.position = Vector2(278.0, 10.0)
	_pat_lucci_lbl.size = Vector2(142.0, 74.0)
	_pat_lucci_lbl.apply_outline_style(11, Color(1.0, 0.92, 0.42), Color.BLACK, 1, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_TOP)
	_pat_detail_holder.add_child(_pat_lucci_lbl)

	_bottom_bg_img = CACtrlImage.new(8519, Vector2(0.0, 283.0), Vector2(560.0, 161.0))
	_bottom_bg_img.visible = false
	add_child(_bottom_bg_img)

	_outcome_holder = Control.new()
	_outcome_holder.name = "OutcomeHolder"
	_outcome_holder.position = Vector2.ZERO
	_outcome_holder.size = Vector2(RESULT_PANEL_SIZE.x, 76.0)
	_outcome_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_outcome_holder)

	_headline_lbl = CACtrlLabel.new(8521, "")
	_headline_lbl.position = Vector2(120.0, 16.0)
	_headline_lbl.size = Vector2(320.0, 40.0)
	_headline_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_headline_lbl.apply_title_style(24, Color(1.0, 0.90, 0.22), HORIZONTAL_ALIGNMENT_CENTER)
	add_child(_headline_lbl)

	_mode_badge_lbl = CACtrlLabel.new(8522, "")
	_mode_badge_lbl.position = Vector2(404.0, 12.0)
	_mode_badge_lbl.size = Vector2(142.0, 22.0)
	_mode_badge_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_mode_badge_lbl.apply_title_style(11, Color(0.92, 0.98, 1.0), HORIZONTAL_ALIGNMENT_RIGHT)
	add_child(_mode_badge_lbl)

	_rows_header = Control.new()
	_rows_header.name = "RowsHeader"
	_rows_header.position = Vector2(102.0, 66.0)
	_rows_header.size = RESULT_ROW_SIZE
	_rows_header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_rows_header)
	_header_bar_img = CACtrlImage.new(8529, Vector2.ZERO, RESULT_ROW_SIZE)
	_header_bar_img.use_frame_offset = false
	_header_bar_img.visible = false
	_rows_header.add_child(_header_bar_img)
	_header_fallback_labels.clear()
	var hdr_col := Color(0.84, 0.94, 1.0)
	_header_fallback_labels.append(_add_row_cell(_rows_header, 8530, "NHÂN VẬT", Rect2(8.0, 0.0, 128.0, 18.0), hdr_col, HORIZONTAL_ALIGNMENT_LEFT))
	_header_fallback_labels.append(_add_row_cell(_rows_header, 8531, "BẬT", Rect2(142.0, 0.0, 40.0, 18.0), hdr_col, HORIZONTAL_ALIGNMENT_CENTER))
	_header_fallback_labels.append(_add_row_cell(_rows_header, 8532, "CỨU", Rect2(188.0, 0.0, 40.0, 18.0), hdr_col, HORIZONTAL_ALIGNMENT_CENTER))
	_header_fallback_labels.append(_add_row_cell(_rows_header, 8533, "EXP", Rect2(236.0, 0.0, 56.0, 18.0), hdr_col, HORIZONTAL_ALIGNMENT_RIGHT))
	_header_fallback_labels.append(_add_row_cell(_rows_header, 8534, "VÀNG", Rect2(298.0, 0.0, 54.0, 18.0), hdr_col, HORIZONTAL_ALIGNMENT_RIGHT))

	_rows_box = VBoxContainer.new()
	_rows_box.position = Vector2(102.0, 88.0)
	_rows_box.size = Vector2(356.0, 180.0)
	_rows_box.add_theme_constant_override("separation", 4)
	add_child(_rows_box)

	_levelup_lbl = CACtrlLabel.new(8524, "")
	_levelup_lbl.position = Vector2(28.0, 294.0)
	_levelup_lbl.size = Vector2(504.0, 22.0)
	_levelup_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_levelup_lbl.visible = false
	_levelup_lbl.apply_title_style(13, Color(1.0, 0.92, 0.28), HORIZONTAL_ALIGNMENT_CENTER)
	add_child(_levelup_lbl)

	_reward_icon_img = CACtrlImage.new(8526, Vector2(180.0, 276.0), Vector2(28.0, 28.0))
	add_child(_reward_icon_img)

	_lucky_box_imgs.clear()
	for bi: int in range(GameResultRewardDlg.REWARD_BOX_COUNT):
		var box_img := CACtrlImage.new(8540 + bi, Vector2(86.0 + float(bi) * 81.0, 310.0), Vector2(63.0, 65.0))
		box_img.use_frame_offset = false
		box_img.visible = false
		add_child(box_img)
		_lucky_box_imgs.append(box_img)

	_reward_lbl = CACtrlLabel.new(8527, "")
	_reward_lbl.position = Vector2(214.0, 280.0)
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
