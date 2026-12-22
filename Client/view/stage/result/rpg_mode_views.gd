# @orig_class: CRPGStageMap, CRPGMainSheetView, CRPGIntroDlg, CRPGMyInfoDlg, CRPGUserInfoDlg, CRPGQuestDlg, CRPGSkillListDescDlg, CZombieBoosterGaugeUI
# @port_phase: P3_5_RESULT_MODES
class_name RpgModeViews
extends CAUIPanel

# Unified Crazy Arcade RPG Mode Sheets & Zombie Booster Gauge UI mirroring:
#   - CRPGStageMap (world chapter/node selector)
#   - CRPGMainSheetView / CRPGIntroDlg / CRPGMyInfoDlg / CRPGUserInfoDlg
#   - CRPGQuestDlg (active RPG quests & rewards) + CRPGSkillListDescDlg (skill guide)
#   - CZombieBoosterGaugeUI (Zombie mode booster charge meter)

signal rpg_stage_selected(chapter_id: int, stage_name: String)
signal rpg_quest_claimed(quest_id: String)
signal zombie_booster_activated
signal dialog_closed

const CMD_LAUNCH_STAGE: int = 8701
const CMD_CLAIM_QUEST: int = 8702
const CMD_CLOSE: int = 8703
const CMD_ZOMBIE_BOOST: int = 8704

const RPG_CHAPTERS: Array = [
	{"id": 1, "name": "Ch.1 — Rừng Bong Bóng", "req_lv": 1, "boss": "Vua Hải Tặc Mini"},
	{"id": 2, "name": "Ch.2 — Hang Băng Bắc Cực", "req_lv": 5, "boss": "Gấu Tuyết Khổng Lồ"},
	{"id": 3, "name": "Ch.3 — Pháo Đài Golem", "req_lv": 10, "boss": "Đại Tướng Golem"},
	{"id": 4, "name": "Ch.4 — Thành Phố Zombie", "req_lv": 15, "boss": "Chúa Tể Zombie"},
]

const RPG_QUESTS: Array = [
	{"id": "q_forest_10", "label": "[Q1] Tiêu diệt 10 quái vật Rừng Bong Bóng — Thưởng: 500 Lucci"},
	{"id": "q_snow_boss", "label": "[Q2] Hạ gục Gấu Tuyết Khổng Lồ — Thưởng: 1200 Lucci + 200 EXP"},
	{"id": "q_zombie_120", "label": "[Q3] Sống sót 120 giây chế độ Zombie — Thưởng: 1500 Lucci"},
]

var ctx: AppContext = null
var img_lib: CAImageLib = null
var selected_chapter: int = 1
var selected_quest_idx: int = 0
var zombie_booster_pct: float = 100.0
var _has_orig_bg: bool = false

var _frame: PanelContainer = null
var _body: PanelContainer = null
var _tabs: CACtrlTab = null
var _chapter_preview_img: CACtrlImage = null
var _chapter_list: CACtrlListCombo = null
var _chapter_desc: CACtrlLabel = null
var _hero_portrait_img: CACtrlImage = null
var _hero_slot_view: CAGameSlotView = null
var _my_info_lbl: CACtrlLabel = null
var _quest_icon_img: CACtrlImage = null
var _quest_list: CACtrlListCombo = null
var _skill_desc_lbl: CACtrlLabel = null
var _zombie_icon_img: CACtrlImage = null
var _z_lbl: CACtrlLabel = null
var _zombie_gauge: CACtrlBarSlider = null
var _btn_boost: CACtrlButton = null

var rpg_my_info_sim: RPGMyInfoDlg = RPGMyInfoDlg.new()
var rpg_user_info_sim: RPGUserInfoDlg = RPGUserInfoDlg.new()


func _init() -> void:
	super._init(8700, Vector2(100.0, 68.0), Vector2(600.0, 460.0))
	visible = false
	draw_fallback_frame = false
	_build_ui()
	command_received.connect(_on_command)


func bind_context(p_ctx: AppContext, p_img_lib: CAImageLib) -> void:
	ctx = p_ctx
	img_lib = p_img_lib
	_has_orig_bg = false
	if img_lib != null:
		_has_orig_bg = apply_dialog_bg_skin(img_lib, "rpg")
		if not _has_orig_bg:
			var bg: CAImageResource = img_lib.load_sprite_candidates(["RPG/CAStage", "RPG/CAStagePrepare", "RPGMyInfo/RPG_MP_Stage"])
			if bg != null and bg.is_valid():
				set_bg_image(bg)
				_has_orig_bg = true
		CAUISkinRegistry.bind_tree_buttons(self, img_lib, {
			CMD_LAUNCH_STAGE: "rpg_accept",
			CMD_CLAIM_QUEST: "rpg_reward",
			CMD_ZOMBIE_BOOST: "common_ok",
			CMD_CLOSE: "rpg_close",
		})
		if _chapter_preview_img != null:
			_chapter_preview_img.bind_sprite(img_lib, ["RPG/RPG_MiniMap_Img", "RPG/RPG_MiniMap_PossibleStage"], Vector2.ZERO, false, Vector2(150.0, 170.0), false)
		if _hero_portrait_img != null:
			_hero_portrait_img.bind_sprite(img_lib, ["RPG/RPG_IntroDlg_Hero_001", "RPG/RPG_PartyPortraitBg"], Vector2.ZERO, false, Vector2(130.0, 140.0), true)
		if _quest_icon_img != null:
			_quest_icon_img.bind_sprite(img_lib, ["RPG/RPG_QuestIcon", "RPG/RPG_Quest_Img"], Vector2.ZERO, false, Vector2(64.0, 64.0), false)
		if _zombie_icon_img != null:
			_zombie_icon_img.bind_sprite(img_lib, ["Game/ZombieImg", "Game/ZombieBoosterEffect"], Vector2.ZERO, false, Vector2(36.0, 36.0), true)
	if _frame != null:
		if _has_orig_bg:
			_frame.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		else:
			CAOrigUI.style_dialog_panel(_frame)
	if _body != null:
		if _has_orig_bg:
			_body.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.95, 0.98, 1.0, 0.80), Color(0.56, 0.78, 0.96, 0.90), 8, 1, 8, 8, 0))
		else:
			CAOrigUI.style_inner_panel(_body)
	_refresh_my_info()


func open_sheet(tab_index: int = 0) -> void:
	_refresh_my_info()
	if _tabs != null:
		_tabs.select_tab(tab_index, false)
	visible = true
	move_spring_to(Vector2(100.0, 68.0), Vector2(100.0, 42.0))


func close_sheet() -> void:
	visible = false
	dialog_closed.emit()


func set_zombie_booster_ratio(ratio: float) -> void:
	zombie_booster_pct = clampf(ratio * 100.0, 0.0, 100.0)
	if _zombie_gauge != null:
		_zombie_gauge.set_bar_value(zombie_booster_pct, false)
	if _btn_boost != null:
		_btn_boost.enable_btn(zombie_booster_pct >= 100.0)


func _refresh_my_info() -> void:
	var pname: String = ctx.player_name if ctx != null and not ctx.player_name.is_empty() else "BoomHero"
	var lvl: int = ctx.user_dynamic_info.level if (ctx != null and ctx.user_dynamic_info != null) else 1
	var exp_val: int = ctx.user_dynamic_info.exp if (ctx != null and ctx.user_dynamic_info != null) else 0
	var lucci: int = 5000
	if ctx != null and ctx.item_inventory != null:
		lucci = ctx.item_inventory.lucci_balance
	var char_id: int = ctx.selected_character_id if ctx != null else 0
	var loadout: Dictionary = ctx.get_active_cosmetic_loadout() if ctx != null else {}
	if rpg_my_info_sim != null:
		rpg_my_info_sim.set_rpg_stats(lvl, exp_val)
		if rpg_my_info_sim.game_slot != null:
			rpg_my_info_sim.game_slot.display_name = pname
			rpg_my_info_sim.game_slot.char_id = char_id
	if rpg_user_info_sim != null:
		rpg_user_info_sim.set_rpg_stats(lvl, exp_val)
		rpg_user_info_sim.target_nickname = pname
	if _hero_slot_view != null:
		_hero_slot_view.bind_slot(img_lib, null, char_id, loadout, pname, "myinfo", -1, lvl)
	if _my_info_lbl == null:
		return
	_my_info_lbl.text = "Nhân vật: %s\nCấp RPG: Lv.%d  |  Lucci: %d\nChỉ số cơ bản: ATK %d  •  DEF %d  •  SPD %d\nKỹ năng mở khóa: Power Up, Defense Up, Dodge, Confuse, Falling Nuclear" % [
		pname, lvl, lucci, 12 + lvl * 2, 10 + lvl * 2, 8 + lvl
	]


func _build_ui() -> void:
	_frame = PanelContainer.new()
	_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	CAOrigUI.style_dialog_panel(_frame)
	add_child(_frame)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	_frame.add_child(vb)

	vb.add_child(CAOrigUI.make_dialog_header("CHẾ ĐỘ RPG & ZOMBIE BOOSTER", Callable(self, "close_sheet")))

	_tabs = CACtrlTab.new(8710, Vector2.ZERO, Vector2(576.0, 30.0))
	_tabs.default_tab_size = Vector2(134.0, 28.0)
	vb.add_child(_tabs)

	_body = PanelContainer.new()
	_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(_body)
	vb.add_child(_body)

	# Page 0: CRPGStageMap + CRPGIntroDlg
	var p_map := VBoxContainer.new()
	p_map.add_theme_constant_override("separation", 6)
	_body.add_child(p_map)

	var map_hb := HBoxContainer.new()
	map_hb.add_theme_constant_override("separation", 8)
	p_map.add_child(map_hb)

	_chapter_preview_img = CACtrlImage.new(8730, Vector2.ZERO, Vector2(150.0, 170.0))
	_chapter_preview_img.custom_minimum_size = Vector2(150.0, 170.0)
	_chapter_preview_img.fallback_fill = Color(0.10, 0.24, 0.44, 0.35)
	_chapter_preview_img.fallback_border = Color(0.45, 0.72, 0.96, 0.75)
	map_hb.add_child(_chapter_preview_img)

	_chapter_list = CACtrlListCombo.new(8711, CACtrlListCombo.EListMode.MODE_LISTBOX, Vector2(390.0, 170.0))
	_chapter_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for raw in RPG_CHAPTERS:
		var ch: Dictionary = raw as Dictionary
		_chapter_list.add_entry("%s (Yêu cầu Lv.%d — Boss: %s)" % [
			str(ch.get("name", "")),
			int(ch.get("req_lv", 1)),
			str(ch.get("boss", "")),
		])
	_chapter_list.item_selected.connect(_on_chapter_selected)
	_chapter_list.select_entry(0)
	map_hb.add_child(_chapter_list)

	_chapter_desc = CACtrlLabel.new(8731, "Chọn chương RPG trên bản đồ thế giới để bắt đầu chinh phục Boss.")
	_chapter_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_chapter_desc.apply_body_style(12, CAOrigUI.COL_TEXT_NAVY)
	p_map.add_child(_chapter_desc)

	var btn_go := CACtrlButton.new(CMD_LAUNCH_STAGE, Vector2.ZERO)
	btn_go.bind_sprite(null, [], Vector2.ZERO, "VÀO MÀN RPG NÀY", Vector2(170.0, 32.0), "gold", false)
	btn_go.command_triggered.connect(_on_command)
	p_map.add_child(btn_go)

	# Page 1: CRPGMyInfoDlg / CRPGUserInfoDlg / CRPGMainSheetView
	var p_info := HBoxContainer.new()
	p_info.visible = false
	p_info.add_theme_constant_override("separation", 10)
	_body.add_child(p_info)

	_hero_portrait_img = CACtrlImage.new(8732, Vector2.ZERO, Vector2(130.0, 140.0))
	_hero_portrait_img.custom_minimum_size = Vector2(130.0, 140.0)
	_hero_portrait_img.fallback_fill = Color(0.12, 0.28, 0.56, 0.35)
	_hero_portrait_img.fallback_border = Color(0.56, 0.80, 1.0, 0.75)
	p_info.add_child(_hero_portrait_img)

	_hero_slot_view = CAGameSlotView.new("myinfo", true, "bottom")
	p_info.add_child(_hero_slot_view)

	_my_info_lbl = CACtrlLabel.new(8733, "")
	_my_info_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_my_info_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_my_info_lbl.apply_body_style(13, CAOrigUI.COL_TEXT_NAVY)
	p_info.add_child(_my_info_lbl)

	# Page 2: CRPGQuestDlg
	var p_quest := VBoxContainer.new()
	p_quest.visible = false
	p_quest.add_theme_constant_override("separation", 6)
	_body.add_child(p_quest)

	var q_hb := HBoxContainer.new()
	q_hb.add_theme_constant_override("separation", 8)
	p_quest.add_child(q_hb)

	_quest_icon_img = CACtrlImage.new(8734, Vector2.ZERO, Vector2(64.0, 64.0))
	_quest_icon_img.custom_minimum_size = Vector2(64.0, 64.0)
	_quest_icon_img.fallback_fill = Color(0.96, 0.78, 0.24, 0.30)
	_quest_icon_img.fallback_border = Color(0.88, 0.62, 0.14, 0.75)
	q_hb.add_child(_quest_icon_img)

	_quest_list = CACtrlListCombo.new(8712, CACtrlListCombo.EListMode.MODE_LISTBOX, Vector2(470.0, 175.0))
	_quest_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for raw_q in RPG_QUESTS:
		var qd: Dictionary = raw_q as Dictionary
		_quest_list.add_entry(str(qd.get("label", "")))
	_quest_list.item_selected.connect(func(qidx: int, _txt: String) -> void: selected_quest_idx = qidx)
	_quest_list.select_entry(0)
	q_hb.add_child(_quest_list)

	var btn_claim := CACtrlButton.new(CMD_CLAIM_QUEST, Vector2.ZERO)
	btn_claim.bind_sprite(null, [], Vector2.ZERO, "NHẬN THƯỞNG NHIỆM VỤ", Vector2(200.0, 32.0), "green", false)
	btn_claim.command_triggered.connect(_on_command)
	p_quest.add_child(btn_claim)

	# Page 3: CRPGSkillListDescDlg + CZombieBoosterGaugeUI
	var p_skill := VBoxContainer.new()
	p_skill.visible = false
	p_skill.add_theme_constant_override("separation", 8)
	_body.add_child(p_skill)

	_skill_desc_lbl = CACtrlLabel.new(8735, "Danh sách kỹ năng RPG:\n• [Q] Power Up: Tăng lực nổ bom trong 8 giây.\n• [W] Defense Up: Tạo khiên chống 1 lần nổ bóng nước.\n• [E] Dodge: Tăng tốc độ di chuyển và né bẫy.\n• [R] Confuse: Làm đảo chiều di chuyển đối thủ.\n• [T] Big Snow Ball: Lăn cầu tuyết đẩy lùi quái.\n• [Y] Falling Nuclear: Triệu hồi mưa bom diện rộng.")
	_skill_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_skill_desc_lbl.apply_body_style(12, CAOrigUI.COL_TEXT_NAVY)
	p_skill.add_child(_skill_desc_lbl)

	var z_row := HBoxContainer.new()
	z_row.add_theme_constant_override("separation", 8)
	p_skill.add_child(z_row)

	_zombie_icon_img = CACtrlImage.new(8736, Vector2.ZERO, Vector2(36.0, 36.0))
	_zombie_icon_img.custom_minimum_size = Vector2(36.0, 36.0)
	_zombie_icon_img.fallback_fill = Color(0.56, 0.16, 0.78, 0.35)
	_zombie_icon_img.fallback_border = Color(0.84, 0.44, 1.0, 0.75)
	z_row.add_child(_zombie_icon_img)

	_z_lbl = CACtrlLabel.new(8737, "Zombie Booster:")
	_z_lbl.apply_body_style(12, Color(0.45, 0.10, 0.60))
	z_row.add_child(_z_lbl)

	_zombie_gauge = CACtrlBarSlider.new(8720, CACtrlBarSlider.EBarMode.MODE_PROGRESS, Vector2(220.0, 18.0))
	_zombie_gauge.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_zombie_gauge.fill_color = Color(0.76, 0.24, 0.96, 0.98)
	_zombie_gauge.show_percent_text = true
	_zombie_gauge.set_bar_value(zombie_booster_pct, false)
	z_row.add_child(_zombie_gauge)

	_btn_boost = CACtrlButton.new(CMD_ZOMBIE_BOOST, Vector2.ZERO)
	_btn_boost.bind_sprite(null, [], Vector2.ZERO, "KÍCH HOẠT", Vector2(104.0, 26.0), "gold", false)
	_btn_boost.command_triggered.connect(_on_command)
	z_row.add_child(_btn_boost)

	_tabs.add_tab("Bản đồ RPG", null, [], p_map)
	_tabs.add_tab("Thông tin NV", null, [], p_info)
	_tabs.add_tab("Nhiệm vụ RPG", null, [], p_quest)
	_tabs.add_tab("Kỹ năng & Zombie", null, [], p_skill)

	var btn_close := CACtrlButton.new(CMD_CLOSE, Vector2.ZERO)
	btn_close.bind_sprite(null, [], Vector2.ZERO, "ĐÓNG", Vector2(120.0, 30.0), "blue", false)
	btn_close.command_triggered.connect(_on_command)
	vb.add_child(btn_close)


func _on_chapter_selected(idx: int, _label_text: String) -> void:
	if idx >= 0 and idx < RPG_CHAPTERS.size():
		var ch: Dictionary = RPG_CHAPTERS[idx] as Dictionary
		selected_chapter = int(ch.get("id", 1))
		if _chapter_desc != null:
			_chapter_desc.text = "Đã chọn: %s — Boss: %s (Cấp đề xuất: Lv.%d)" % [
				str(ch.get("name", "")),
				str(ch.get("boss", "")),
				int(ch.get("req_lv", 1)),
			]
		if _chapter_preview_img != null and img_lib != null:
			var map_cands: Array[String] = ["RPG/RPG_MiniMap_Img", "RPG/RPG_MiniMap_PossibleStage"]
			if selected_chapter == 2:
				map_cands = ["RPG/RPG_MiniMap_NextStage", "RPG/RPG_MiniMap_Img"]
			elif selected_chapter == 3:
				map_cands = ["RPG/RPG_MiniMap_PossibleStage", "RPG/RPG_MiniMap_Img"]
			elif selected_chapter == 4:
				map_cands = ["Game/ZombieImg", "RPG/RPG_MiniMap_Img"]
			_chapter_preview_img.bind_sprite(img_lib, map_cands, Vector2.ZERO, false, Vector2(150.0, 170.0), false)


func _on_command(cid: int) -> void:
	if cid == CMD_CLOSE:
		close_sheet()
	elif cid == CMD_LAUNCH_STAGE:
		var cname: String = "Chapter %d" % selected_chapter
		for raw in RPG_CHAPTERS:
			var ch: Dictionary = raw as Dictionary
			if int(ch.get("id", 0)) == selected_chapter:
				cname = str(ch.get("name", cname))
				break
		close_sheet()
		rpg_stage_selected.emit(selected_chapter, cname)
	elif cid == CMD_CLAIM_QUEST:
		if selected_quest_idx >= 0 and selected_quest_idx < RPG_QUESTS.size():
			var qd: Dictionary = RPG_QUESTS[selected_quest_idx] as Dictionary
			rpg_quest_claimed.emit(str(qd.get("id", "")))
	elif cid == CMD_ZOMBIE_BOOST and zombie_booster_pct >= 100.0:
		set_zombie_booster_ratio(0.0)
		zombie_booster_activated.emit()
