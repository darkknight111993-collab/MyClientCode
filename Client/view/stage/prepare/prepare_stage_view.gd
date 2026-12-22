# @orig_class: CPrepareStage, CHiddenCatchPrepareStage, CPrepareStrategyBase, CPrepareStrategyBasic, CPrepareStrategyAIBattle, CPrepareStrategyRPG, CPrepareStrategyStageClear, CPrepareStrategyTutorial
# @port_phase: P3_3_LOBBY_PREPARE
class_name PrepareStageView
extends CAStageBaseView

# Authentic 800x600 Crazy Arcade Prepare Stage (Waiting Room) strictly cross-checked against ca_part1.c:
#   - CPrepareStage::CPrepareStage (sub_6CF82B @0x006CF82B, L579942-580325)
#   - CPrepareStage::CreateControls (sub_6CA170 @0x006CA170, L576723-577493)
#   - CPrepareStage::OnEnter (sub_6CBE14 @0x006CBE14, L577818-578340)
#   - CPrepareStage::OnDraw (sub_6D25C2 @0x006D25C2, L581772-581902)
#   - CPrepareStage::DrawRoomInfo (sub_6C1B9E @0x006C1B9E, L570647-570852)
#   - CPrepareStage::DrawSlots (sub_6CE9B8 @0x006CE9B8, L579337-579724)
#   - CPrepareStage::DrawMapInfo (sub_6D0E43 @0x006D0E43, L580981-581769)
#   - CPrepareStage::UpdateTeamButtons (sub_6C1063 @0x006C1063, L570111-570442)
#   - CPrepareStage::GetBackgroundPath (sub_6C3C22 @0x006C3C22, L572147-572213)
#   - CPrepareStage::LoadCharInfoSprite (sub_6BF406 @0x006BF406, L568621-568667)
#   - CPrepareStage::DrawSuperFighterLogo (sub_6BE439 @0x006BE439, L567821-567832)
#   - CPrepareStrategyTutorial (sub_6D679F / sub_6D6A76, L585558-585794)
# Zero invented UI elements, zero synthetic fallback boxes; authentic MODE_CA_PUSH / MODE_CA_RADIO_TAB + audio.

signal start_match_requested
signal leave_room_requested
signal exit_game_requested
signal open_map_select_requested
signal open_room_info_requested
signal random_map_requested
signal mode_changed(mode_id: int)
signal char_selected(char_id: int)
signal char_random_requested
signal char_edit_slot_changed(edit_slot: int)
signal team_selected(team_id: int)
signal slot_clicked(slot_idx: int)
signal slot_toggle_requested(slot_idx: int)
signal slot_team_cycle_requested(slot_idx: int)
signal slot_heart_clicked(slot_idx: int)
signal pve_difficulty_selected(diff: int)
signal ai_tier_selected(tier: int)
signal ai_npc_selected(slot_idx: int, char_id: int)
signal practice_dummy_toggled
signal practice_level_changed(slot_idx: int, delta: int)
signal ai_level_changed(slot_idx: int, new_level: int)
signal open_meta_tab_requested(tab_idx: int)
signal prepare_chat_sent(channel: int, target: String, msg: String)
signal feature_dialog_requested(dialog_key: String)
signal auto_ready_toggled(enabled: bool)

# CPrepareStage::CPrepareStage (sub_6CF82B L580102-580230) exact slot coordinates
const SLOT_POS_PVP_8: Array[Vector2] = [
	Vector2(27.0, 94.0), Vector2(133.0, 94.0), Vector2(239.0, 94.0), Vector2(345.0, 94.0),
	Vector2(27.0, 239.0), Vector2(133.0, 239.0), Vector2(239.0, 239.0), Vector2(345.0, 239.0),
]
const SLOT_POS_MONSTER_4: Array[Vector2] = [
	Vector2(27.0, 113.0), Vector2(133.0, 113.0), Vector2(239.0, 113.0), Vector2(345.0, 113.0),
]
const SLOT_POS_RPG_4: Array[Vector2] = [
	Vector2(39.0, 116.0), Vector2(228.0, 116.0), Vector2(417.0, 116.0), Vector2(606.0, 116.0),
]
const SLOT_POS_LADDER_3: Array[Vector2] = [
	Vector2(54.0, 113.0), Vector2(186.0, 113.0), Vector2(318.0, 113.0),
]
const SLOT_POS_PRACTICE_2: Array[Vector2] = [
	Vector2(54.0, 113.0), Vector2(318.0, 113.0),
]
const SLOT_POS_HC_4: Array[Vector2] = [
	Vector2(27.0, 94.0), Vector2(133.0, 94.0), Vector2(239.0, 94.0), Vector2(345.0, 94.0),
]
const SLOT_POS_HC_1: Array[Vector2] = [
	Vector2(27.0, 94.0),
]

# CPrepareStage::CPrepareStage (sub_6CF82B L580236-580317): 10 character buttons (72x47) + Random (ID 3200)
const CHAR_CELL_POSITIONS: Array[Vector2] = [
	Vector2(487.0, 113.0), Vector2(559.0, 113.0), Vector2(631.0, 113.0), Vector2(703.0, 113.0),
	Vector2(487.0, 160.0), Vector2(559.0, 160.0), Vector2(631.0, 160.0), Vector2(703.0, 160.0),
	Vector2(487.0, 207.0), Vector2(559.0, 207.0),
]
const CHAR_RAND_POS: Vector2 = Vector2(631.0, 207.0)
const CHAR_CELL_SIZE: Vector2 = Vector2(72.0, 47.0)

# Exact 10 character slots in CPrepareStage from vn_locale.json -> prepare_char_slots (matches GameStage/Room.png)
# [0:C00, 1:C01, 2:C03, 3:C05, 4:C04, 5:C06, 6:C02, 7:C07, 8:C08, 9:C09]
const CHAR_ROSTER_IDS: Array[int] = [0, 1, 3, 5, 4, 6, 2, 7, 8, 9]
var _roster_char_ids: Array[int] = [0, 1, 3, 5, 4, 6, 2, 7, 8, 9]

# Team select strip below char grid (sub_6CA170 L576993-577060, sub_6C1063 L570355-570438)
const TEAM8_ORIGIN: Vector2 = Vector2(487.0, 294.0)
const TEAM8_STEP_X: float = 36.0
const TEAM8_SIZE: Vector2 = Vector2(36.0, 32.0)
const TEAM4_ORIGIN: Vector2 = Vector2(487.0, 294.0)
const TEAM4_STEP_X: float = 72.0
const TEAM4_SIZE: Vector2 = Vector2(72.0, 32.0)

# Authentic C++ PRE_SelTeam-Basic00..07 order consistent with sub_6C003F (ca_part1.c:569169):
# 4-team buttons map to indices [0, 3, 5, 6] (Red, Yellow, Blue, Green); 2-team maps to [0, 5] (Red, Blue).
# At runtime, _calibrate_team_buttons_from_sprites() samples the actual loaded PRE_SelTeam textures
# so clicking any color swatch always tints the character with that button's exact hue.
const TEAM_IDS: Array[int] = [
	GameplayEnums.ETeamColor.TEAM_RED,    # Basic00 (C++ index 0)
	GameplayEnums.ETeamColor.TEAM_ORANGE, # Basic01 (C++ index 1)
	GameplayEnums.ETeamColor.TEAM_PINK,   # Basic02 (C++ index 2)
	GameplayEnums.ETeamColor.TEAM_YELLOW, # Basic03 (C++ index 3 -> 4-team #1)
	GameplayEnums.ETeamColor.TEAM_CYAN,   # Basic04 (C++ index 4)
	GameplayEnums.ETeamColor.TEAM_BLUE,   # Basic05 (C++ index 5 -> 4-team #2 & 2-team #1)
	GameplayEnums.ETeamColor.TEAM_GREEN,  # Basic06 (C++ index 6 -> 4-team #3)
	GameplayEnums.ETeamColor.TEAM_PURPLE, # Basic07 (C++ index 7)
]
const TEAM4_CPP_INDICES: Array[int] = [0, 3, 5, 6]
const TEAM2_CPP_INDICES: Array[int] = [0, 5]

var _resolved_team8_ids: Array[int] = TEAM_IDS.duplicate()
var _resolved_team4_ids: Array[int] = [
	GameplayEnums.ETeamColor.TEAM_RED,
	GameplayEnums.ETeamColor.TEAM_YELLOW,
	GameplayEnums.ETeamColor.TEAM_BLUE,
	GameplayEnums.ETeamColor.TEAM_GREEN,
]
var _use_2_team_map: bool = false
var _team_palette_logged: bool = false

var _notice_lbl: CACtrlLabel = null

# Room Info header (sub_6C1B9E & ID 3003)
var _room_num_lbl: CACtrlLabel = null
var _room_title_lbl: CACtrlLabel = null
var _room_icon_lock: CACtrlImage = null
var _room_icon_mode: CACtrlImage = null
var _room_icon_team: CACtrlImage = null
var _btn_roominfo: CACtrlButton = null
var _room_num_res: CAImageResource = null
var _pre_img_res: CAImageResource = null

# Foreground overlay for C-drawn sprite glyphs (Etc/Room_Num digits + PRE_Img frame 11 difficulty icons)
var _fg_overlay: Control = null

# Player Slots (ID 3400..3407)
var _slot_views: Array[CASlotViewerView] = []

# Character Info Card (490, 22) + Character Grid (ID 3100..3109, 3200) + Check Overlays (3050..3052)
var _char_info_img: CACtrlImage = null
var _char_btns: Array[CACtrlButton] = []
var _char_rand_btn: CACtrlButton = null
var _char_check_1p: CACtrlImage = null
var _char_check_2p: CACtrlImage = null
var _char_check_both: CACtrlImage = null

# Team Buttons (ID 3300..3307 & 3350..3353) + Check Overlays (3053..3055)
var _team_btns_8: Array[CACtrlButton] = []
var _team_btns_4: Array[CACtrlButton] = []
var _team_check_1p: CACtrlImage = null
var _team_check_2p: CACtrlImage = null
var _team_check_both: CACtrlImage = null

# Map Preview, Info & SelectMap (sub_6D0E43 & ID 3002)
var _map_preview_img: CACtrlImage = null
var _map_name_lbl: CACtrlLabel = null
var _map_max_lbl: CACtrlLabel = null
var _map_lv_lbl: CACtrlLabel = null
var _map_diff_lbl: CACtrlLabel = null
var _btn_map: CACtrlButton = null

# Start / Ready (ID 3500) & AutoReady CheckBox (ID 3617)
var _btn_start: CACtrlButton = null
var _chk_autoready: CACtrlToggle = null

# Chat Panel (sub_6CBE14 L577897-578030) + Speaker (398, 520)
var _chat_view: CACtrlMsgView = null
var _chat_scroll: CACtrlScrollBar = null
var _chat_edit: CACtrlChatEdit = null
var _btn_speaker: CACtrlButton = null

# Authentic Mode-Specific Overlays
var _bonus_banner_img: CACtrlImage = null
var _practice_banner_img: CACtrlImage = null
var _sf_chara_img: CACtrlImage = null
var _sf_logo_img: CACtrlImage = null
var _hc_level_img: CACtrlImage = null

# Bottom Global Bar (0, 566, 800, 34)
var _global_bar: CACtrlGlobalBar = null
var _ai_npc_selector: AIBattleNpcSelectorView = null

# Active Runtime State
var _current_mode_id: int = GameplayEnums.EGameMode.MODE_NORMAL
var _current_layout: int = PrepareStage.LAYOUT_PVP_8
var _current_bg_skin: String = "prepare"
var _is_master: bool = true
var _is_2p: bool = false
var _room_id: int = 101
var _room_title: String = ""
var _room_locked: bool = false
var _p1_char_id: int = 0
var _p2_char_id: int = 1
var _p1_team_id: int = GameplayEnums.ETeamColor.TEAM_RED
var _p2_team_id: int = GameplayEnums.ETeamColor.TEAM_BLUE
var _use_4_team_bar: bool = false
var _current_map_name: String = ""
var _current_map_diff: int = 2
var _assets_logged_once: bool = false
var _slot_data_cache: Array[Dictionary] = []


func _init() -> void:
	super._init("PrepareStage")
	_build_ui()


func bind_image_lib(p_img_lib: CAImageLib) -> void:
	img_lib = p_img_lib
	refresh_assets()


func refresh_assets() -> void:
	if img_lib == null:
		return
	_log_prepare_assets_once()

	# 1. Stage background via CAStageBaseView.load_stage_background (sub_6C3C22)
	var bg_skin: String = _resolve_bg_skin_for_mode(_current_mode_id)
	_current_bg_skin = bg_skin
	load_stage_background(CAUISkinRegistry.get_stage_backgrounds(bg_skin))

	# 2. Shared sprite sheets (Etc/Room_Num, Prepare/PRE_Img)
	_room_num_res = img_lib.load_sprite_candidates(CAUISkinRegistry.get_button_candidates("prepare_room_num"))
	_pre_img_res = img_lib.load_sprite_candidates(CAUISkinRegistry.get_button_candidates("prepare_img"))

	# 3. Room Info icons & RoomInfo button (ID 3003)
	var is_rpg: bool = (_current_mode_id == GameplayEnums.EGameMode.MODE_RPG)
	var pre_img_cands: Array = CAUISkinRegistry.get_button_candidates("prepare_img")
	if _room_icon_lock != null:
		_room_icon_lock.bind_sprite(img_lib, pre_img_cands, Vector2(653.0, 50.0) if is_rpg else Vector2(277.0, 61.0), true, Vector2.ZERO, false, true)
		_room_icon_lock.set_frame(13)
	if _room_icon_mode != null:
		_room_icon_mode.bind_sprite(img_lib, pre_img_cands, Vector2(300.0, 61.0), true, Vector2.ZERO, false, true)
		_room_icon_mode.set_frame(16)
	if _room_icon_team != null:
		_room_icon_team.bind_sprite(img_lib, pre_img_cands, Vector2(323.0, 61.0), true, Vector2.ZERO, false, true)
		_room_icon_team.set_frame(18)

	if _btn_roominfo != null:
		var ri_pos: Vector2 = Vector2(674.0, 49.0) if is_rpg else Vector2(344.0, 61.0)
		_btn_roominfo.set_orig_pos(ri_pos.x, ri_pos.y)
		CAUISkinRegistry.bind_button(_btn_roominfo, img_lib, "prepare_roominfo", "", Vector2(88.0, 22.0), "blue", true)

	# 4. Character Select Buttons (ID 3100..3109) + Random (ID 3200) + Check Overlays (3050..3052)
	_refresh_roster_from_locale()
	for i: int in range(_char_btns.size()):
		var cid: int = _get_roster_char_id(i)
		var pos: Vector2 = CHAR_CELL_POSITIONS[i]
		var cbtn: CACtrlButton = _char_btns[i]
		cbtn.set_orig_pos(pos.x, pos.y)
		var cands: Array[String] = _char_button_candidates(cid)
		cbtn.bind_sprite(img_lib, cands, pos, "", CHAR_CELL_SIZE, "card", true)

	if _char_rand_btn != null:
		_char_rand_btn.set_orig_pos(CHAR_RAND_POS.x, CHAR_RAND_POS.y)
		var rand_cands: Array[String] = []
		if _current_mode_id == GameplayEnums.EGameMode.MODE_CONFUSED_FIGHT:
			for rc: Variant in CAUISkinRegistry.get_button_candidates("prepare_char_rand_sf"):
				rand_cands.append(str(rc))
		else:
			var loc_rand_btn: String = CAOrigUI.get_prepare_char_button_sprite(-1)
			if not loc_rand_btn.is_empty():
				rand_cands.append(loc_rand_btn)
			for rc: Variant in CAUISkinRegistry.get_button_candidates("prepare_char_rand"):
				var rs: String = str(rc)
				if not rand_cands.has(rs):
					rand_cands.append(rs)
		_char_rand_btn.bind_sprite(img_lib, rand_cands, CHAR_RAND_POS, "", CHAR_CELL_SIZE, "gold", true)

	_bind_check_overlay(_char_check_1p, 4, Vector2(40.0, 48.0))
	_bind_check_overlay(_char_check_2p, 5, Vector2(40.0, 48.0))
	_bind_check_overlay(_char_check_both, 6, Vector2(40.0, 48.0))

	# 5. Character Info Card at (490, 22) (sub_6BF406, sub_6D25C2 L581804)
	_refresh_char_info_sprite()

	# 6. Team Select Buttons (ID 3300..3307 & 3350..3353) + Check Overlays (3053..3055)
	var is_hc: bool = (_current_mode_id == GameplayEnums.EGameMode.MODE_HIDDEN_CATCH or _current_mode_id == GameplayEnums.EGameMode.MODE_HIDDEN_CATCH_SINGLE)
	for i: int in range(_team_btns_8.size()):
		var tb8: CACtrlButton = _team_btns_8[i]
		var tpos: Vector2 = Vector2(TEAM8_ORIGIN.x + float(i) * TEAM8_STEP_X, TEAM8_ORIGIN.y)
		tb8.set_orig_pos(tpos.x, tpos.y)
		var sk8: String = "prepare_team_%d" % i
		if is_hc and i == 6:
			sk8 = "prepare_hc_team_6"
		elif is_hc and i == 7:
			sk8 = "prepare_hc_team_7"
		CAUISkinRegistry.bind_button(tb8, img_lib, sk8, "", TEAM8_SIZE, "blue", true)

	for i: int in range(_team_btns_4.size()):
		var tb4: CACtrlButton = _team_btns_4[i]
		var tpos4: Vector2 = Vector2(TEAM4_ORIGIN.x + float(i) * TEAM4_STEP_X, TEAM4_ORIGIN.y)
		tb4.set_orig_pos(tpos4.x, tpos4.y)
		var sk4: String = "prepare_hc_team4_1" if (is_hc and i == 1) else ("prepare_team4_%d" % i)
		CAUISkinRegistry.bind_button(tb4, img_lib, sk4, "", TEAM4_SIZE, "blue", true)

	_calibrate_team_buttons_from_sprites()

	_bind_check_overlay(_team_check_1p, 7, Vector2(31.0, 23.0))
	_bind_check_overlay(_team_check_2p, 8, Vector2(31.0, 23.0))
	_bind_check_overlay(_team_check_both, 9, Vector2(31.0, 35.0))

	# 7. SelectMap (ID 3002), Start/Ready (ID 3500), AutoReady (ID 3617)
	if _btn_map != null:
		var mpos: Vector2 = Vector2(636.0, 421.0) if is_rpg else Vector2(646.0, 428.0)
		_btn_map.set_orig_pos(mpos.x, mpos.y)
		CAUISkinRegistry.bind_button(_btn_map, img_lib, "prepare_map", "", Vector2(124.0, 48.0), "blue", true)

	_refresh_start_button_sprite()

	if _chk_autoready != null:
		var ar_pos: Vector2 = Vector2(708.0, 516.0) if is_rpg else Vector2(719.0, 525.0)
		_chk_autoready.set_orig_pos(ar_pos.x, ar_pos.y)
		_chk_autoready.bind_sprite(img_lib, CAUISkinRegistry.get_button_candidates("prepare_autoready"))

	# 8. Chat ScrollBar & Speaker (398, 520)
	if _chat_view != null:
		_chat_view.set_no_fallback_draw(true, 11)
	if _chat_scroll != null:
		_chat_scroll.bind_sprites(img_lib)
	if _chat_edit != null:
		_chat_edit.no_fallback_draw = true
		_chat_edit.apply_orig_style(has_bg_sprite, 10)
	if _btn_speaker != null:
		_btn_speaker.set_orig_pos(398.0, 520.0)
		CAUISkinRegistry.bind_button(_btn_speaker, img_lib, "lobby_speaker", "", Vector2(28.0, 24.0), "blue", true)

	# 9. Mode-specific authentic overlays
	if _bonus_banner_img != null:
		_bonus_banner_img.bind_sprite(img_lib, CAUISkinRegistry.get_button_candidates("prepare_bonus_banner"), Vector2(26.0, 58.0), true, Vector2.ZERO, false, true)
	if _practice_banner_img != null:
		_practice_banner_img.bind_sprite(img_lib, CAUISkinRegistry.get_button_candidates("prepare_practice_banner"), Vector2(26.0, 58.0), true, Vector2.ZERO, false, true)
	if _sf_chara_img != null:
		_sf_chara_img.bind_sprite(img_lib, CAUISkinRegistry.get_button_candidates("prepare_sf_chara"), Vector2(629.0, 259.0), true, Vector2.ZERO, false, true)
	if _sf_logo_img != null:
		_sf_logo_img.bind_sprite(img_lib, CAUISkinRegistry.get_button_candidates("prepare_sf_logo"), Vector2(592.0, 439.0), true, Vector2.ZERO, false, true)
	if _hc_level_img != null:
		_hc_level_img.bind_sprite(img_lib, CAUISkinRegistry.get_button_candidates("prepare_hc_level"), Vector2(487.0, 294.0), true, Vector2.ZERO, false, true)

	# 10. Map preview + Global bar
	_refresh_map_preview_sprite()
	if _global_bar != null:
		_global_bar.set_no_fallback_draw(true)
		_global_bar.bind_assets(img_lib)
		if ctx != null:
			_global_bar.set_two_player_mode(ctx.is_two_player_mode())
			_global_bar.bind_event_config(ctx.event_config)
		_global_bar.configure_for_stage("prepare")
	if _ai_npc_selector != null:
		_ai_npc_selector.bind_image_lib(img_lib)

	_update_char_selection_visuals()
	_update_team_selection_visuals()
	if _fg_overlay != null:
		_fg_overlay.queue_redraw()


func _log_prepare_assets_once() -> void:
	if _assets_logged_once:
		return
	_assets_logged_once = true
	var entries: PackedStringArray = DirAccess.get_directories_at("res://Assets/fx/Prepare")
	if entries.size() > 0:
		var sample: Array[String] = []
		for i: int in range(mini(entries.size(), 16)):
			sample.append(entries[i])
		print("[PrepareStageView] Assets/fx/Prepare entries (%d): %s" % [entries.size(), ", ".join(sample)])
	else:
		print("[PrepareStageView] Assets/fx/Prepare not present on disk (graceful missing-asset mode)")


func _has_img_sprite(img: CACtrlImage) -> bool:
	return img != null and img.image_res != null and img.image_res.is_valid()


func _bind_check_overlay(img: CACtrlImage, frame_idx: int, _sz: Vector2) -> void:
	if img == null or img_lib == null:
		return
	var ok: bool = img.bind_sprite(img_lib, CAUISkinRegistry.get_button_candidates("prepare_img"), img.orig_pos, false, Vector2.ZERO, false, true)
	if ok:
		img.set_frame(frame_idx)


func _refresh_roster_from_locale() -> void:
	var slots: Array[Dictionary] = CAOrigUI.get_prepare_char_slots()
	var parsed: Array[int] = []
	for entry: Dictionary in slots:
		var cid: int = int(entry.get("char_id", -1))
		if cid >= 0 and parsed.size() < CHAR_CELL_POSITIONS.size():
			parsed.append(cid)
	if parsed.size() == CHAR_CELL_POSITIONS.size():
		_roster_char_ids = parsed
	else:
		_roster_char_ids = CHAR_ROSTER_IDS.duplicate()


func _get_roster_char_id(slot_idx: int) -> int:
	if slot_idx >= 0 and slot_idx < _roster_char_ids.size():
		return _roster_char_ids[slot_idx]
	if slot_idx >= 0 and slot_idx < CHAR_ROSTER_IDS.size():
		return CHAR_ROSTER_IDS[slot_idx]
	return 0


func _get_team8_id(btn_idx: int) -> int:
	if btn_idx >= 0 and btn_idx < _resolved_team8_ids.size():
		return _resolved_team8_ids[btn_idx]
	return TEAM_IDS[clampi(btn_idx, 0, TEAM_IDS.size() - 1)]


func _get_active_team4_ids() -> Array[int]:
	if _use_2_team_map:
		var t0: int = _get_team8_id(TEAM2_CPP_INDICES[0])
		var t1: int = _get_team8_id(TEAM2_CPP_INDICES[1])
		return [t0, t1, _resolved_team4_ids[2], _resolved_team4_ids[3]]
	return _resolved_team4_ids


func _get_team4_id(btn_idx: int) -> int:
	var active4: Array[int] = _get_active_team4_ids()
	if btn_idx >= 0 and btn_idx < active4.size():
		return active4[btn_idx]
	return GameplayEnums.ETeamColor.TEAM_RED


static func _canonical_team_hue_deg(team_id: int) -> Vector2:
	# Returns Vector2(hue_deg, lightness_hint) for matching loaded PRE_SelTeam swatch PNGs
	match team_id:
		GameplayEnums.ETeamColor.TEAM_RED:
			return Vector2(2.0, 0.50)
		GameplayEnums.ETeamColor.TEAM_ORANGE:
			return Vector2(26.0, 0.52)
		GameplayEnums.ETeamColor.TEAM_YELLOW:
			return Vector2(52.0, 0.56)
		GameplayEnums.ETeamColor.TEAM_GREEN:
			return Vector2(128.0, 0.46)
		GameplayEnums.ETeamColor.TEAM_CYAN:
			return Vector2(188.0, 0.52)
		GameplayEnums.ETeamColor.TEAM_BLUE:
			return Vector2(218.0, 0.50)
		GameplayEnums.ETeamColor.TEAM_PURPLE:
			return Vector2(276.0, 0.50)
		GameplayEnums.ETeamColor.TEAM_PINK:
			return Vector2(330.0, 0.62)
		_:
			return Vector2(0.0, 0.50)


static func _sample_button_swatch(btn: CACtrlButton) -> Dictionary:
	if btn == null or btn.sprite_res == null or not btn.sprite_res.is_valid():
		return {"valid": false}
	var tex: Texture2D = btn.sprite_res.get_frame_texture(0)
	if tex == null:
		return {"valid": false}
	var img: Image = tex.get_image()
	if img == null or img.is_empty():
		return {"valid": false}
	var w: int = img.get_width()
	var h: int = img.get_height()
	if w <= 2 or h <= 2:
		return {"valid": false}
	var sin_sum: float = 0.0
	var cos_sum: float = 0.0
	var sat_sum: float = 0.0
	var val_sum: float = 0.0
	var light_sum: float = 0.0
	var w_sum: float = 0.0
	var x0: int = maxi(1, int(w * 0.15))
	var x1: int = mini(w - 1, int(w * 0.85))
	var y0: int = maxi(1, int(h * 0.15))
	var y1: int = mini(h - 1, int(h * 0.85))
	for y: int in range(y0, y1):
		for x: int in range(x0, x1):
			var c: Color = img.get_pixel(x, y)
			if c.a < 0.75:
				continue
			var s: float = c.s
			var v: float = c.v
			if s < 0.30 or v < 0.18:
				continue
			var cmax: float = maxf(c.r, maxf(c.g, c.b))
			var cmin: float = minf(c.r, minf(c.g, c.b))
			var l_px: float = (cmax + cmin) * 0.5
			if l_px > 0.92 or l_px < 0.12:
				continue
			var wt: float = s * s * c.a
			var ang: float = c.h * TAU
			sin_sum += sin(ang) * wt
			cos_sum += cos(ang) * wt
			sat_sum += s * wt
			val_sum += v * wt
			light_sum += l_px * wt
			w_sum += wt
	if w_sum <= 0.001:
		return {"valid": false}
	var mean_h: float = fposmod(atan2(sin_sum, cos_sum) / TAU, 1.0)
	var mean_s: float = clampf(sat_sum / w_sum, 0.2, 1.0)
	var mean_v: float = clampf(val_sum / w_sum, 0.2, 1.0)
	var mean_l: float = clampf(light_sum / w_sum, 0.15, 0.85)
	return {
		"valid": true,
		"hue_deg": mean_h * 360.0,
		"l": mean_l,
		"color": Color.from_hsv(mean_h, mean_s, mean_v),
	}


static func _swatch_distance(hue_deg: float, light_val: float, team_id: int) -> float:
	var canon: Vector2 = _canonical_team_hue_deg(team_id)
	var dh: float = absf(hue_deg - canon.x)
	if dh > 180.0:
		dh = 360.0 - dh
	var dl: float = absf(light_val - canon.y) * 90.0
	return dh + dl


func _calibrate_team_buttons_from_sprites() -> void:
	# Sample PRE_SelTeam-Basic00..07 textures on disk so each button emits its true ETeamColor
	# and registers its exact hue into GOBomberView for 100% button-to-character color match.
	var samples8: Array[Dictionary] = []
	var valid_count: int = 0
	for i: int in range(_team_btns_8.size()):
		var sm: Dictionary = _sample_button_swatch(_team_btns_8[i])
		samples8.append(sm)
		if bool(sm.get("valid", false)):
			valid_count += 1

	if valid_count >= 4:
		var unassigned: Array[int] = TEAM_IDS.duplicate()
		var mapped: Array[int] = []
		mapped.resize(8)
		for k: int in range(8):
			mapped[k] = -1
		# Greedy global closest-pair matching ensures a clean 1-to-1 bijection across all 8 swatches
		for _step: int in range(valid_count):
			var best_bi: int = -1
			var best_tid: int = -1
			var best_d: float = 999999.0
			for bi: int in range(8):
				if mapped[bi] >= 0 or not bool(samples8[bi].get("valid", false)):
					continue
				var hdeg: float = float(samples8[bi]["hue_deg"])
				var lval: float = float(samples8[bi]["l"])
				for tid: int in unassigned:
					var d: float = _swatch_distance(hdeg, lval, tid)
					if d < best_d:
						best_d = d
						best_bi = bi
						best_tid = tid
			if best_bi < 0 or best_tid < 0:
				break
			mapped[best_bi] = best_tid
			unassigned.erase(best_tid)
			GOBomberView.register_runtime_team_color(best_tid, samples8[best_bi]["color"] as Color)
		for bi: int in range(8):
			if mapped[bi] < 0:
				mapped[bi] = unassigned.pop_front() if not unassigned.is_empty() else TEAM_IDS[bi]
		_resolved_team8_ids = mapped
	else:
		_resolved_team8_ids = TEAM_IDS.duplicate()

	# Calibrate 4-team buttons (PRE_SelTeam-4_00..03) from their actual sprites,
	# falling back to C++ sub_6C003F indices [0, 3, 5, 6].
	var mapped4: Array[int] = []
	for j: int in range(4):
		var fb_idx: int = TEAM4_CPP_INDICES[j]
		var fallback_tid: int = _get_team8_id(fb_idx)
		if j < _team_btns_4.size():
			var sm4: Dictionary = _sample_button_swatch(_team_btns_4[j])
			if bool(sm4.get("valid", false)):
				var h4: float = float(sm4["hue_deg"])
				var l4: float = float(sm4["l"])
				var best_tid4: int = fallback_tid
				var best_d4: float = 999999.0
				for tid: int in TEAM_IDS:
					var d4: float = _swatch_distance(h4, l4, tid)
					if d4 < best_d4:
						best_d4 = d4
						best_tid4 = tid
				mapped4.append(best_tid4)
				continue
		mapped4.append(fallback_tid)
	_resolved_team4_ids = mapped4

	if not _team_palette_logged and valid_count >= 4:
		_team_palette_logged = true
		print("[PrepareStageView] Calibrated team buttons: 8=", _resolved_team8_ids, " | 4=", _resolved_team4_ids)


func _char_button_candidates(cid: int) -> Array[String]:
	var cands: Array[String] = []
	var slot_btn: String = CAOrigUI.get_prepare_char_button_sprite(cid)
	if not slot_btn.is_empty():
		cands.append(slot_btn)
	var cat_sel: String = CAOrigUI.get_char_select_sprite(cid)
	if not cat_sel.is_empty() and not cands.has(cat_sel):
		cands.append(cat_sel)
	for fb: String in ["Shop/S_SelChara%02d" % cid, "Etc/SelChara%02d" % cid]:
		if not cands.has(fb):
			cands.append(fb)
	return cands


func _char_info_candidates(cid: int) -> Array[String]:
	if cid < 0:
		var sf: bool = (_current_mode_id == GameplayEnums.EGameMode.MODE_CONFUSED_FIGHT)
		var out: Array[String] = []
		if not sf:
			var rand_banner: String = CAOrigUI.get_char_banner_sprite(-1)
			if not rand_banner.is_empty():
				out.append(rand_banner)
		for cand: Variant in CAUISkinRegistry.get_button_candidates("prepare_chainfo_random_sf" if sf else "prepare_chainfo_random"):
			var cs: String = str(cand)
			if not cs.is_empty() and not out.has(cs):
				out.append(cs)
		return out
	var cands: Array[String] = []
	var banner: String = CAOrigUI.get_char_banner_sprite(cid)
	if not banner.is_empty():
		cands.append(banner)
	var num_fb: String = "Etc/ChaInfo_Char%02d" % cid
	if not cands.has(num_fb):
		cands.append(num_fb)
	if not cands.has("Etc/ChaInfo_Random"):
		cands.append("Etc/ChaInfo_Random")
	return cands


func _refresh_char_info_sprite() -> void:
	if _char_info_img == null or img_lib == null:
		return
	if _current_mode_id == GameplayEnums.EGameMode.MODE_RPG:
		_char_info_img.visible = false
		return
	var ok: bool = _char_info_img.bind_sprite(img_lib, _char_info_candidates(_p1_char_id), Vector2(490.0, 22.0), true, Vector2.ZERO, false, true)
	_char_info_img.visible = ok


func _refresh_start_button_sprite() -> void:
	if _btn_start == null:
		return
	var is_rpg: bool = (_current_mode_id == GameplayEnums.EGameMode.MODE_RPG)
	var pos: Vector2 = Vector2(500.0, 485.0) if is_rpg else Vector2(512.0, 494.0)
	_btn_start.set_orig_pos(pos.x, pos.y)
	var sk: String = "prepare_start" if _is_master else "prepare_ready"
	_btn_start.click_sound_wave = "Bt_c_GameStart" if _is_master else "Bt_c_Pop"
	CAUISkinRegistry.bind_button(_btn_start, img_lib, sk, "", Vector2(186.0, 56.0), "gold", true)


func _map_preview_candidates(map_name: String) -> Array[String]:
	var cands: Array[String] = []
	if not map_name.is_empty():
		var base_theme: String = map_name.strip_edges()
		while base_theme.length() > 0 and base_theme.substr(base_theme.length() - 1, 1).is_valid_int():
			base_theme = base_theme.substr(0, base_theme.length() - 1)
		base_theme = base_theme.trim_suffix("_")
		if not base_theme.is_empty():
			var t_base: String = "Theme/%s" % base_theme
			if not cands.has(t_base):
				cands.append(t_base)
			var t_cap: String = "Theme/%s" % base_theme.capitalize()
			if not cands.has(t_cap):
				cands.append(t_cap)
		var tkey: String = CAOrigUI.get_map_theme_key(map_name).strip_edges()
		if not tkey.is_empty():
			var tk_path: String = "Theme/%s" % tkey
			if not cands.has(tk_path):
				cands.append(tk_path)
		var info: Dictionary = CAOrigUI.get_map_vn_info(map_name)
		var prev_str: String = str(info.get("preview", "")).strip_edges()
		if not prev_str.is_empty() and not prev_str.begins_with("Map/") and not cands.has(prev_str):
			cands.append(prev_str)
		var t_full: String = "Theme/%s" % map_name
		if not cands.has(t_full):
			cands.append(t_full)
	for rc: Variant in CAUISkinRegistry.get_button_candidates("prepare_map_random"):
		var rc_s: String = str(rc)
		if not cands.has(rc_s):
			cands.append(rc_s)
	if not cands.has("Theme/BookMarkRandom"):
		cands.append("Theme/BookMarkRandom")
	return cands


func _refresh_map_preview_sprite() -> void:
	if _map_preview_img == null:
		return
	var is_rpg: bool = (_current_mode_id == GameplayEnums.EGameMode.MODE_RPG)
	var mpos: Vector2 = Vector2(477.0, 342.0) if is_rpg else Vector2(489.0, 349.0)
	_map_preview_img.set_orig_pos(mpos.x, mpos.y)
	if img_lib == null:
		return
	var cands: Array[String] = _map_preview_candidates(_current_map_name)
	_map_preview_img.bind_sprite(img_lib, cands, mpos, true, Vector2(148.0, 128.0), false, false)
	_map_preview_img.set_frame(0)


func _resolve_bg_skin_for_mode(mode_id: int) -> String:
	# Exact match with CPrepareStage::GetBackgroundPath (sub_6C3C22 @0x006C3C22, L572147-572213)
	match mode_id:
		GameplayEnums.EGameMode.MODE_RPG:
			return "prepare_rpg"
		GameplayEnums.EGameMode.MODE_MONSTER, GameplayEnums.EGameMode.MODE_MONSTER_SEASON2:
			return "prepare_monster"
		GameplayEnums.EGameMode.MODE_AI_BATTLE:
			return "prepare_ai_battle"
		GameplayEnums.EGameMode.MODE_LADDER:
			return "prepare_ladder"
		GameplayEnums.EGameMode.MODE_HIDDEN_CATCH, GameplayEnums.EGameMode.MODE_HIDDEN_CATCH_SINGLE:
			return "prepare_hc"
		GameplayEnums.EGameMode.MODE_PRACTICE:
			return "prepare_practice"
		GameplayEnums.EGameMode.MODE_SQUARE:
			return "prepare_guild"
		GameplayEnums.EGameMode.MODE_BONUS:
			return "prepare_bonus"
		_:
			return "prepare"


func _resolve_slot_positions(mode_id: int) -> Array[Vector2]:
	# Exact match with CPrepareStage::CPrepareStage (sub_6CF82B @0x006CF82B, L580102-580230)
	match mode_id:
		GameplayEnums.EGameMode.MODE_RPG:
			return SLOT_POS_RPG_4
		GameplayEnums.EGameMode.MODE_MONSTER, GameplayEnums.EGameMode.MODE_MONSTER_SEASON2:
			return SLOT_POS_MONSTER_4
		GameplayEnums.EGameMode.MODE_LADDER:
			return SLOT_POS_LADDER_3
		GameplayEnums.EGameMode.MODE_PRACTICE, GameplayEnums.EGameMode.MODE_SQUARE, GameplayEnums.EGameMode.MODE_BONUS:
			return SLOT_POS_PRACTICE_2
		GameplayEnums.EGameMode.MODE_HIDDEN_CATCH_SINGLE:
			return SLOT_POS_HC_1
		GameplayEnums.EGameMode.MODE_HIDDEN_CATCH:
			return SLOT_POS_HC_4
		GameplayEnums.EGameMode.MODE_AI_BATTLE:
			return SLOT_POS_PVP_8
		_:
			return SLOT_POS_PVP_8


func _resolve_slot_skin_mode(mode_id: int) -> String:
	match mode_id:
		GameplayEnums.EGameMode.MODE_RPG:
			return "rpg"
		GameplayEnums.EGameMode.MODE_AI_BATTLE:
			return "ai_battle"
		GameplayEnums.EGameMode.MODE_PRACTICE:
			return "practice"
		GameplayEnums.EGameMode.MODE_HIDDEN_CATCH, GameplayEnums.EGameMode.MODE_HIDDEN_CATCH_SINGLE:
			return "hc"
		_:
			return "normal"


func _apply_chat_layout_for_mode(mode_id: int) -> void:
	# Exact match with CPrepareStage::OnEnter (sub_6CBE14 @0x006CBE14, L577897-578030)
	var msg_rect := Rect2(28.0, 396.0, 391.0, 116.0)
	var scr_rect := Rect2(425.0, 393.0, 19.0, 120.0)
	var edit_rect := Rect2(145.0, 526.0, 245.0, 16.0)
	match mode_id:
		GameplayEnums.EGameMode.MODE_MONSTER, GameplayEnums.EGameMode.MODE_MONSTER_SEASON2:
			msg_rect = Rect2(28.0, 286.0, 392.0, 229.0)
			scr_rect = Rect2(425.0, 285.0, 19.0, 228.0)
		GameplayEnums.EGameMode.MODE_PRACTICE, GameplayEnums.EGameMode.MODE_LADDER, GameplayEnums.EGameMode.MODE_SQUARE, GameplayEnums.EGameMode.MODE_BONUS:
			msg_rect = Rect2(28.0, 288.0, 388.0, 227.0)
			scr_rect = Rect2(425.0, 285.0, 19.0, 228.0)
			edit_rect = Rect2(142.0, 526.0, 248.0, 16.0)
		GameplayEnums.EGameMode.MODE_RPG:
			msg_rect = Rect2(28.0, 306.0, 392.0, 213.0)
			scr_rect = Rect2(425.0, 306.0, 19.0, 207.0)

	if _chat_view != null:
		_chat_view.position = msg_rect.position
		_chat_view.custom_minimum_size = msg_rect.size
		_chat_view.size = msg_rect.size
	if _chat_scroll != null:
		_chat_scroll.set_bar_rect(scr_rect)
	if _chat_edit != null:
		_chat_edit.set_orig_rect(edit_rect.position.x, edit_rect.position.y, edit_rect.size.x, edit_rect.size.y)


func _build_ui() -> void:
	# 1. Top Notice Ticker (sub_67BE81, sub_6CBE14 L578019-578023: (30, 9, 402, 12))
	_notice_lbl = CACtrlLabel.new(2202, "", Vector2(30.0, 8.0))
	_notice_lbl.set_orig_rect(30.0, 8.0, 402.0, 14.0)
	_notice_lbl.apply_outline_style(10, Color(1.0, 0.96, 0.72), Color(0.0, 0.18, 0.42), 2, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_CENTER)
	add_child(_notice_lbl)

	# 2. Room Info Header (sub_6C1B9E L570647-570852)
	_room_num_lbl = CACtrlLabel.new(2203, "", Vector2(29.0, 66.0))
	_room_num_lbl.set_orig_rect(29.0, 66.0, 44.0, 16.0)
	_room_num_lbl.apply_outline_style(12, Color.WHITE, Color(0.0, 0.361, 0.643), 2, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
	add_child(_room_num_lbl)

	_room_title_lbl = CACtrlLabel.new(2204, "", Vector2(77.0, 66.0))
	_room_title_lbl.set_orig_rect(77.0, 66.0, 196.0, 16.0)
	_room_title_lbl.apply_outline_style(11, Color.WHITE, Color(0.0, 0.361, 0.643), 2, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_CENTER)
	add_child(_room_title_lbl)

	_room_icon_lock = CACtrlImage.new(2205, Vector2(277.0, 61.0), Vector2.ZERO)
	_room_icon_lock.visible = false
	add_child(_room_icon_lock)

	_room_icon_mode = CACtrlImage.new(2206, Vector2(300.0, 61.0), Vector2.ZERO)
	_room_icon_mode.visible = false
	add_child(_room_icon_mode)

	_room_icon_team = CACtrlImage.new(2207, Vector2(323.0, 61.0), Vector2.ZERO)
	_room_icon_team.visible = false
	add_child(_room_icon_team)

	# RoomInfo button (ID 3003, sub_6CA170 L577091-577124: (344, 61) / RPG (674, 49), MODE_CA_PUSH)
	_btn_roominfo = CACtrlButton.new(3003, Vector2(344.0, 61.0))
	_btn_roominfo.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
	_btn_roominfo.no_fallback_draw = true
	_btn_roominfo.click_sound_wave = "Bt_c_Pop"
	_btn_roominfo.hover_sound_wave = "Bt_r_Default"
	_btn_roominfo.pressed.connect(func() -> void: open_room_info_requested.emit())
	add_child(_btn_roominfo)

	# 3. Practice banner overlay (sub_6D679F L585679: PraticePrepare at (26, 58))
	_practice_banner_img = CACtrlImage.new(2208, Vector2(26.0, 58.0), Vector2.ZERO)
	_practice_banner_img.visible = false
	add_child(_practice_banner_img)

	# 4. Player Slots (0..7, sub_6CF82B L580102-580230)
	for i: int in range(8):
		var sv := CASlotViewerView.new(i)
		sv.position = SLOT_POS_PVP_8[i]
		sv.slot_clicked.connect(func(sidx: int) -> void: slot_clicked.emit(sidx))
		sv.slot_toggle_requested.connect(func(sidx: int) -> void: slot_toggle_requested.emit(sidx))
		sv.team_cycle_requested.connect(func(sidx: int) -> void: slot_team_cycle_requested.emit(sidx))
		sv.heart_clicked.connect(func(sidx: int) -> void: slot_heart_clicked.emit(sidx))
		sv.practice_level_delta.connect(_on_slot_practice_level_delta)
		sv.ai_select_requested.connect(_on_slot_ai_select_requested)
		add_child(sv)
		_slot_views.append(sv)
		_slot_data_cache.append({})

	# 5. Bonus banner overlay (BonusPrepare/Practice_Title_Bonus at (26, 58))
	_bonus_banner_img = CACtrlImage.new(2209, Vector2(26.0, 58.0), Vector2.ZERO)
	_bonus_banner_img.visible = false
	add_child(_bonus_banner_img)

	# 6. Character Info Banner (sub_6BF406 / sub_6D25C2 L581804: Etc/ChaInfo_* at (490, 22))
	_char_info_img = CACtrlImage.new(2210, Vector2(490.0, 22.0), Vector2.ZERO)
	add_child(_char_info_img)

	# 7. Character Selection Grid (ID 3100..3109 + Random ID 3200, sub_6CA170 L577127-577269)
	#    MODE_CA_RADIO_TAB + hover_hold_last_frame = true (sub_A7A177(1))
	_refresh_roster_from_locale()
	for i: int in range(CHAR_CELL_POSITIONS.size()):
		var pos: Vector2 = CHAR_CELL_POSITIONS[i]
		var cb := CACtrlButton.new(3100 + i, pos)
		cb.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_RADIO_TAB
		cb.hover_hold_last_frame = true
		cb.fixed_hitbox_size = CHAR_CELL_SIZE
		cb.no_fallback_draw = true
		cb.click_sound_wave = "Bt_c_Pop"
		cb.hover_sound_wave = "Bt_r_Default"
		var cap_slot: int = i
		cb.pressed.connect(func() -> void: char_selected.emit(_get_roster_char_id(cap_slot)))
		add_child(cb)
		_char_btns.append(cb)

	_char_rand_btn = CACtrlButton.new(3200, CHAR_RAND_POS)
	_char_rand_btn.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_RADIO_TAB
	_char_rand_btn.hover_hold_last_frame = true
	_char_rand_btn.fixed_hitbox_size = CHAR_CELL_SIZE
	_char_rand_btn.no_fallback_draw = true
	_char_rand_btn.click_sound_wave = "Bt_c_Pop"
	_char_rand_btn.hover_sound_wave = "Bt_r_Default"
	_char_rand_btn.pressed.connect(func() -> void: char_random_requested.emit())
	add_child(_char_rand_btn)

	# Character Check Overlays (ID 3050..3052, Prepare/PRE_Img frames 4, 5, 6)
	_char_check_1p = _make_overlay_img(3050, Vector2(40.0, 48.0))
	_char_check_2p = _make_overlay_img(3051, Vector2(40.0, 48.0))
	_char_check_both = _make_overlay_img(3052, Vector2(40.0, 48.0))

	# 8. Team Select Buttons (ID 3300..3307 & 3350..3353, MODE_CA_RADIO_TAB)
	for i: int in range(8):
		var tpos := Vector2(TEAM8_ORIGIN.x + float(i) * TEAM8_STEP_X, TEAM8_ORIGIN.y)
		var tb := CACtrlButton.new(3300 + i, tpos)
		tb.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_RADIO_TAB
		tb.fixed_hitbox_size = TEAM8_SIZE
		tb.no_fallback_draw = true
		tb.click_sound_wave = "Bt_c_Pop"
		tb.hover_sound_wave = "Bt_r_Default"
		var cap_i8: int = i
		tb.pressed.connect(func() -> void: team_selected.emit(_get_team8_id(cap_i8)))
		add_child(tb)
		_team_btns_8.append(tb)

	for i: int in range(4):
		var tpos4 := Vector2(TEAM4_ORIGIN.x + float(i) * TEAM4_STEP_X, TEAM4_ORIGIN.y)
		var tb4 := CACtrlButton.new(3350 + i, tpos4)
		tb4.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_RADIO_TAB
		tb4.fixed_hitbox_size = TEAM4_SIZE
		tb4.no_fallback_draw = true
		tb4.click_sound_wave = "Bt_c_Pop"
		tb4.hover_sound_wave = "Bt_r_Default"
		var cap_i4: int = i
		tb4.pressed.connect(func() -> void: team_selected.emit(_get_team4_id(cap_i4)))
		tb4.visible = false
		add_child(tb4)
		_team_btns_4.append(tb4)

	# Team Check Overlays (ID 3053..3055, Prepare/PRE_Img frames 7, 8, 9)
	_team_check_1p = _make_overlay_img(3053, Vector2(31.0, 23.0))
	_team_check_2p = _make_overlay_img(3054, Vector2(31.0, 23.0))
	_team_check_both = _make_overlay_img(3055, Vector2(31.0, 35.0))

	# SuperFighter & HiddenCatch authentic mode overlays
	_sf_chara_img = _make_overlay_img(2211, Vector2(120.0, 40.0), Vector2(629.0, 259.0))
	_hc_level_img = _make_overlay_img(2212, Vector2(140.0, 28.0), Vector2(487.0, 294.0))

	# 9. Map Preview & Info (sub_6D0E43 L581415-581768)
	_map_preview_img = CACtrlImage.new(2213, Vector2(489.0, 349.0), Vector2(148.0, 128.0))
	add_child(_map_preview_img)

	_map_name_lbl = CACtrlLabel.new(2214, "", Vector2(643.0, 346.0))
	_map_name_lbl.set_orig_rect(643.0, 346.0, 128.0, 18.0)
	_map_name_lbl.apply_outline_style(11, Color(0.059, 1.0, 0.961), Color(0.008, 0.322, 0.643), 2, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
	add_child(_map_name_lbl)

	_map_max_lbl = CACtrlLabel.new(2215, "", Vector2(647.0, 369.0))
	_map_max_lbl.set_orig_rect(647.0, 369.0, 124.0, 15.0)
	_map_max_lbl.apply_outline_style(10, Color(0.145, 0.765, 1.0), Color(0.008, 0.322, 0.643), 2, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_CENTER)
	add_child(_map_max_lbl)

	_map_lv_lbl = CACtrlLabel.new(2216, "", Vector2(647.0, 388.0))
	_map_lv_lbl.set_orig_rect(647.0, 388.0, 124.0, 15.0)
	_map_lv_lbl.apply_outline_style(10, Color(0.145, 0.765, 1.0), Color(0.008, 0.322, 0.643), 2, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_CENTER)
	add_child(_map_lv_lbl)

	_map_diff_lbl = CACtrlLabel.new(2217, "", Vector2(647.0, 407.0))
	_map_diff_lbl.set_orig_rect(647.0, 407.0, 44.0, 15.0)
	_map_diff_lbl.apply_outline_style(10, Color(0.145, 0.765, 1.0), Color(0.008, 0.322, 0.643), 2, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_CENTER)
	add_child(_map_diff_lbl)

	# SelectMap button (ID 3002, sub_6CA170 L577061-577090: (646, 428) / RPG (636, 421), MODE_CA_PUSH)
	_btn_map = CACtrlButton.new(3002, Vector2(646.0, 428.0))
	_btn_map.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
	_btn_map.no_fallback_draw = true
	_btn_map.click_sound_wave = "Bt_c_Pop"
	_btn_map.hover_sound_wave = "Bt_r_Default"
	_btn_map.pressed.connect(func() -> void: open_map_select_requested.emit())
	add_child(_btn_map)

	# SuperFighter logo (sub_6BE439 L567821-567832: (592, 439))
	_sf_logo_img = _make_overlay_img(2218, Vector2(180.0, 44.0), Vector2(592.0, 439.0))

	# 10. Start / Ready (ID 3500: (512, 494) / RPG (500, 485), MODE_CA_PUSH, sound 19)
	_btn_start = CACtrlButton.new(3500, Vector2(512.0, 494.0))
	_btn_start.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
	_btn_start.no_fallback_draw = true
	_btn_start.click_sound_wave = "Bt_c_GameStart"
	_btn_start.hover_sound_wave = "Bt_r_Default"
	_btn_start.pressed.connect(func() -> void: start_match_requested.emit())
	add_child(_btn_start)

	# AutoReady CheckBox (ID 3617: (719, 525) / RPG (708, 516), NO invented caption)
	_chk_autoready = CACtrlToggle.new(3617, CACtrlToggle.EToggleMode.MODE_CHECKBOX, "", false)
	_chk_autoready.no_fallback_draw = true
	_chk_autoready.set_orig_pos(719.0, 525.0)
	_chk_autoready.click_sound_wave = "Bt_c_CheckBox"
	_chk_autoready.hover_sound_wave = "Bt_r_Default"
	_chk_autoready.toggled_state.connect(func(on: bool) -> void: auto_ready_toggled.emit(on))
	add_child(_chk_autoready)

	# 11. Chat Panel (sub_6CBE14 L577897-578030)
	_chat_view = CACtrlMsgView.new(2220, Vector2(391.0, 116.0))
	_chat_view.position = Vector2(28.0, 396.0)
	_chat_view.set_no_fallback_draw(true, 11)
	add_child(_chat_view)

	_chat_scroll = CACtrlScrollBar.new(2221, CACtrlScrollBar.EOrientation.VERTICAL, Vector2(19.0, 120.0))
	_chat_scroll.position = Vector2(425.0, 393.0)
	_chat_scroll.set_no_fallback_draw(true)
	add_child(_chat_scroll)

	var vsb: VScrollBar = _chat_view.get_v_scroll_bar()
	if vsb != null:
		vsb.value_changed.connect(func(v: float) -> void:
			_chat_scroll.configure_range(int(round(vsb.min_value)), maxi(0, int(round(vsb.max_value - vsb.page))), maxi(1, int(round(vsb.page))))
			_chat_scroll.set_scroll_pos(int(round(v)), false)
		)
		vsb.changed.connect(func() -> void:
			_chat_scroll.configure_range(int(round(vsb.min_value)), maxi(0, int(round(vsb.max_value - vsb.page))), maxi(1, int(round(vsb.page))))
			_chat_scroll.set_scroll_pos(int(round(vsb.value)), false)
		)
		_chat_scroll.scroll_changed.connect(func(pos: int) -> void:
			vsb.value = float(pos)
		)

	_chat_edit = CACtrlChatEdit.new(2222, 96)
	_chat_edit.no_fallback_draw = true
	_chat_edit.set_orig_rect(145.0, 526.0, 245.0, 16.0)
	_chat_edit.apply_orig_style(true, 10)
	_chat_edit.chat_submitted.connect(func(ch: int, target: String, msg: String) -> void:
		prepare_chat_sent.emit(ch, target, msg)
	)
	add_child(_chat_edit)

	# Speaker button (sub_68442C L578027-578029: Etc/BtSpeaker_Speaker at (398, 520), MODE_CA_PUSH)
	_btn_speaker = CACtrlButton.new(2223, Vector2(398.0, 520.0))
	_btn_speaker.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
	_btn_speaker.no_fallback_draw = true
	_btn_speaker.click_sound_wave = "Bt_c_Pop"
	_btn_speaker.hover_sound_wave = "Bt_r_Default"
	_btn_speaker.pressed.connect(_on_speaker_pressed)
	add_child(_btn_speaker)

	# 12. Foreground sprite glyph overlay (drawn ABOVE canvas & labels for Etc/Room_Num + PRE_Img frame 11)
	_fg_overlay = Control.new()
	_fg_overlay.position = Vector2.ZERO
	_fg_overlay.size = Vector2(800.0, 600.0)
	_fg_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fg_overlay.draw.connect(_draw_fg_overlay)
	add_child(_fg_overlay)

	# 13. Bottom Global Bar (CGlobalButtonDlg, (0, 566, 800, 34))
	_global_bar = CACtrlGlobalBar.new("prepare")
	_global_bar.set_no_fallback_draw(true)
	_global_bar.action_triggered.connect(_on_global_bar_action)
	add_child(_global_bar)

	# 14. AI Battle NPC Selector Popup (CAIBattleNpcSelector, sub_6BBD02 / sub_6D33C9)
	_ai_npc_selector = AIBattleNpcSelectorView.new()
	_ai_npc_selector.npc_selected.connect(func(sidx: int, cid: int) -> void:
		ai_npc_selected.emit(sidx, cid)
	)
	add_child(_ai_npc_selector)

	# Keep CAStageBaseView glyph_banner & tooltip above all stage controls
	if glyph_banner != null:
		move_child(glyph_banner, -1)
	if tooltip != null:
		move_child(tooltip, -1)


func _on_slot_ai_select_requested(slot_idx: int) -> void:
	if _ai_npc_selector == null or _current_mode_id != GameplayEnums.EGameMode.MODE_AI_BATTLE:
		return
	if slot_idx < 4 or slot_idx >= _slot_views.size():
		return
	var cur_cid: int = CharacterCatalog.CHAR_N01 + ((slot_idx - 4) % 4)
	if slot_idx < _slot_data_cache.size():
		var cached: Dictionary = _slot_data_cache[slot_idx]
		if bool(cached.get("occupied", false)):
			cur_cid = int(cached.get("char_id", cur_cid))
	if img_lib != null and _ai_npc_selector.img_lib == null:
		_ai_npc_selector.bind_image_lib(img_lib)
	_ai_npc_selector.open_for_slot(slot_idx, _slot_views[slot_idx].position, cur_cid)


func close_ai_npc_selector() -> void:
	if _ai_npc_selector != null:
		_ai_npc_selector.close_selector()


func is_ai_npc_selector_open() -> bool:
	return _ai_npc_selector != null and _ai_npc_selector.visible


func _on_speaker_pressed() -> void:
	if _chat_edit != null and not _chat_edit.text.strip_edges().is_empty():
		var msg: String = _chat_edit.text.strip_edges()
		_chat_edit.text = ""
		if AppContext.active_instance != null:
			AppContext.active_instance.emit_ui_sound("Bt_c_Success")
		prepare_chat_sent.emit(CACtrlChatEdit.EChatChannel.CHAN_ALL, "", "[Loa] " + msg)
	else:
		feature_dialog_requested.emit("social")


func _on_global_bar_action(action_key: String) -> void:
	match action_key:
		"back":
			leave_room_requested.emit()
		"exit":
			exit_game_requested.emit()
		"shop":
			open_meta_tab_requested.emit(0)
		"myitem":
			feature_dialog_requested.emit("profile_item")
		"option":
			feature_dialog_requested.emit("option")
		"market", "magic_market":
			feature_dialog_requested.emit("user_market")
		"coupon_shop", "gachapon", "promo_basket", "promo_mmarble", "promo_marble_coin", "promo_big_luck_box", "promo_tl_shop":
			feature_dialog_requested.emit("special_market")
		"magic_box":
			feature_dialog_requested.emit("magic_box")
		"tournament":
			feature_dialog_requested.emit("ranking")
		"quest":
			feature_dialog_requested.emit("quest")
		"profile":
			feature_dialog_requested.emit("profile")
		"guild":
			feature_dialog_requested.emit("guild")
		"guide":
			feature_dialog_requested.emit("guide")
		"messenger":
			feature_dialog_requested.emit("social")
		"plant_tree", "confused_fight", "confused_fight_alt_6021", "snowy_champ", "iam_boss", "sea_champion", "special_login", "attend_king", "big_event", "bnb_olympic", "quest_marble", "ca_hero", "level_bar", "capoint_bar", "follow_me", "level_jumping", "redeem_novice", "hi_lobby_square", "ca_quiz", "funfun_binggo":
			feature_dialog_requested.emit("event")


func _make_overlay_img(ctrl_id: int, _sz: Vector2, pos: Vector2 = Vector2.ZERO) -> CACtrlImage:
	var img := CACtrlImage.new(ctrl_id, pos, Vector2.ZERO)
	img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	img.visible = false
	add_child(img)
	return img


func apply_mode_state(state: Dictionary) -> void:
	var mode_id: int = int(state.get("mode_id", GameplayEnums.EGameMode.MODE_NORMAL))
	var mode_changed_flag: bool = (mode_id != _current_mode_id)
	_current_mode_id = mode_id
	_current_layout = PrepareStage.get_layout_for_mode(mode_id)
	_is_2p = bool(state.get("is_2p", false))
	_is_master = bool(state.get("is_master", true))
	_room_id = int(state.get("room_id", _room_id))
	_room_locked = bool(state.get("room_locked", false))

	var rtitle: String = str(state.get("room_title", "")).strip_edges()
	if rtitle.is_empty():
		rtitle = str(state.get("header_text", "")).strip_edges()
	_room_title = rtitle

	var active_cid: int = int(state.get("active_char_id", _p1_char_id))
	_p1_char_id = int(state.get("p1_char_id", active_cid))
	_p2_char_id = int(state.get("p2_char_id", _p2_char_id))
	_p1_team_id = int(state.get("host_team", _p1_team_id))
	_p2_team_id = int(state.get("p2_team", _p2_team_id))

	var is_rpg: bool = (mode_id == GameplayEnums.EGameMode.MODE_RPG)
	var is_practice: bool = (mode_id == GameplayEnums.EGameMode.MODE_PRACTICE)
	var is_bonus: bool = (mode_id == GameplayEnums.EGameMode.MODE_BONUS)
	var is_square: bool = (mode_id == GameplayEnums.EGameMode.MODE_SQUARE)
	var is_ladder: bool = (mode_id == GameplayEnums.EGameMode.MODE_LADDER)
	var is_ai: bool = (mode_id == GameplayEnums.EGameMode.MODE_AI_BATTLE)
	var is_sf: bool = (mode_id == GameplayEnums.EGameMode.MODE_CONFUSED_FIGHT)
	var is_hc: bool = (mode_id == GameplayEnums.EGameMode.MODE_HIDDEN_CATCH or mode_id == GameplayEnums.EGameMode.MODE_HIDDEN_CATCH_SINGLE)
	var is_monster: bool = (mode_id == GameplayEnums.EGameMode.MODE_MONSTER or mode_id == GameplayEnums.EGameMode.MODE_MONSTER_SEASON2)

	# Switch background + mode-specific controls when mode changes
	var target_bg_skin: String = _resolve_bg_skin_for_mode(mode_id)
	if mode_changed_flag or target_bg_skin != _current_bg_skin:
		_current_bg_skin = target_bg_skin
		_apply_chat_layout_for_mode(mode_id)
		if img_lib != null:
			refresh_assets()

	# Room Info header layout (normal vs RPG, sub_6C1B9E L570647-570852; hidden in Practice/Bonus)
	var hide_room_header: bool = (is_practice or is_bonus)
	if _room_num_lbl != null:
		var has_num_spr: bool = (_room_num_res != null and _room_num_res.is_valid())
		_room_num_lbl.visible = (not hide_room_header) and (not has_num_spr)
		_room_num_lbl.set_orig_rect(29.0, 55.0 if is_rpg else 66.0, 44.0, 16.0)
		_room_num_lbl.text = "%03d" % clampi(_room_id, 0, 999)
	if _room_title_lbl != null:
		_room_title_lbl.visible = not hide_room_header
		_room_title_lbl.set_orig_rect(77.0, 55.0 if is_rpg else 66.0, 560.0 if is_rpg else 196.0, 16.0)
		_room_title_lbl.text = _room_title
	if _room_icon_lock != null:
		_room_icon_lock.visible = _room_locked and _has_img_sprite(_room_icon_lock)
	if _room_icon_mode != null:
		_room_icon_mode.visible = (not is_rpg and not is_practice and not is_bonus and _has_img_sprite(_room_icon_mode))
	if _room_icon_team != null:
		_room_icon_team.visible = (not is_rpg and not is_practice and not is_bonus and _has_img_sprite(_room_icon_team))
	if _btn_roominfo != null:
		var ri_enabled: bool = _is_master and not is_practice and not is_bonus and not is_hc and not is_square
		_btn_roominfo.enable_btn(ri_enabled)

	# Notice text (optional room announcement)
	if _notice_lbl != null and state.has("notice_text"):
		_notice_lbl.text = str(state.get("notice_text", ""))

	# Close AI NPC selector if leaving AI Battle mode
	if mode_changed_flag or not is_ai:
		close_ai_npc_selector()

	# Resolve Map Metadata & Team bar BEFORE applying slots so team clamping stays synced (sub_6BE9B0, sub_6C1063)
	var mname: String = str(state.get("map_name", "")).strip_edges()
	var map_changed: bool = (mname != _current_map_name)
	_current_map_name = mname
	if map_changed or mode_changed_flag:
		_refresh_map_preview_sprite()
	var minfo: Dictionary = CAOrigUI.get_map_vn_info(mname) if not mname.is_empty() else {}
	var w1_teams: int = int(state.get("w1_teams", minfo.get("w1_teams", 8)))

	# Team bar visibility (sub_6BE9B0 L568436, sub_6CA170 L576993, sub_6C1063):
	# Hidden in Ladder, RPG, Monster, Practice, Bonus, Square.
	# ONLY AI Battle (16) and CA Hero (32) lock max team count to 1 (Red).
	# In Normal / PvP modes, w1_teams <= 1 or > 4 keeps the full 8-team bar enabled;
	# only explicit 2..4 team maps switch to the 4-team bar with w1_teams enabled teams.
	var is_ca_hero: bool = (mode_id == GameplayEnums.EGameMode.MODE_CA_HERO)
	var show_teams: bool = (not is_ladder and not is_rpg and not is_monster and not is_practice and not is_bonus and not is_square)
	var map_uses_4_team: bool = (not mname.is_empty() and w1_teams >= 2 and w1_teams <= 4)
	_use_4_team_bar = is_hc or is_ai or is_ca_hero or bool(state.get("use_4_team", false)) or map_uses_4_team
	_use_2_team_map = is_hc or (map_uses_4_team and w1_teams == 2)
	var enabled_teams4: int = 4
	if is_ai or is_ca_hero:
		enabled_teams4 = 1
		_p1_team_id = GameplayEnums.ETeamColor.TEAM_RED
	elif map_uses_4_team:
		enabled_teams4 = clampi(w1_teams, 2, 4)
		var active4: Array[int] = _get_active_team4_ids()
		var cur_tidx: int = active4.find(_p1_team_id)
		if cur_tidx < 0 or cur_tidx >= enabled_teams4:
			_p1_team_id = active4[0]
	var enabled_teams8: int = clampi(w1_teams, 2, 8) if (not mname.is_empty() and w1_teams >= 2) else 8

	# Slots layout & data (sub_6CF82B L580102-580230)
	var positions: Array[Vector2] = _resolve_slot_positions(mode_id)
	var skin_mode: String = _resolve_slot_skin_mode(mode_id)
	var slots_arr: Array = state.get("slots", []) as Array
	for i: int in range(_slot_views.size()):
		var sv: CASlotViewerView = _slot_views[i]
		if i < positions.size():
			sv.visible = true
			sv.position = positions[i]
			sv.set_skin_mode(skin_mode)
			if i < slots_arr.size() and slots_arr[i] is Dictionary:
				var s_dict: Dictionary = (slots_arr[i] as Dictionary).duplicate(true)
				if i == 0 and bool(s_dict.get("occupied", false)) and show_teams:
					s_dict["team"] = _p1_team_id
				if i < _slot_data_cache.size():
					_slot_data_cache[i] = s_dict
				sv.apply_slot_data(s_dict, img_lib)
			else:
				if i < _slot_data_cache.size():
					_slot_data_cache[i] = {}
				sv.set_empty(true, false)
		else:
			if i < _slot_data_cache.size():
				_slot_data_cache[i] = {}
			sv.visible = false

	# Character panel visibility (hidden in RPG, sub_6D25C2 L577188)
	var show_chars: bool = not is_rpg
	for cb: CACtrlButton in _char_btns:
		cb.visible = show_chars
	if _char_rand_btn != null:
		_char_rand_btn.visible = show_chars
	_refresh_char_info_sprite()
	_update_char_selection_visuals()

	for ti8: int in range(_team_btns_8.size()):
		var tb8: CACtrlButton = _team_btns_8[ti8]
		tb8.visible = show_teams and not _use_4_team_bar
		tb8.enable_btn(ti8 < enabled_teams8)
	for ti4: int in range(_team_btns_4.size()):
		var tb4: CACtrlButton = _team_btns_4[ti4]
		tb4.visible = show_teams and _use_4_team_bar
		tb4.enable_btn(ti4 < enabled_teams4)
	_update_team_selection_visuals()

	# Map Preview & Info (sub_6D0E43; RPG shifts preview/labels/stars by (-12, -7))
	var max_p: int = int(state.get("max_players", minfo.get("max_players", positions.size())))
	var map_lv: String = str(state.get("map_level", minfo.get("level", "All")))
	_current_map_diff = clampi(int(state.get("map_difficulty", state.get("pve_difficulty", 2))), 1, 5)
	if _map_name_lbl != null:
		_map_name_lbl.set_orig_rect(631.0 if is_rpg else 643.0, 339.0 if is_rpg else 346.0, 128.0, 18.0)
		_map_name_lbl.text = str(minfo.get("name_vn", mname)) if not mname.is_empty() else ""
	if _map_max_lbl != null:
		_map_max_lbl.set_orig_rect(635.0 if is_rpg else 647.0, 362.0 if is_rpg else 369.0, 124.0, 15.0)
		_map_max_lbl.text = "Người : %d" % max_p if not mname.is_empty() else ""
	if _map_lv_lbl != null:
		_map_lv_lbl.set_orig_rect(635.0 if is_rpg else 647.0, 381.0 if is_rpg else 388.0, 124.0, 15.0)
		_map_lv_lbl.text = "Cấp   : %s" % map_lv if not mname.is_empty() else ""
	if _map_diff_lbl != null:
		_map_diff_lbl.set_orig_rect(635.0 if is_rpg else 647.0, 400.0 if is_rpg else 407.0, 44.0, 15.0)
		_map_diff_lbl.text = "Sao   :" if not mname.is_empty() else ""
	if _btn_map != null:
		_btn_map.enable_btn(_is_master and not is_practice)

	# Start / Ready button
	_refresh_start_button_sprite()

	# Authentic mode-specific overlays
	if _bonus_banner_img != null:
		_bonus_banner_img.visible = is_bonus and _has_img_sprite(_bonus_banner_img)
	if _practice_banner_img != null:
		_practice_banner_img.visible = is_practice and _has_img_sprite(_practice_banner_img)
	if _sf_chara_img != null:
		_sf_chara_img.visible = is_sf and _has_img_sprite(_sf_chara_img)
	if _sf_logo_img != null:
		_sf_logo_img.visible = is_sf and _has_img_sprite(_sf_logo_img)
	if _hc_level_img != null:
		_hc_level_img.visible = is_hc and _has_img_sprite(_hc_level_img)

	if _global_bar != null:
		_global_bar.set_two_player_mode(_is_2p)
		if ctx != null:
			_global_bar.bind_event_config(ctx.event_config)

	if _fg_overlay != null:
		_fg_overlay.queue_redraw()


func _update_char_selection_visuals() -> void:
	var show_chars: bool = (_current_mode_id != GameplayEnums.EGameMode.MODE_RPG)
	var p1_idx: int = _roster_char_ids.find(_p1_char_id)
	var p2_idx: int = _roster_char_ids.find(_p2_char_id) if _is_2p else -1
	for i: int in range(_char_btns.size()):
		var selected: bool = (i == p1_idx) or (_is_2p and i == p2_idx)
		_char_btns[i].set_selected(selected)
	if _char_rand_btn != null:
		_char_rand_btn.set_selected(p1_idx < 0 and _p1_char_id < 0)

	# Position authentic Check Overlays (ID 3050..3052: cell + (43, -8), sub_6BFF82 L569078-569156)
	if _char_check_1p != null:
		_char_check_1p.visible = false
	if _char_check_2p != null:
		_char_check_2p.visible = false
	if _char_check_both != null:
		_char_check_both.visible = false
	if not show_chars:
		return

	var pos1: Vector2 = CHAR_CELL_POSITIONS[p1_idx] if p1_idx >= 0 else CHAR_RAND_POS
	if _is_2p:
		var pos2: Vector2 = CHAR_CELL_POSITIONS[p2_idx] if p2_idx >= 0 else CHAR_RAND_POS
		if p1_idx == p2_idx:
			if _has_img_sprite(_char_check_both):
				_char_check_both.set_orig_pos(pos1.x + 43.0, pos1.y - 8.0)
				_char_check_both.visible = true
		else:
			if _has_img_sprite(_char_check_1p):
				_char_check_1p.set_orig_pos(pos1.x + 43.0, pos1.y - 8.0)
				_char_check_1p.visible = true
			if _has_img_sprite(_char_check_2p):
				_char_check_2p.set_orig_pos(pos2.x + 43.0, pos2.y - 8.0)
				_char_check_2p.visible = true
	else:
		if _has_img_sprite(_char_check_1p):
			_char_check_1p.set_orig_pos(pos1.x + 43.0, pos1.y - 8.0)
			_char_check_1p.visible = true


func _update_team_selection_visuals() -> void:
	var active_ids: Array[int] = _get_active_team4_ids() if _use_4_team_bar else _resolved_team8_ids
	var max_idx: int = 3 if _use_4_team_bar else 7
	var t1_idx: int = clampi(active_ids.find(_p1_team_id), 0, max_idx)
	var t2_idx: int = clampi(active_ids.find(_p2_team_id), 0, max_idx)
	var show_any: bool = false
	if _use_4_team_bar:
		for i: int in range(_team_btns_4.size()):
			var vis4: bool = _team_btns_4[i].visible
			show_any = show_any or vis4
			_team_btns_4[i].set_selected(i == t1_idx or (_is_2p and i == t2_idx))
	else:
		for i: int in range(_team_btns_8.size()):
			var vis8: bool = _team_btns_8[i].visible
			show_any = show_any or vis8
			_team_btns_8[i].set_selected(i == t1_idx or (_is_2p and i == t2_idx))

	if _team_check_1p != null:
		_team_check_1p.visible = false
	if _team_check_2p != null:
		_team_check_2p.visible = false
	if _team_check_both != null:
		_team_check_both.visible = false
	if not show_any:
		return

	# sub_6C1063 L570361-570437: 8-team offset (+16, -9), 4-team offset (+37, -10)
	var ox: float = 37.0 if _use_4_team_bar else 16.0
	var oy: float = -10.0 if _use_4_team_bar else -9.0
	var step_x: float = TEAM4_STEP_X if _use_4_team_bar else TEAM8_STEP_X
	var base: Vector2 = TEAM4_ORIGIN if _use_4_team_bar else TEAM8_ORIGIN
	var p1: Vector2 = Vector2(base.x + float(t1_idx) * step_x + ox, base.y + oy)
	var p2: Vector2 = Vector2(base.x + float(t2_idx) * step_x + ox, base.y + oy)

	if _is_2p:
		if t1_idx == t2_idx:
			if _has_img_sprite(_team_check_both):
				_team_check_both.set_orig_pos(p1.x, p1.y)
				_team_check_both.visible = true
		else:
			if _has_img_sprite(_team_check_1p):
				_team_check_1p.set_orig_pos(p1.x, p1.y)
				_team_check_1p.visible = true
			if _has_img_sprite(_team_check_2p):
				_team_check_2p.set_orig_pos(p2.x, p2.y)
				_team_check_2p.visible = true
	else:
		if _has_img_sprite(_team_check_1p):
			_team_check_1p.set_orig_pos(p1.x, p1.y)
			_team_check_1p.visible = true


func _draw_fg_overlay() -> void:
	if _fg_overlay == null:
		return
	var is_rpg: bool = (_current_mode_id == GameplayEnums.EGameMode.MODE_RPG)
	var hide_room_header: bool = (_current_mode_id == GameplayEnums.EGameMode.MODE_PRACTICE or _current_mode_id == GameplayEnums.EGameMode.MODE_BONUS)
	# 1. Room Number digits via Etc/Room_Num (sub_6C1B9E L570680-570715: (29, 68) / RPG (29, 57), v25 = 13)
	if not hide_room_header and _room_num_res != null and _room_num_res.is_valid():
		var rx: float = 29.0
		var ry: float = 57.0 if is_rpg else 68.0
		var num_str: String = "%03d" % clampi(_room_id, 0, 999)
		var fcnt: int = _room_num_res.get_frame_count()
		for i: int in range(num_str.length()):
			var d: int = int(num_str.substr(i, 1))
			if d >= 0 and d < fcnt:
				var dtex: Texture2D = _room_num_res.get_frame_texture(d)
				if dtex != null:
					_fg_overlay.draw_texture(dtex, Vector2(rx, ry) + _room_num_res.get_frame_offset(d))
					rx += 13.0

	# 2. Map Difficulty stars via Prepare/PRE_Img frame 11 (sub_6D0E43 L581650+: (690 + 16*i, 405) / RPG (678 + 16*i, 398))
	if not _current_map_name.is_empty() and _pre_img_res != null and _pre_img_res.is_valid() and _pre_img_res.get_frame_count() > 11:
		var stex: Texture2D = _pre_img_res.get_frame_texture(11)
		if stex != null:
			var soff: Vector2 = _pre_img_res.get_frame_offset(11)
			var star_x0: float = 678.0 if is_rpg else 690.0
			var star_y: float = 398.0 if is_rpg else 405.0
			for i: int in range(_current_map_diff):
				_fg_overlay.draw_texture(stex, Vector2(star_x0 + 16.0 * float(i), star_y) + soff)


func _on_slot_practice_level_delta(sidx: int, delta: int) -> void:
	if sidx >= 0 and sidx < _slot_views.size():
		var sv: CASlotViewerView = _slot_views[sidx]
		var next_lv: int = clampi(sv.ai_level + delta, 1, 5)
		sv.set_ai_level(next_lv)
		if sidx < _slot_data_cache.size():
			_slot_data_cache[sidx]["ai_level"] = next_lv
			_slot_data_cache[sidx]["practice_level"] = next_lv
		ai_level_changed.emit(sidx, next_lv)
	practice_level_changed.emit(sidx, delta)


func append_chat(sender: String, body: String, kind: int = CACtrlMsgView.EMsgKind.MSG_NORMAL) -> void:
	if _chat_view != null:
		_chat_view.append_message(sender, body, kind)


func get_slot_view(idx: int) -> CASlotViewerView:
	if idx >= 0 and idx < _slot_views.size():
		return _slot_views[idx]
	return null
