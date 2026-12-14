# @orig_class: CRankDlg, CLadderManager, CLadderInfo, CLadderSeasonInfo, CCreateLadderDlg, CCheckLadderRestrict, CSeasonLadderWnd, CSeasonWinningWnd, CConfusedFightRankingDlg, CFishingRankingDialog, CFishingLaterRankDialog, COlympicGroupRankWnd, COlympicRankQuestWnd, CSpecialTournamentMatchTableElim, CSpecialTournamentMatchTableFinal, CMonSeason2GUI, CMonSeason2GUI1P, CMonSeason2GUI2P, CMonSeason2HpUI, CMonSeasonBossHP, CMon2SeasonPortraitWnd
# @port_phase: P5_SOCIAL_MODES
class_name RankingLadderWndView
extends CAUIPanel

# Unified Crazy Arcade Ranking, Season Ladder, Tournament Bracket & Monster Season 2 Boss HUD mirroring:
#   - CRankDlg / CSeasonLadderWnd / CSeasonWinningWnd / CLadderManager / CCreateLadderDlg
#   - CConfusedFightRankingDlg / CFishingRankingDialog / COlympicGroupRankWnd
#   - CSpecialTournamentMatchTableElim / Final
#   - CMonSeason2GUI / CMonSeason2HpUI / CMonSeasonBossHP / CMon2SeasonPortraitWnd

signal ladder_match_requested
signal dialog_closed

const CMD_QUEUE_LADDER: int = 9851
const CMD_CLOSE: int = 9852

const LADDER_ROWS: Array = [
	{"rank": 1, "name": "KhòKhòPro", "tier": "Thách Đấu", "pts": 2480, "wins": 142},
	{"rank": 2, "name": "BóngNướcVN", "tier": "Cao Thủ", "pts": 2210, "wins": 118},
	{"rank": 3, "name": "BéBỏng99", "tier": "Kim Cương", "pts": 1985, "wins": 96},
	{"rank": 4, "name": "MậtNgọt", "tier": "Bạch Kim", "pts": 1760, "wins": 84},
	{"rank": 5, "name": "test01", "tier": "Vàng", "pts": 1520, "wins": 62},
]

var ctx: AppContext = null
var img_lib: CAImageLib = null
var boss_hp_ratio: float = 0.78

var _frame: PanelContainer = null
var _body: PanelContainer = null
var _tabs: CACtrlTab = null
var _rank_badge_img: CACtrlImage = null
var _boss_icon_img: CACtrlImage = null
var _rank_list: CACtrlListCombo = null
var _bracket_lbl: CACtrlLabel = null
var _boss_hp_bar: CACtrlBarSlider = null
var _status_lbl: CACtrlLabel = null


func _init() -> void:
	super._init(9850, Vector2(96.0, 68.0), Vector2(608.0, 460.0))
	visible = false
	draw_fallback_frame = false
	_build_ui()
	command_received.connect(_on_command)


func bind_context(p_ctx: AppContext, p_img_lib: CAImageLib) -> void:
	ctx = p_ctx
	img_lib = p_img_lib
	if img_lib != null:
		var bg: CAImageResource = img_lib.load_sprite_candidates([
			"ConfusedFight/RankingBG",
			"Ladder/Ladder_loadingStage",
			"FishingObjects/FishingRankingDlg",
		])
		if bg != null and bg.is_valid():
			set_bg_image(bg)
		if _rank_badge_img != null:
			_rank_badge_img.bind_sprite(img_lib, [
				"Ladder/Big_LD",
				"BnbOlympic/Olympic_RaceRankMark",
				"Ladder/Small_LD",
			], Vector2.ZERO)
		if _boss_icon_img != null:
			_boss_icon_img.bind_sprite(img_lib, [
				"Game/Bg_BossGage",
				"Game/Mst_H_Down",
			], Vector2.ZERO)
		CAUISkinRegistry.bind_tree_buttons(self, img_lib, {
			CMD_QUEUE_LADDER: "lobby_quick",
			CMD_CLOSE: "common_close",
		})
	if has_valid_bg_sprite():
		if _frame != null:
			_frame.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.0, 0.0, 0.0, 0.0), Color(0.0, 0.0, 0.0, 0.0), 0, 0, 10, 10, 0))
		if _body != null:
			CAOrigUI.style_inner_panel(_body, Color(0.95, 0.99, 1.0, 0.76))


func open_ranking(tab_idx: int = 0) -> void:
	if _tabs != null:
		_tabs.select_tab(tab_idx, false)
	visible = true
	move_spring_to(Vector2(96.0, 68.0), Vector2(96.0, 42.0))


func close_dialog() -> void:
	visible = false
	dialog_closed.emit()


func set_monster2_boss_hp(ratio: float) -> void:
	boss_hp_ratio = clampf(ratio, 0.0, 1.0)
	if _boss_hp_bar != null:
		_boss_hp_bar.set_bar_value(boss_hp_ratio * 100.0, false)


func _build_ui() -> void:
	_frame = PanelContainer.new()
	_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	CAOrigUI.style_dialog_panel(_frame)
	add_child(_frame)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	_frame.add_child(vb)

	vb.add_child(CAOrigUI.make_dialog_header("BẢNG XẾP HẠNG, ĐẤU HẠNG & GIẢI ĐẤU (CRankDlg / CLadder)", Callable(self, "close_dialog")))

	_tabs = CACtrlTab.new(9860, Vector2.ZERO, Vector2(584.0, 30.0))
	_tabs.default_tab_size = Vector2(186.0, 28.0)
	vb.add_child(_tabs)

	_body = PanelContainer.new()
	_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(_body)
	vb.add_child(_body)

	# Tab 0: Season Ladder / Winning / Olympic / Fishing Rankings
	var p_rk := VBoxContainer.new()
	p_rk.add_theme_constant_override("separation", 8)
	_body.add_child(p_rk)

	var rk_hdr := HBoxContainer.new()
	rk_hdr.add_theme_constant_override("separation", 8)
	p_rk.add_child(rk_hdr)

	_rank_badge_img = CACtrlImage.new(9858, Vector2.ZERO, Vector2(36.0, 36.0))
	_rank_badge_img.set_playing(true, true)
	rk_hdr.add_child(_rank_badge_img)

	var rk_lbl := CACtrlLabel.new(9859, "Bảng xếp hạng Đấu Hạng mùa hiện tại (CLadderManager / CSeasonLadderWnd):")
	rk_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_label_body(rk_lbl, 12, CAOrigUI.COL_TEXT_NAVY)
	rk_hdr.add_child(rk_lbl)

	_rank_list = CACtrlListCombo.new(9861, CACtrlListCombo.EListMode.MODE_LISTBOX, Vector2(560.0, 158.0))
	for raw in LADDER_ROWS:
		var r: Dictionary = raw as Dictionary
		_rank_list.add_entry("#%d  %s — [%s]  %d điểm  (%d thắng)" % [
			int(r.get("rank", 1)), str(r.get("name", "")), str(r.get("tier", "")),
			int(r.get("pts", 0)), int(r.get("wins", 0))
		])
	_rank_list.select_entry(0)
	p_rk.add_child(_rank_list)

	var btn_q := CACtrlButton.new(CMD_QUEUE_LADDER, Vector2.ZERO)
	btn_q.bind_sprite(null, [], Vector2.ZERO, "TÌM TRẬN ĐẤU HẠNG", Vector2(180.0, 32.0), "gold", false)
	btn_q.command_triggered.connect(_on_command)
	p_rk.add_child(btn_q)

	# Tab 1: Special Tournament Bracket (Elim / Final)
	var p_br := VBoxContainer.new()
	p_br.visible = false
	p_br.add_theme_constant_override("separation", 8)
	_body.add_child(p_br)

	_bracket_lbl = CACtrlLabel.new(9863, "SƠ ĐỒ GIẢI ĐẤU ĐẶC BIỆT (CSpecialTournamentMatchTable):\n\n[Tứ kết 1] KhòKhòPro (2) vs MậtNgọt (0)\n[Tứ kết 2] BóngNướcVN (2) vs BéBỏng99 (1)\n[Chung kết] KhòKhòPro vs BóngNướcVN — Đang chờ thi đấu!")
	_bracket_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CAOrigUI.style_label_body(_bracket_lbl, 12, CAOrigUI.COL_TEXT_NAVY)
	p_br.add_child(_bracket_lbl)

	# Tab 2: Monster Season 2 Boss HP HUD preview (CMonSeason2GUI / CMonSeasonBossHP)
	var p_m2 := VBoxContainer.new()
	p_m2.visible = false
	p_m2.add_theme_constant_override("separation", 10)
	_body.add_child(p_m2)

	var m2_row := HBoxContainer.new()
	m2_row.add_theme_constant_override("separation", 8)
	p_m2.add_child(m2_row)

	_boss_icon_img = CACtrlImage.new(9864, Vector2.ZERO, Vector2(44.0, 34.0))
	_boss_icon_img.set_playing(true, true)
	m2_row.add_child(_boss_icon_img)

	var m2_lbl := CACtrlLabel.new(9865, "Giao diện Boss Monster Season 2 (CMonSeason2GUI / CMonSeasonBossHP):")
	m2_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_label_body(m2_lbl, 12, CAOrigUI.COL_TEXT_NAVY)
	m2_row.add_child(m2_lbl)

	_boss_hp_bar = CACtrlBarSlider.new(9862, CACtrlBarSlider.EBarMode.MODE_PROGRESS, Vector2(540.0, 22.0))
	_boss_hp_bar.fill_color = Color(0.92, 0.20, 0.18, 0.98)
	_boss_hp_bar.show_percent_text = true
	_boss_hp_bar.set_bar_value(boss_hp_ratio * 100.0, false)
	p_m2.add_child(_boss_hp_bar)

	_tabs.add_tab("Xếp Hạng Mùa", null, [], p_rk)
	_tabs.add_tab("Giải Đấu", null, [], p_br)
	_tabs.add_tab("Monster S2 HUD", null, [], p_m2)

	_status_lbl = CACtrlLabel.new(9866, "Mùa giải Đấu Hạng hiện tại: Season 1 — Cấp độ mở khóa: Lv.1")
	CAOrigUI.style_label_body(_status_lbl, 11, Color(1.0, 0.96, 0.78))
	vb.add_child(_status_lbl)

	var btn_close := CACtrlButton.new(CMD_CLOSE, Vector2.ZERO)
	btn_close.bind_sprite(null, [], Vector2.ZERO, "ĐÓNG", Vector2(110.0, 30.0), "blue", false)
	btn_close.command_triggered.connect(_on_command)
	vb.add_child(btn_close)


func _on_command(cid: int) -> void:
	if cid == CMD_CLOSE:
		close_dialog()
	elif cid == CMD_QUEUE_LADDER:
		close_dialog()
		ladder_match_requested.emit()
