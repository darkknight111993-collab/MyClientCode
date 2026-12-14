# @orig_class: CPrepareStage, CHiddenCatchPrepareStage, CHiddenCatchSinglePrepareStage, CPrepareStrategy, CPrepareStrategyDefault, CPrepareStrategyAIBattle, CPrepareStrategyBonusMap, CPrepareStrategyCAHero, CPrepareStrategyRPG, CPrepareStrategyStageClear, CPrepareStrategySuperFighter, CPrepareStrategyTutorial
# @port_phase: P3_3_LOBBY_PREPARE
class_name PrepareStageView
extends CAStageBaseView

# Authentic 800x600 Crazy Arcade Prepare Room Screen mirroring CPrepareStage + mode strategies.
# Supports all 3 original Prepare asset folders:
#   - Prepare/          (Normal, Monster, Ladder, Guild, AI Battle, SuperFighter, StageClear)
#   - Prepare_HC/       (Hidden Catch 1P / 4P)
#   - PraticePrepare/   (Practice / Tutorial — authentic original folder spelling)
# Plus RPG/CAStagePrepare & Bonus/BonusStage with RPG-specific button offsets from ca_part1.c.
# Zero-fallback discipline: never paints hand-drawn PanelContainer/StyleBoxFlat chrome when
# PNG assets are absent on disk; keeps readable outlined text and exact C hitboxes.

signal start_match_requested
signal leave_room_requested
signal open_map_select_requested
signal random_map_requested
signal mode_changed(mode_id: int)
signal char_selected(char_id: int)
signal char_random_requested
signal char_edit_slot_changed(edit_slot: int)
signal team_selected(team_id: int)
signal slot_clicked(slot_index: int)
signal slot_toggle_requested(slot_index: int)
signal slot_team_cycle_requested(slot_index: int)
signal pve_difficulty_selected(difficulty: int)
signal ai_tier_selected(tier: int)
signal practice_dummy_toggled
signal practice_level_changed(slot_index: int, delta: int)
signal open_meta_tab_requested(tab_idx: int)
signal prepare_chat_sent(channel: int, target: String, msg: String)
signal feature_dialog_requested(dialog_key: String)

const SLOT_X: Array[float] = [27.0, 133.0, 239.0, 345.0]
const SLOT_Y: Array[float] = [94.0, 239.0]
const CHAR_X: Array[float] = [487.0, 559.0, 631.0, 703.0]
const CHAR_Y: Array[float] = [113.0, 160.0, 207.0]
const AI_LV_X: Array[float] = [20.0, 88.0, 156.0, 224.0, 292.0]

const TEAM_COLORS: Array[Color] = [
	Color(0.86, 0.22, 0.18),
	Color(0.14, 0.46, 0.90),
	Color(0.84, 0.64, 0.06),
	Color(0.16, 0.66, 0.28),
	Color(0.56, 0.24, 0.82),
	Color(0.92, 0.46, 0.10),
	Color(0.88, 0.30, 0.60),
	Color(0.08, 0.64, 0.72),
]
const TEAM_SHORT: Array[String] = ["Đỏ", "X.D", "Vàng", "Lá", "Tím", "Cam", "Hồng", "Ngọc"]

const MODE_OPTIONS: Array[Dictionary] = [
	{"id": GameplayEnums.EGameMode.MODE_NORMAL, "label": "Thường (Cổ điển)"},
	{"id": GameplayEnums.EGameMode.MODE_SURVIVAL, "label": "Sinh tồn"},
	{"id": GameplayEnums.EGameMode.MODE_CAPTAIN, "label": "Bảo vệ Đội trưởng"},
	{"id": GameplayEnums.EGameMode.MODE_HEDGEHOG, "label": "Nhím xù lông"},
	{"id": GameplayEnums.EGameMode.MODE_TIME_BOMB, "label": "Bom Hẹn Giờ"},
	{"id": GameplayEnums.EGameMode.MODE_MONSTER, "label": "Săn Quái vật (Boss)"},
	{"id": GameplayEnums.EGameMode.MODE_MONSTER_SEASON2, "label": "Quái vật Mùa 2"},
	{"id": GameplayEnums.EGameMode.MODE_AI_BATTLE, "label": "Đấu Máy AI"},
	{"id": GameplayEnums.EGameMode.MODE_LADDER, "label": "Đấu Hạng (Ladder)"},
	{"id": GameplayEnums.EGameMode.MODE_RPG, "label": "Đột kích RPG"},
	{"id": GameplayEnums.EGameMode.MODE_IAM_BOSS, "label": "Ta là Trùm (Boss)"},
	{"id": GameplayEnums.EGameMode.MODE_CONFUSED_FIGHT, "label": "Loạn chiến (SuperFighter)"},
	{"id": GameplayEnums.EGameMode.MODE_ZOMBIE, "label": "Đại dịch Zombie"},
	{"id": GameplayEnums.EGameMode.MODE_SNOWBALL_FIGHT, "label": "Ném bóng tuyết"},
	{"id": GameplayEnums.EGameMode.MODE_GOLD_FLAG, "label": "Cướp Cờ Vàng"},
	{"id": GameplayEnums.EGameMode.MODE_HIDDEN_CATCH, "label": "Tìm điểm khác (4P)"},
	{"id": GameplayEnums.EGameMode.MODE_HIDDEN_CATCH_SINGLE, "label": "Tìm điểm khác (1P)"},
	{"id": GameplayEnums.EGameMode.MODE_PRACTICE, "label": "Tập luyện"},
	{"id": GameplayEnums.EGameMode.MODE_BONUS, "label": "Bản đồ Thưởng"},
]

var active_game_mode: int = GameplayEnums.EGameMode.MODE_NORMAL
var _active_bg_key: String = ""
var _char_group: int = CharacterCatalog.GROUP_CORE
var _char_page: int = 0
var _char_edit_slot: int = 0
var _active_char_id: int = 0
var _is_2p: bool = false
var _selected_team_idx: int = 0
var _current_char_ids: Array[int] = []

# Header & top quick actions
var _header_lbl: CACtrlLabel = null
var _btn_top_rpg: CACtrlButton = null
var _btn_top_inven: CACtrlButton = null
var _btn_top_lan: CACtrlButton = null
var _btn_leave: CACtrlButton = null
var _btn_roominfo: CACtrlButton = null

# Mode-specific left strip controls (Team strip / AI Lv strip / PvE Diff strip / Practice Banner / HC Level)
var _team_btns: Array[CACtrlButton] = []
var _ai_lv_btns: Array[CACtrlButton] = []
var _pve_banner_lbl: CACtrlLabel = null
var _pve_diff_btns: Array[CACtrlButton] = []
var _practice_banner_img: CACtrlImage = null
var _practice_guide_lbl: CACtrlLabel = null
var _btn_practice_dummy: CACtrlButton = null
var _hc_level_img: CACtrlImage = null
var _hc_info_lbl: CACtrlLabel = null
var _sf_logo_img: CACtrlImage = null
var _sf_chara_img: CACtrlImage = null

# 8 Player slots (2x4 at C coords)
var _slot_views: Array[CASlotViewerView] = []

# Right Panel: Character selector (1P/2P toggle + group tabs + 4x3 grid w/ Random + paginator + desc)
var _btn_pick_p1: CACtrlButton = null
var _btn_pick_p2: CACtrlButton = null
var _char_group_btns: Array[CACtrlButton] = []
var _btn_char_prev: CACtrlButton = null
var _btn_char_next: CACtrlButton = null
var _char_page_lbl: CACtrlLabel = null
var _char_imgs: Array[CACtrlImage] = []
var _char_btns: Array[CACtrlButton] = []
var _char_rand_img: CACtrlImage = null
var _char_rand_btn: CACtrlButton = null
var _char_desc_lbl: CACtrlLabel = null

# Mode picker, map preview, select map, start/ready, autoready
var _mode_opt: OptionButton = null
var _map_thumb: CACtrlImage = null
var _map_info_lbl: CACtrlLabel = null
var _map_desc_lbl: CACtrlLabel = null
var _btn_map: CACtrlButton = null
var _btn_rand_map: CACtrlButton = null
var _btn_start: CACtrlButton = null
var _auto_ready_chk: CACtrlToggle = null

# Bottom Room Status + Chat (MsgView + ScrollBar + ChatEdit + Speaker) + GlobalBar
var _status_lbl: CACtrlLabel = null
var _msg_view: CACtrlMsgView = null
var _scroll_bar: CACtrlScrollBar = null
var _chat_edit: CACtrlChatEdit = null
var _btn_speaker: CACtrlButton = null
var _global_bar: CACtrlGlobalBar = null


func _init() -> void:
	super._init("PrepareStage")
	_build_ui()


static func resolve_bg_skin_key(mode_id: int) -> String:
	match mode_id:
		GameplayEnums.EGameMode.MODE_MONSTER, GameplayEnums.EGameMode.MODE_MONSTER_SEASON2:
			return "prepare_monster"
		GameplayEnums.EGameMode.MODE_RPG:
			return "prepare_rpg"
		GameplayEnums.EGameMode.MODE_AI_BATTLE:
			return "prepare_ai_battle"
		GameplayEnums.EGameMode.MODE_LADDER:
			return "prepare_ladder"
		GameplayEnums.EGameMode.MODE_HIDDEN_CATCH, GameplayEnums.EGameMode.MODE_HIDDEN_CATCH_SINGLE:
			return "prepare_hc"
		GameplayEnums.EGameMode.MODE_PRACTICE:
			return "prepare_practice"
		GameplayEnums.EGameMode.MODE_BONUS:
			return "prepare_bonus"
		GameplayEnums.EGameMode.MODE_SQUARE:
			return "prepare_guild"
		_:
			return "prepare"


static func _slot_skin_for_mode(mode_id: int) -> String:
	match mode_id:
		GameplayEnums.EGameMode.MODE_RPG:
			return "rpg"
		GameplayEnums.EGameMode.MODE_AI_BATTLE:
			return "ai_battle"
		GameplayEnums.EGameMode.MODE_HIDDEN_CATCH, GameplayEnums.EGameMode.MODE_HIDDEN_CATCH_SINGLE:
			return "hc"
		GameplayEnums.EGameMode.MODE_PRACTICE:
			return "practice"
		_:
			return "normal"


func refresh_assets() -> void:
	var bg_key: String = resolve_bg_skin_key(active_game_mode)
	_active_bg_key = bg_key
	load_stage_background(CAUISkinRegistry.get_stage_backgrounds(bg_key))

	var slot_mode: String = _slot_skin_for_mode(active_game_mode)
	for sv: CASlotViewerView in _slot_views:
		sv.no_fallback_draw = true
		sv.set_skin_mode(slot_mode)
		sv.set_transparent_over_sprite(true)

	var is_hc: bool = (
		active_game_mode == GameplayEnums.EGameMode.MODE_HIDDEN_CATCH
		or active_game_mode == GameplayEnums.EGameMode.MODE_HIDDEN_CATCH_SINGLE
	)
	var is_sf: bool = (active_game_mode == GameplayEnums.EGameMode.MODE_CONFUSED_FIGHT)

	if img_lib != null:
		CAUISkinRegistry.bind_button(_btn_top_rpg, img_lib, "rpg_accept", "RPG", Vector2(44.0, 22.0), "purple", false)
		CAUISkinRegistry.bind_button(_btn_top_inven, img_lib, "lobby_inven", "Kho/Pet", Vector2(58.0, 22.0), "orange", false)
		CAUISkinRegistry.bind_button(_btn_top_lan, img_lib, "common_messenger", "LAN", Vector2(40.0, 22.0), "blue", false)
		CAUISkinRegistry.bind_button(_btn_leave, img_lib, "prepare_leave", "Rời phòng", Vector2(74.0, 22.0), "red", false)
		CAUISkinRegistry.bind_button(_btn_roominfo, img_lib, "prepare_roominfo", "TT Phòng", Vector2(88.0, 24.0), "blue", false)
		CAUISkinRegistry.bind_button(_btn_map, img_lib, "prepare_map", "CHỌN BẢN ĐỒ", Vector2(126.0, 28.0), "blue", false)
		CAUISkinRegistry.bind_button(_btn_rand_map, img_lib, "prepare_map_bookmark", "Ngẫu nhiên", Vector2(126.0, 22.0), "purple", false)
		CAUISkinRegistry.bind_button(_btn_start, img_lib, "prepare_hc_start" if is_hc else "prepare_start", "BẮT ĐẦU", Vector2(198.0, 48.0), "gold", false)
		CAUISkinRegistry.bind_button(_btn_speaker, img_lib, "lobby_speaker", "Loa", Vector2(30.0, 24.0), "gold", false)
		CAUISkinRegistry.bind_button(_btn_char_prev, img_lib, "prepare_char_prev", "◀", Vector2(22.0, 18.0), "blue", false)
		CAUISkinRegistry.bind_button(_btn_char_next, img_lib, "prepare_char_next", "▶", Vector2(22.0, 18.0), "blue", false)
		if _auto_ready_chk != null:
			_auto_ready_chk.bind_sprite(img_lib, CAUISkinRegistry.get_button_candidates("prepare_autoready"))
		for ti: int in range(_team_btns.size()):
			var sk_t: String = "prepare_team_%d" % ti
			if is_hc and ti == 6:
				sk_t = "prepare_hc_team_6"
			elif is_hc and ti == 7:
				sk_t = "prepare_hc_team_7"
			CAUISkinRegistry.bind_button(_team_btns[ti], img_lib, sk_t, TEAM_SHORT[ti], Vector2(32.0, 22.0), "card", false)
		for lv_i: int in range(_ai_lv_btns.size()):
			CAUISkinRegistry.bind_button(_ai_lv_btns[lv_i], img_lib, "prepare_ai_lv_%d" % (lv_i + 1), "Lv.%d" % (lv_i + 1), Vector2(62.0, 24.0), "blue", false)
		if _practice_banner_img != null:
			_practice_banner_img.bind_sprite(img_lib, CAUISkinRegistry.get_button_candidates("prepare_practice_banner"), Vector2(26.0, 58.0), false, Vector2(320.0, 28.0), false, false)
		if _hc_level_img != null:
			_hc_level_img.bind_sprite(img_lib, CAUISkinRegistry.get_button_candidates("prepare_hc_level"), Vector2(26.0, 58.0), false, Vector2(180.0, 26.0), false, false)
		if _sf_logo_img != null:
			_sf_logo_img.bind_sprite(img_lib, CAUISkinRegistry.get_button_candidates("prepare_sf_logo"), Vector2(592.0, 439.0), false, Vector2(140.0, 44.0), false, false)
		if _sf_chara_img != null:
			_sf_chara_img.bind_sprite(img_lib, CAUISkinRegistry.get_button_candidates("prepare_sf_chara"), Vector2(629.0, 259.0), false, Vector2(120.0, 44.0), false, false)
		if _char_rand_img != null:
			_char_rand_img.bind_sprite(img_lib, CAUISkinRegistry.get_button_candidates("prepare_char_rand_sf" if is_sf else "prepare_char_rand"), _char_rand_img.orig_pos, false, Vector2(68.0, 43.0), false, false)
		if _scroll_bar != null:
			_scroll_bar.bind_sprites(img_lib)

	if _global_bar != null:
		_global_bar.bind_assets(img_lib)
		_global_bar.configure_for_stage("prepare")
		_global_bar.set_no_fallback_draw(true)

	if _msg_view != null:
		_msg_view.set_no_fallback_draw(true, 11)
	if _scroll_bar != null:
		_scroll_bar.set_no_fallback_draw(true)
	if _chat_edit != null:
		_chat_edit.no_fallback_draw = true
		_chat_edit.apply_orig_style(has_bg_sprite, 10)

	_apply_mode_positions()
	_rebuild_char_grid()


func apply_mode_state(state: Dictionary) -> void:
	var mode_id: int = int(state.get("mode_id", GameplayEnums.EGameMode.MODE_NORMAL))
	var mode_changed_flag: bool = (mode_id != active_game_mode)
	active_game_mode = mode_id
	_is_2p = bool(state.get("is_2p", false))
	_char_edit_slot = int(state.get("char_edit_slot", 0)) if _is_2p else 0
	_active_char_id = int(state.get("active_char_id", 0))
	var host_team_raw: int = int(state.get("host_team", GameplayEnums.ETeamColor.TEAM_RED))
	_selected_team_idx = clampi(host_team_raw - 1 if host_team_raw >= 1 else host_team_raw, 0, 7)

	var bg_key: String = resolve_bg_skin_key(mode_id)
	if mode_changed_flag or bg_key != _active_bg_key:
		refresh_assets()

	if _header_lbl != null:
		_header_lbl.text = str(state.get("header_text", "PHÒNG CHỜ"))
	if _status_lbl != null:
		_status_lbl.text = str(state.get("status_text", ""))

	var map_name: String = str(state.get("map_name", "Patrit01"))
	var m_info: Dictionary = CAOrigUI.get_map_vn_info(map_name)
	if _map_info_lbl != null:
		_map_info_lbl.text = "%s (%s)" % [str(m_info.get("name_vn", map_name)), str(m_info.get("theme_vn", ""))]
	if _map_desc_lbl != null:
		_map_desc_lbl.text = str(m_info.get("desc_vn", ""))
	if _map_thumb != null:
		var tres: CAImageResource = CAUISkinRegistry.resolve_theme_preview(img_lib, map_name) if img_lib != null else null
		_map_thumb.bind_image(tres, Vector2(536.0, 306.0), false, false)

	# Sync mode dropdown without re-emitting signal
	if _mode_opt != null:
		for i: int in range(MODE_OPTIONS.size()):
			if int(MODE_OPTIONS[i]["id"]) == mode_id:
				if _mode_opt.selected != i:
					_mode_opt.select(i)
				break

	# Sync slots
	var slot_entries: Array = state.get("slots", []) as Array
	var slot_mode: String = _slot_skin_for_mode(mode_id)
	var layout: int = PrepareStage.get_layout_for_mode(mode_id)
	for i: int in range(_slot_views.size()):
		var sv: CASlotViewerView = _slot_views[i]
		sv.set_skin_mode(slot_mode)
		# Hide bottom row slots in 4-slot PvE / HC / Practice so mode panels occupy y=242..376 cleanly
		var hide_slot: bool = (
			(layout == PrepareStage.LAYOUT_PVE_4 and i >= 4)
			or (layout == PrepareStage.LAYOUT_HIDDEN_CATCH and i >= 4)
			or (layout == PrepareStage.LAYOUT_PRACTICE and i >= 2)
		)
		sv.visible = not hide_slot
		if hide_slot:
			continue
		if i < slot_entries.size() and slot_entries[i] is Dictionary:
			sv.apply_slot_data(slot_entries[i] as Dictionary, img_lib)
		else:
			sv.set_empty()

	_sync_mode_panels(state, layout)
	_apply_mode_positions()
	_rebuild_char_grid()


func sync_room_state(room_title: String, map_name: String, slot_entries: Array) -> void:
	apply_mode_state({
		"mode_id": active_game_mode,
		"header_text": "PHÒNG CHỜ — " + room_title,
		"map_name": map_name,
		"slots": slot_entries,
	})


func append_chat(sender: String, body: String, kind: int = CACtrlMsgView.EMsgKind.MSG_NORMAL) -> void:
	if _msg_view != null:
		_msg_view.append_message(sender, body, kind)


func _apply_mode_positions() -> void:
	var is_rpg: bool = (active_game_mode == GameplayEnums.EGameMode.MODE_RPG)
	# Exact ca_part1.c RPG vs Normal offsets (lines 576610-577220)
	if _auto_ready_chk != null:
		_auto_ready_chk.set_orig_pos(708.0 if is_rpg else 719.0, 516.0 if is_rpg else 525.0)
	if _btn_start != null:
		_btn_start.set_orig_pos(500.0 if is_rpg else 512.0, 485.0 if is_rpg else 494.0)
	if _btn_map != null:
		_btn_map.set_orig_pos(636.0 if is_rpg else 646.0, 421.0 if is_rpg else 428.0)
	if _btn_rand_map != null:
		_btn_rand_map.set_orig_pos(636.0 if is_rpg else 646.0, 453.0 if is_rpg else 460.0)
	if _btn_roominfo != null:
		_btn_roominfo.set_orig_pos(674.0 if is_rpg else 344.0, 49.0 if is_rpg else 61.0)


func _sync_mode_panels(state: Dictionary, layout: int) -> void:
	var is_pvp: bool = (layout == PrepareStage.LAYOUT_PVP_8)
	var is_pve: bool = (layout == PrepareStage.LAYOUT_PVE_4)
	var is_ai: bool = (layout == PrepareStage.LAYOUT_AI_BATTLE)
	var is_prac: bool = (layout == PrepareStage.LAYOUT_PRACTICE)
	var is_hc: bool = (layout == PrepareStage.LAYOUT_HIDDEN_CATCH)
	var is_sf: bool = (active_game_mode == GameplayEnums.EGameMode.MODE_CONFUSED_FIGHT)

	# 1. PvP 8-team strip (y=58)
	for ti: int in range(_team_btns.size()):
		var tb: CACtrlButton = _team_btns[ti]
		tb.visible = is_pvp
		if is_pvp and not tb.has_orig_sprite:
			var prefix: String = "★" if ti == _selected_team_idx else ""
			tb.text = prefix + TEAM_SHORT[ti]
			tb.add_theme_color_override("font_color", Color(1.0, 0.94, 0.28) if ti == _selected_team_idx else TEAM_COLORS[ti].lightened(0.45))

	# 2. AI Battle Lv.1..Lv.5 strip (ca_part1.c:565279 x=20,88,156,224, y=55)
	var ai_tier: int = int(state.get("ai_battle_tier", 2))
	for lv_i: int in range(_ai_lv_btns.size()):
		var ab: CACtrlButton = _ai_lv_btns[lv_i]
		ab.visible = is_ai
		var sel: bool = (lv_i + 1 == ai_tier)
		if is_ai and not ab.has_orig_sprite:
			ab.text = ("★" if sel else "") + "Lv.%d" % (lv_i + 1)
			ab.add_theme_color_override("font_color", Color(1.0, 0.92, 0.25) if sel else Color(0.86, 0.94, 1.0))

	# 3. PvE Boss / RPG Difficulty strip (y=248..356 below 4 co-op slots)
	var pve_diff: int = int(state.get("pve_difficulty", 1))
	if _pve_banner_lbl != null:
		_pve_banner_lbl.visible = is_pve
		if is_pve:
			if active_game_mode == GameplayEnums.EGameMode.MODE_MONSTER_SEASON2:
				_pve_banner_lbl.text = "☠ VUA CÁT SAND KING — QUÁI VẬT MÙA 2\nTổ đội 4 người (Phe Đỏ) tiêu diệt Đội cận vệ Sa mạc & Sand King!"
			elif active_game_mode == GameplayEnums.EGameMode.MODE_RPG:
				_pve_banner_lbl.text = "⚔ ĐỘT KÍCH RPG — HẦM NGỤC BOSS\nPhối hợp 4 người dùng kỹ năng [Q] đánh bại Quân đoàn Boss RPG!"
			else:
				_pve_banner_lbl.text = "☠ VUA GOLEM ĐÁ — SĂN QUÁI MÙA 1\nTổ đội 4 người (Phe Đỏ) hạ 2 Quái hộ vệ + Boss Golem giữa bản đồ!"
	var diff_labels: Array[String] = ["Dễ (x1.0)", "Thường (x1.5)", "Khó (x2.0)"]
	for di: int in range(_pve_diff_btns.size()):
		var db: CACtrlButton = _pve_diff_btns[di]
		db.visible = is_pve
		if is_pve:
			var active: bool = (pve_diff == di + 1)
			db.text = ("★ " if active else "") + diff_labels[di]
			db.add_theme_color_override("font_color", Color(1.0, 0.92, 0.25) if active else Color(0.92, 0.96, 1.0))

	# 4. Practice / Tutorial (PraticePrepare)
	if _practice_banner_img != null:
		_practice_banner_img.visible = is_prac
	if _practice_guide_lbl != null:
		_practice_guide_lbl.visible = is_prac
		if is_prac:
			if _is_2p:
				_practice_guide_lbl.text = "PHÒNG TẬP 2P CÙNG MÁY (PraticePrepare)\n• P1: WASD + Space (bóng) + E (Kim) + Q (Skill)\n• P2: Mũi tên + Enter (bóng) + / (Kim)\n• F5: Chơi lại  |  F6: Đổi map  |  ESC: Về phòng"
			else:
				_practice_guide_lbl.text = "PHÒNG TẬP LUYỆN (PraticePrepare)\n• Dùng ▲/▼ ở ô Bot để chỉnh cấp độ máy tập (Lv.1~7)\n• WASD/Mũi tên đi  • Space đặt bóng  • E dùng Kim  • Q Skill\n• F5: Chơi lại ngay  |  F6: Đổi map"
	if _btn_practice_dummy != null:
		_btn_practice_dummy.visible = (is_prac and not _is_2p)
		if _btn_practice_dummy.visible:
			var d_on: bool = bool(state.get("practice_dummy_enabled", true))
			_btn_practice_dummy.text = "Bot bia tập: BẬT (1 Bot)" if d_on else "Bot bia tập: TẮT (Solo)"
			_btn_practice_dummy.add_theme_color_override("font_color", Color(0.55, 1.0, 0.62) if d_on else Color(0.92, 0.96, 1.0))

	# 5. Hidden Catch (Prepare_HC)
	if _hc_level_img != null:
		_hc_level_img.visible = is_hc
	if _hc_info_lbl != null:
		_hc_info_lbl.visible = is_hc
		if is_hc:
			if active_game_mode == GameplayEnums.EGameMode.MODE_HIDDEN_CATCH_SINGLE:
				_hc_info_lbl.text = "TRUY TÌM ẨN SỐ (1P ĐƠN — Prepare_HC)\nTìm đủ điểm khác biệt giữa 2 bức ảnh trước khi hết giờ!"
			else:
				_hc_info_lbl.text = "TRUY TÌM ẨN SỐ (4P HỢP TÁC — Prepare_HC)\nThi đấu tìm điểm khác biệt cùng tối đa 4 người chơi!"

	# 6. SuperFighter overlay
	if _sf_logo_img != null:
		_sf_logo_img.visible = is_sf
	if _sf_chara_img != null:
		_sf_chara_img.visible = is_sf


func _rebuild_char_grid() -> void:
	if _btn_pick_p1 != null and _btn_pick_p2 != null:
		_btn_pick_p1.visible = _is_2p
		_btn_pick_p2.visible = _is_2p
		if _is_2p:
			_btn_pick_p1.text = ("★ " if _char_edit_slot == 0 else "") + "NV P1"
			_btn_pick_p2.text = ("★ " if _char_edit_slot == 1 else "") + "NV P2"
			_btn_pick_p1.add_theme_color_override("font_color", Color(1.0, 0.92, 0.25) if _char_edit_slot == 0 else Color(0.88, 0.95, 1.0))
			_btn_pick_p2.add_theme_color_override("font_color", Color(1.0, 0.92, 0.25) if _char_edit_slot == 1 else Color(0.88, 0.95, 1.0))

	var grp_labels: Array[String] = ["C00-C07", "C08-C18", "N01-B01"]
	for gi: int in range(_char_group_btns.size()):
		var gb: CACtrlButton = _char_group_btns[gi]
		gb.text = ("★" if gi == _char_group else "") + grp_labels[gi]
		gb.add_theme_color_override("font_color", Color(1.0, 0.92, 0.25) if gi == _char_group else Color(0.86, 0.94, 1.0))

	var group_ids: Array[int] = CharacterCatalog.get_group_char_ids(_char_group)
	var per_page: int = 11 # 11 character slots + 12th slot = Random (3200) matching C 4x3 grid
	var total_pages: int = maxi(1, int((group_ids.size() + per_page - 1) / per_page))
	_char_page = clampi(_char_page, 0, total_pages - 1)
	if _btn_char_prev != null:
		_btn_char_prev.visible = (total_pages > 1)
	if _btn_char_next != null:
		_btn_char_next.visible = (total_pages > 1)
	if _char_page_lbl != null:
		_char_page_lbl.visible = (total_pages > 1)
		_char_page_lbl.text = "%d/%d" % [_char_page + 1, total_pages]

	var page_start: int = _char_page * per_page
	_current_char_ids.clear()
	for idx: int in range(per_page):
		var list_i: int = page_start + idx
		var c_img: CACtrlImage = _char_imgs[idx]
		var c_btn: CACtrlButton = _char_btns[idx]
		if list_i < group_ids.size():
			var cid: int = group_ids[list_i]
			_current_char_ids.append(cid)
			c_img.visible = true
			c_btn.visible = true
			var has_spr: bool = false
			if img_lib != null:
				var spr_path: String = CAOrigUI.get_char_select_sprite(cid)
				has_spr = c_img.bind_sprite(img_lib, [spr_path], c_img.orig_pos, false, Vector2(68.0, 43.0), false, false)
			var is_sel: bool = (cid == _active_char_id)
			var short_name: String = CAOrigUI.get_char_vn_name(cid).split(" ")[0] if cid <= 7 else CharacterCatalog.get_char_code(cid)
			c_btn.text = "" if has_spr else (("★" if is_sel else "") + short_name)
			c_btn.add_theme_color_override("font_color", Color(1.0, 0.92, 0.25) if is_sel else Color(0.94, 0.98, 1.0))
			c_btn.tooltip_text = "%s (%s) — %s" % [CAOrigUI.get_char_vn_name(cid), CharacterCatalog.get_char_code(cid), CAOrigUI.get_char_vn_desc(cid)]
		else:
			_current_char_ids.append(-1)
			c_img.visible = false
			c_btn.visible = false

	if _char_desc_lbl != null:
		var owner_tag: String = ("[P2] " if _char_edit_slot == 1 else "[P1] ") if _is_2p else ""
		_char_desc_lbl.text = "%s%s: %s" % [
			owner_tag,
			CAOrigUI.get_char_vn_name(_active_char_id),
			CAOrigUI.get_char_vn_desc(_active_char_id),
		]


func _build_ui() -> void:
	# 1. Header Room Title: sub_67BE81 (30, 9, 448, 20)
	_header_lbl = CACtrlLabel.new(3301, "PHÒNG CHỜ", Vector2(30.0, 9.0))
	_header_lbl.set_orig_rect(30.0, 9.0, 448.0, 20.0)
	_header_lbl.apply_outline_style(13, Color(1.0, 0.96, 0.72), Color(0.04, 0.14, 0.34), 2)
	add_child(_header_lbl)

	# Top-right quick actions (zero-fallback outlined buttons)
	_btn_top_rpg = CACtrlButton.new(7001, Vector2(544.0, 8.0))
	_btn_top_rpg.no_fallback_draw = true
	_btn_top_rpg.click_sound_wave = "Bt_c_Pop"
	_btn_top_rpg.bind_sprite(null, [], Vector2(544.0, 8.0), "RPG", Vector2(44.0, 22.0), "purple", true)
	_btn_top_rpg.pressed.connect(func() -> void: feature_dialog_requested.emit("rpg"))
	add_child(_btn_top_rpg)

	_btn_top_inven = CACtrlButton.new(7004, Vector2(592.0, 8.0))
	_btn_top_inven.no_fallback_draw = true
	_btn_top_inven.click_sound_wave = "Bt_c_Pop"
	_btn_top_inven.bind_sprite(null, [], Vector2(592.0, 8.0), "Kho/Pet", Vector2(58.0, 22.0), "orange", true)
	_btn_top_inven.pressed.connect(func() -> void: open_meta_tab_requested.emit(1))
	add_child(_btn_top_inven)

	_btn_top_lan = CACtrlButton.new(7005, Vector2(654.0, 8.0))
	_btn_top_lan.no_fallback_draw = true
	_btn_top_lan.click_sound_wave = "Bt_c_Pop"
	_btn_top_lan.bind_sprite(null, [], Vector2(654.0, 8.0), "LAN", Vector2(40.0, 22.0), "blue", true)
	_btn_top_lan.pressed.connect(func() -> void: open_meta_tab_requested.emit(3))
	add_child(_btn_top_lan)

	_btn_leave = CACtrlButton.new(7006, Vector2(704.0, 8.0))
	_btn_leave.no_fallback_draw = true
	_btn_leave.click_sound_wave = "Bt_c_Out"
	_btn_leave.bind_sprite(null, [], Vector2(704.0, 8.0), "Rời phòng", Vector2(82.0, 22.0), "red", true)
	_btn_leave.pressed.connect(func() -> void: leave_room_requested.emit())
	add_child(_btn_leave)

	# Room Info Button: CPrepareStage ID 3003 (344, 61) — RPG moves to (674, 49)
	_btn_roominfo = CACtrlButton.new(3003, Vector2(344.0, 61.0))
	_btn_roominfo.no_fallback_draw = true
	_btn_roominfo.click_sound_wave = "Bt_c_Pop"
	_btn_roominfo.bind_sprite(null, [], Vector2(344.0, 61.0), "TT Phòng", Vector2(88.0, 24.0), "blue", true)
	_btn_roominfo.pressed.connect(func() -> void: open_map_select_requested.emit())
	add_child(_btn_roominfo)

	# 2. Team Selector Strip (ID 3300..3307 at x=28..296, y=58)
	for ti: int in range(8):
		var tpos := Vector2(28.0 + float(ti) * 34.0, 58.0)
		var tb := CACtrlButton.new(3300 + ti, tpos)
		tb.no_fallback_draw = true
		tb.click_sound_wave = "Bt_c_Click"
		tb.bind_sprite(null, [], tpos, TEAM_SHORT[ti], Vector2(32.0, 22.0), "card", true)
		tb.add_theme_font_size_override("font_size", 10)
		var t_cap: int = ti + 1 # ETeamColor.TEAM_RED = 1 .. TEAM_CYAN = 8
		tb.pressed.connect(func() -> void: team_selected.emit(t_cap))
		add_child(tb)
		_team_btns.append(tb)

	# 3. AI Battle Lv.1..Lv.5 Strip (ca_part1.c:565279 x=20,88,156,224,292, y=55)
	for lv_i: int in range(5):
		var apos := Vector2(AI_LV_X[lv_i], 55.0)
		var ab := CACtrlButton.new(3800 + lv_i, apos)
		ab.no_fallback_draw = true
		ab.click_sound_wave = "Bt_c_Pop"
		ab.bind_sprite(null, [], apos, "Lv.%d" % (lv_i + 1), Vector2(62.0, 24.0), "blue", true)
		ab.visible = false
		var lv_cap: int = lv_i + 1
		ab.pressed.connect(func() -> void: ai_tier_selected.emit(lv_cap))
		add_child(ab)
		_ai_lv_btns.append(ab)

	# 4. Practice / Tutorial Banner & Guide (PraticePrepare — banner at C (26, 58))
	_practice_banner_img = CACtrlImage.new(3850, Vector2(26.0, 58.0), Vector2(320.0, 28.0))
	_practice_banner_img.visible = false
	add_child(_practice_banner_img)

	_practice_guide_lbl = CACtrlLabel.new(3851, "", Vector2(30.0, 244.0))
	_practice_guide_lbl.set_orig_rect(30.0, 244.0, 412.0, 88.0)
	_practice_guide_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_practice_guide_lbl.apply_outline_style(11, Color(0.95, 0.98, 1.0), Color(0.04, 0.14, 0.30), 2)
	_practice_guide_lbl.visible = false
	add_child(_practice_guide_lbl)

	_btn_practice_dummy = CACtrlButton.new(3852, Vector2(250.0, 152.0))
	_btn_practice_dummy.no_fallback_draw = true
	_btn_practice_dummy.click_sound_wave = "Bt_c_CheckBox"
	_btn_practice_dummy.bind_sprite(null, [], Vector2(250.0, 152.0), "Bot bia tập: BẬT (1 Bot)", Vector2(180.0, 28.0), "green", true)
	_btn_practice_dummy.visible = false
	_btn_practice_dummy.pressed.connect(func() -> void: practice_dummy_toggled.emit())
	add_child(_btn_practice_dummy)

	# 5. Hidden Catch Level & Description (Prepare_HC)
	_hc_level_img = CACtrlImage.new(3860, Vector2(26.0, 58.0), Vector2(180.0, 26.0))
	_hc_level_img.visible = false
	add_child(_hc_level_img)

	_hc_info_lbl = CACtrlLabel.new(3861, "", Vector2(30.0, 248.0))
	_hc_info_lbl.set_orig_rect(30.0, 248.0, 412.0, 68.0)
	_hc_info_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hc_info_lbl.apply_outline_style(12, Color(1.0, 0.95, 0.72), Color(0.04, 0.14, 0.32), 2)
	_hc_info_lbl.visible = false
	add_child(_hc_info_lbl)

	# 6. PvE Boss / RPG Info & Difficulty Buttons (y=248..356 below 4 co-op slots)
	_pve_banner_lbl = CACtrlLabel.new(3870, "", Vector2(30.0, 246.0))
	_pve_banner_lbl.set_orig_rect(30.0, 246.0, 412.0, 54.0)
	_pve_banner_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_pve_banner_lbl.apply_outline_style(12, Color(1.0, 0.94, 0.56), Color(0.06, 0.12, 0.28), 2)
	_pve_banner_lbl.visible = false
	add_child(_pve_banner_lbl)

	var diff_labels: Array[String] = ["Dễ (x1.0)", "Thường (x1.5)", "Khó (x2.0)"]
	for di: int in range(3):
		var dpos := Vector2(30.0 + float(di) * 136.0, 308.0)
		var db := CACtrlButton.new(3871 + di, dpos)
		db.no_fallback_draw = true
		db.click_sound_wave = "Bt_c_Pop"
		db.bind_sprite(null, [], dpos, diff_labels[di], Vector2(128.0, 26.0), "gold", true)
		db.visible = false
		var cap_d: int = di + 1
		db.pressed.connect(func() -> void: pve_difficulty_selected.emit(cap_d))
		add_child(db)
		_pve_diff_btns.append(db)

	# 7. 8 Player Slots (CPrepareStage exact 2x4 grid: x=27,133,239,345 ; y=94,239 ; 102x140)
	for i: int in range(8):
		var col: int = i % 4
		var row: int = i / 4
		var sv := CASlotViewerView.new(i)
		sv.no_fallback_draw = true
		sv.position = Vector2(SLOT_X[col], SLOT_Y[row])
		sv.slot_clicked.connect(func(si: int) -> void: slot_clicked.emit(si))
		sv.slot_toggle_requested.connect(func(si: int) -> void: slot_toggle_requested.emit(si))
		sv.team_cycle_requested.connect(func(si: int) -> void: slot_team_cycle_requested.emit(si))
		sv.practice_level_delta.connect(func(si: int, delta: int) -> void: practice_level_changed.emit(si, delta))
		add_child(sv)
		_slot_views.append(sv)

	# 8. Right Panel — Character Roster Header (1P/2P toggle + Group tabs + Paginator)
	_btn_pick_p1 = CACtrlButton.new(7041, Vector2(487.0, 66.0))
	_btn_pick_p1.no_fallback_draw = true
	_btn_pick_p1.click_sound_wave = "Bt_c_Pop"
	_btn_pick_p1.bind_sprite(null, [], Vector2(487.0, 66.0), "★ NV P1", Vector2(72.0, 18.0), "gold", true)
	_btn_pick_p1.add_theme_font_size_override("font_size", 10)
	_btn_pick_p1.visible = false
	_btn_pick_p1.pressed.connect(func() -> void:
		_char_edit_slot = 0
		char_edit_slot_changed.emit(0)
	)
	add_child(_btn_pick_p1)

	_btn_pick_p2 = CACtrlButton.new(7042, Vector2(564.0, 66.0))
	_btn_pick_p2.no_fallback_draw = true
	_btn_pick_p2.click_sound_wave = "Bt_c_Pop"
	_btn_pick_p2.bind_sprite(null, [], Vector2(564.0, 66.0), "NV P2", Vector2(72.0, 18.0), "card", true)
	_btn_pick_p2.add_theme_font_size_override("font_size", 10)
	_btn_pick_p2.visible = false
	_btn_pick_p2.pressed.connect(func() -> void:
		_char_edit_slot = 1
		char_edit_slot_changed.emit(1)
	)
	add_child(_btn_pick_p2)

	var grp_labels: Array[String] = ["C00-C07", "C08-C18", "N01-B01"]
	for gi: int in range(3):
		var gpos := Vector2(487.0 + float(gi) * 68.0, 88.0)
		var gb := CACtrlButton.new(7045 + gi, gpos)
		gb.no_fallback_draw = true
		gb.click_sound_wave = "Bt_c_Pop"
		gb.bind_sprite(null, [], gpos, grp_labels[gi], Vector2(64.0, 20.0), "card", true)
		gb.add_theme_font_size_override("font_size", 10)
		var cap_g: int = gi
		gb.pressed.connect(func() -> void:
			_char_group = cap_g
			_char_page = 0
			_rebuild_char_grid()
		)
		add_child(gb)
		_char_group_btns.append(gb)

	_btn_char_prev = CACtrlButton.new(7048, Vector2(694.0, 88.0))
	_btn_char_prev.no_fallback_draw = true
	_btn_char_prev.click_sound_wave = "Bt_c_Pop"
	_btn_char_prev.bind_sprite(null, [], Vector2(694.0, 88.0), "◀", Vector2(22.0, 20.0), "blue", true)
	_btn_char_prev.pressed.connect(func() -> void:
		_char_page = maxi(0, _char_page - 1)
		_rebuild_char_grid()
	)
	add_child(_btn_char_prev)

	_char_page_lbl = CACtrlLabel.new(7050, "1/1", Vector2(716.0, 88.0))
	_char_page_lbl.set_orig_rect(716.0, 88.0, 32.0, 20.0)
	_char_page_lbl.apply_outline_style(10, Color.WHITE, Color(0.04, 0.14, 0.34), 2, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
	add_child(_char_page_lbl)

	_btn_char_next = CACtrlButton.new(7049, Vector2(748.0, 88.0))
	_btn_char_next.no_fallback_draw = true
	_btn_char_next.click_sound_wave = "Bt_c_Pop"
	_btn_char_next.bind_sprite(null, [], Vector2(748.0, 88.0), "▶", Vector2(22.0, 20.0), "blue", true)
	_btn_char_next.pressed.connect(func() -> void:
		_char_page += 1
		_rebuild_char_grid()
	)
	add_child(_btn_char_next)

	# 9. Character 4x3 Grid (x=487,559,631,703 ; y=113,160,207 ; 72x47 — 11 chars + 12th Random ID 3200)
	for ci: int in range(11):
		var c_col: int = ci % 4
		var c_row: int = ci / 4
		var c_pos := Vector2(CHAR_X[c_col], CHAR_Y[c_row])
		var c_img := CACtrlImage.new(3100 + ci, c_pos + Vector2(2.0, 2.0), Vector2(68.0, 43.0))
		c_img.keep_aspect = true
		add_child(c_img)
		_char_imgs.append(c_img)

		var cb := CACtrlButton.new(3120 + ci, c_pos)
		cb.no_fallback_draw = true
		cb.click_sound_wave = "Bt_c_Click"
		cb.bind_sprite(null, [], c_pos, "", Vector2(72.0, 47.0), "card", true)
		cb.add_theme_font_size_override("font_size", 10)
		var slot_cap: int = ci
		cb.pressed.connect(func() -> void:
			if slot_cap >= 0 and slot_cap < _current_char_ids.size():
				var chosen_cid: int = _current_char_ids[slot_cap]
				if chosen_cid >= 0:
					char_selected.emit(chosen_cid)
		)
		add_child(cb)
		_char_btns.append(cb)

	# 12th cell: Random character (C ID 3200 at CHAR_X[3], CHAR_Y[2])
	var rand_pos := Vector2(CHAR_X[3], CHAR_Y[2])
	_char_rand_img = CACtrlImage.new(3201, rand_pos + Vector2(2.0, 2.0), Vector2(68.0, 43.0))
	_char_rand_img.keep_aspect = true
	add_child(_char_rand_img)

	_char_rand_btn = CACtrlButton.new(3200, rand_pos)
	_char_rand_btn.no_fallback_draw = true
	_char_rand_btn.click_sound_wave = "Bt_c_Pop"
	_char_rand_btn.bind_sprite(null, [], rand_pos, "Ngẫu nhiên", Vector2(72.0, 47.0), "purple", true)
	_char_rand_btn.add_theme_font_size_override("font_size", 9)
	_char_rand_btn.pressed.connect(func() -> void: char_random_requested.emit())
	add_child(_char_rand_btn)

	_char_desc_lbl = CACtrlLabel.new(3202, "", Vector2(487.0, 256.0))
	_char_desc_lbl.set_orig_rect(487.0, 256.0, 288.0, 18.0)
	_char_desc_lbl.apply_outline_style(10, Color(0.95, 0.98, 1.0), Color(0.04, 0.14, 0.34), 2)
	add_child(_char_desc_lbl)

	# 10. Mode Selector Dropdown (x=487, y=276, w=288, h=24)
	_mode_opt = OptionButton.new()
	_mode_opt.position = Vector2(487.0, 276.0)
	_mode_opt.size = Vector2(288.0, 24.0)
	_mode_opt.add_theme_font_size_override("font_size", 11)
	var empty_sb := StyleBoxEmpty.new()
	_mode_opt.add_theme_stylebox_override("normal", empty_sb)
	_mode_opt.add_theme_stylebox_override("hover", empty_sb)
	_mode_opt.add_theme_stylebox_override("pressed", empty_sb)
	_mode_opt.add_theme_stylebox_override("focus", empty_sb)
	_mode_opt.add_theme_color_override("font_color", Color(1.0, 0.96, 0.72))
	_mode_opt.add_theme_color_override("font_hover_color", Color(1.0, 0.88, 0.25))
	_mode_opt.add_theme_color_override("font_outline_color", Color(0.04, 0.14, 0.34))
	_mode_opt.add_theme_constant_override("outline_size", 2)
	for m: Dictionary in MODE_OPTIONS:
		_mode_opt.add_item(str(m["label"]), int(m["id"]))
	_mode_opt.item_selected.connect(func(idx: int) -> void:
		if idx >= 0 and idx < MODE_OPTIONS.size():
			if AppContext.active_instance != null:
				AppContext.active_instance.emit_ui_sound("Bt_c_Pop")
			mode_changed.emit(int(MODE_OPTIONS[idx]["id"]))
	)
	add_child(_mode_opt)

	# SuperFighter overlays (C coords: SF_Chara_Img 629,259 ; SuperFighter_Logo 592,439)
	_sf_chara_img = CACtrlImage.new(3880, Vector2(629.0, 259.0), Vector2(120.0, 44.0))
	_sf_chara_img.visible = false
	add_child(_sf_chara_img)

	_sf_logo_img = CACtrlImage.new(3881, Vector2(592.0, 439.0), Vector2(140.0, 44.0))
	_sf_logo_img.visible = false
	add_child(_sf_logo_img)

	# 11. Map Preview 144x105 (536, 306) & Labels & SelectMap (3002: 646, 428)
	_map_thumb = CACtrlImage.new(3355, Vector2(536.0, 306.0), Vector2(144.0, 105.0))
	_map_thumb.keep_aspect = true
	add_child(_map_thumb)

	_map_info_lbl = CACtrlLabel.new(3356, "Patrit01", Vector2(488.0, 418.0))
	_map_info_lbl.set_orig_rect(488.0, 418.0, 152.0, 22.0)
	_map_info_lbl.apply_outline_style(11, Color(1.0, 0.94, 0.56), Color(0.04, 0.14, 0.34), 2)
	add_child(_map_info_lbl)

	_map_desc_lbl = CACtrlLabel.new(3357, "", Vector2(488.0, 440.0))
	_map_desc_lbl.set_orig_rect(488.0, 440.0, 152.0, 42.0)
	_map_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_map_desc_lbl.apply_outline_style(9, Color(0.90, 0.96, 1.0), Color(0.04, 0.14, 0.34), 1)
	add_child(_map_desc_lbl)

	_btn_map = CACtrlButton.new(3002, Vector2(646.0, 428.0))
	_btn_map.no_fallback_draw = true
	_btn_map.click_sound_wave = "Bt_c_Pop"
	_btn_map.bind_sprite(null, [], Vector2(646.0, 428.0), "CHỌN BẢN ĐỒ", Vector2(126.0, 28.0), "blue", true)
	_btn_map.pressed.connect(func() -> void: open_map_select_requested.emit())
	add_child(_btn_map)

	_btn_rand_map = CACtrlButton.new(3004, Vector2(646.0, 460.0))
	_btn_rand_map.no_fallback_draw = true
	_btn_rand_map.click_sound_wave = "Bt_c_Pop"
	_btn_rand_map.bind_sprite(null, [], Vector2(646.0, 460.0), "Map ngẫu nhiên", Vector2(126.0, 22.0), "purple", true)
	_btn_rand_map.add_theme_font_size_override("font_size", 10)
	_btn_rand_map.pressed.connect(func() -> void: random_map_requested.emit())
	add_child(_btn_rand_map)

	# 12. Ready / Start Button (ID 3500: 512, 494) & AutoReady CheckBox (ID 3617: 719, 525)
	_btn_start = CACtrlButton.new(3500, Vector2(512.0, 494.0))
	_btn_start.no_fallback_draw = true
	_btn_start.click_sound_wave = "Bt_c_GameStart"
	_btn_start.bind_sprite(null, [], Vector2(512.0, 494.0), "BẮT ĐẦU", Vector2(198.0, 48.0), "gold", true)
	_btn_start.add_theme_font_size_override("font_size", 16)
	_btn_start.pressed.connect(func() -> void:
		if ctx != null:
			ctx.emit_flag_fanfare()
		start_match_requested.emit()
	)
	add_child(_btn_start)

	_auto_ready_chk = CACtrlToggle.new(3617, CACtrlToggle.EToggleMode.MODE_CHECKBOX, "Tự SS", false)
	_auto_ready_chk.no_fallback_draw = true
	_auto_ready_chk.set_orig_pos(719.0, 525.0)
	add_child(_auto_ready_chk)

	# 13. Room Status Strip (28, 378) + MsgView (28, 396, 391, 116) + ScrollBar (422, 396) + ChatEdit (145, 528) + Speaker (398, 520)
	_status_lbl = CACtrlLabel.new(3359, "", Vector2(28.0, 378.0))
	_status_lbl.set_orig_rect(28.0, 378.0, 424.0, 16.0)
	_status_lbl.apply_outline_style(10, Color(1.0, 0.94, 0.62), Color(0.04, 0.14, 0.34), 2)
	add_child(_status_lbl)

	_msg_view = CACtrlMsgView.new(3360, Vector2(391.0, 116.0))
	_msg_view.position = Vector2(28.0, 396.0)
	_msg_view.set_no_fallback_draw(true, 11)
	_msg_view.append_message("Phòng", "Chọn nhân vật, bản đồ và chế độ rồi nhấn BẮT ĐẦU!", CACtrlMsgView.EMsgKind.MSG_SYSTEM)
	add_child(_msg_view)

	_scroll_bar = CACtrlScrollBar.new(3362, CACtrlScrollBar.EOrientation.VERTICAL, Vector2(14.0, 116.0))
	_scroll_bar.position = Vector2(422.0, 396.0)
	_scroll_bar.set_no_fallback_draw(true)
	add_child(_scroll_bar)

	_chat_edit = CACtrlChatEdit.new(3361, 96)
	_chat_edit.no_fallback_draw = true
	_chat_edit.set_orig_rect(145.0, 528.0, 245.0, 20.0)
	_chat_edit.placeholder_text = "Nhắn trong phòng chờ..."
	_chat_edit.apply_orig_style(false, 10)
	_chat_edit.chat_submitted.connect(func(ch: int, target: String, msg: String) -> void:
		prepare_chat_sent.emit(ch, target, msg)
	)
	add_child(_chat_edit)

	_btn_speaker = CACtrlButton.new(3363, Vector2(398.0, 520.0))
	_btn_speaker.no_fallback_draw = true
	_btn_speaker.click_sound_wave = "Bt_c_Pop"
	_btn_speaker.bind_sprite(null, [], Vector2(398.0, 520.0), "Loa", Vector2(30.0, 24.0), "gold", true)
	_btn_speaker.pressed.connect(func() -> void: feature_dialog_requested.emit("social"))
	add_child(_btn_speaker)

	# 14. Bottom Global Navigation Bar (zero-fallback)
	_global_bar = CACtrlGlobalBar.new("prepare")
	_global_bar.set_no_fallback_draw(true)
	_global_bar.action_triggered.connect(_on_global_bar_action)
	add_child(_global_bar)


func _on_global_bar_action(action_key: String) -> void:
	match action_key:
		"option":
			feature_dialog_requested.emit("option")
		"back", "exit":
			leave_room_requested.emit()
		"quest":
			feature_dialog_requested.emit("quest")
		"profile":
			feature_dialog_requested.emit("profile")
		"guild":
			feature_dialog_requested.emit("guild")
		"myitem":
			feature_dialog_requested.emit("inventory")
		"guide":
			feature_dialog_requested.emit("guide")
		"messenger":
			feature_dialog_requested.emit("social")
