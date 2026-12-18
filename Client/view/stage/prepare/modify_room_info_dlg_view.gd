# @orig_class: CModifyRoomInfoDlg, CSimpleModifyRoomInfoDlg
# @port_phase: P3_3_LOBBY_PREPARE
class_name ModifyRoomInfoDlgView
extends Control

# Authentic C++ CModifyRoomInfoDlg (ca_part1.c: sub_62EA18..sub_630131) &
# CSimpleModifyRoomInfoDlg (ca_part1.c: sub_630769..sub_631106).
# Branching mirrors sub_975083 (ca_part2.c:252292):
#   - Simple dialog for Monster/Practice/AIBattle/RPG/SuperFighter/MonsterS2/SnowBall/IamBoss/CAHero/etc.
#   - Full dialog (mode switcher Normal + Survival/Hedgehog/Captain/TimeBomb) for Classic/PvP modes.
# Zero invented synthetic boxes (draw_fallback_frame = false, no_fallback_draw = true).

signal room_info_applied(result: Dictionary)
signal dialog_closed

const FULL_FALLBACK_SIZE: Vector2 = Vector2(436.0, 444.0)
const SIMPLE_FALLBACK_SIZE: Vector2 = Vector2(422.0, 248.0)

const SIMPLE_CPP_GAME_TYPES: Array[int] = [14, 15, 16, 17, 18, 19, 20, 21, 22, 25, 27, 32, 33]

const FULL_SUB_MODE_DEFS: Array[Dictionary] = [
	{"ctrl_id": 5008, "mode_id": GameplayEnums.EGameMode.MODE_SURVIVAL, "label": "Sinh tồn", "icon": "create_icon_survival"},
	{"ctrl_id": 5009, "mode_id": GameplayEnums.EGameMode.MODE_HEDGEHOG, "label": "Hóa nhím", "icon": "create_icon_hedgehog"},
	{"ctrl_id": 5010, "mode_id": GameplayEnums.EGameMode.MODE_CAPTAIN, "label": "Đội trưởng", "icon": "create_icon_captain"},
	{"ctrl_id": 5011, "mode_id": GameplayEnums.EGameMode.MODE_TIME_BOMB, "label": "Đặt bom", "icon": "create_icon_timebomb"},
]

var img_lib: CAImageLib = null
var sim_dialog: ModifyRoomInfoDlg = null
var is_simple_mode: bool = false
var selected_mode: int = GameplayEnums.EGameMode.MODE_NORMAL
var rule_mode: int = 1 # 0=Free, 1=Manner, 2=Random
var is_private_room: bool = false

var _panel: CAUIPanel = null
var _back_overlay: Control = null
var _front_overlay: Control = null

var _btn_mode_normal: CACtrlButton = null
var _btn_mode_gametype: CACtrlButton = null
var _sub_mode_btns: Array[CACtrlButton] = []

var _title_edit: CACtrlEdit = null
var _rule_manner_toggle: CACtrlToggle = null
var _rule_free_toggle: CACtrlToggle = null
var _rule_random_toggle: CACtrlToggle = null
var _private_toggle: CACtrlToggle = null
var _password_edit: CACtrlEdit = null
var _btn_ok: CACtrlButton = null
var _btn_cancel: CACtrlButton = null

var _lbl_title: CACtrlLabel = null
var _lbl_mode: CACtrlLabel = null
var _lbl_password: CACtrlLabel = null
var _lbl_manner: CACtrlLabel = null
var _lbl_free: CACtrlLabel = null
var _lbl_random: CACtrlLabel = null
var _lbl_private: CACtrlLabel = null

var _pwd_bg_full_res: CAImageResource = null
var _pwd_bg_simple_res: CAImageResource = null
var _mode_on_res: CAImageResource = null
var _sub_icon_res: Array[CAImageResource] = []
var _bg_full_res: CAImageResource = null
var _bg_simple_res: CAImageResource = null
var _bg_full_path: String = ""
var _bg_simple_path: String = ""
var _bg_logged: bool = false


static func should_use_simple_dialog(mode_id: int) -> bool:
	# Mirrors C++ sub_975083 (ca_part2.c:252292)
	var cpp_type: int = GameplayEnums.to_cpp_game_type(mode_id)
	if SIMPLE_CPP_GAME_TYPES.has(cpp_type):
		return true
	match mode_id:
		GameplayEnums.EGameMode.MODE_NORMAL, \
		GameplayEnums.EGameMode.MODE_SURVIVAL, \
		GameplayEnums.EGameMode.MODE_HEDGEHOG, \
		GameplayEnums.EGameMode.MODE_CAPTAIN, \
		GameplayEnums.EGameMode.MODE_TIME_BOMB:
			return false
		_:
			return true


static func is_sub_gametype_mode(mode_id: int) -> bool:
	return (
		mode_id == GameplayEnums.EGameMode.MODE_SURVIVAL
		or mode_id == GameplayEnums.EGameMode.MODE_HEDGEHOG
		or mode_id == GameplayEnums.EGameMode.MODE_CAPTAIN
		or mode_id == GameplayEnums.EGameMode.MODE_TIME_BOMB
	)


func _init() -> void:
	position = Vector2.ZERO
	custom_minimum_size = Vector2(800.0, 600.0)
	size = Vector2(800.0, 600.0)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	z_index = 62
	_build_ui()


func _build_ui() -> void:
	_panel = CAUIPanel.new(5003, Vector2(182.0, 78.0), FULL_FALLBACK_SIZE)
	_panel.draw_fallback_frame = false
	add_child(_panel)

	# Back overlay draws password input backdrop strictly behind _password_edit
	_back_overlay = Control.new()
	_back_overlay.position = Vector2.ZERO
	_back_overlay.size = FULL_FALLBACK_SIZE
	_back_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_back_overlay.z_index = 1
	_back_overlay.draw.connect(_draw_back_overlay)
	_panel.add_child(_back_overlay)

	# 6 Mode buttons for Full CModifyRoomInfoDlg (IDs 5006..5011)
	_btn_mode_normal = CACtrlButton.new(5006, Vector2(43.0, 77.0))
	_btn_mode_normal.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_RADIO_TAB
	_btn_mode_normal.no_fallback_draw = true
	_btn_mode_normal.fixed_hitbox_size = Vector2(180.0, 188.0)
	_btn_mode_normal.click_sound_wave = "Bt_c_Pop"
	_btn_mode_normal.hover_sound_wave = "Bt_r_Default"
	_btn_mode_normal.z_index = 4
	_btn_mode_normal.pressed.connect(func() -> void: _select_full_mode(GameplayEnums.EGameMode.MODE_NORMAL))
	_panel.add_child(_btn_mode_normal)

	_btn_mode_gametype = CACtrlButton.new(5007, Vector2(230.0, 77.0))
	_btn_mode_gametype.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_RADIO_TAB
	_btn_mode_gametype.no_fallback_draw = true
	_btn_mode_gametype.fixed_hitbox_size = Vector2(164.0, 188.0)
	_btn_mode_gametype.click_sound_wave = "Bt_c_Pop"
	_btn_mode_gametype.hover_sound_wave = "Bt_r_Default"
	_btn_mode_gametype.z_index = 4
	_btn_mode_gametype.pressed.connect(func() -> void:
		if not is_sub_gametype_mode(selected_mode):
			_select_full_mode(GameplayEnums.EGameMode.MODE_SURVIVAL)
	)
	_panel.add_child(_btn_mode_gametype)

	_sub_mode_btns.clear()
	for i: int in range(FULL_SUB_MODE_DEFS.size()):
		var sdef: Dictionary = FULL_SUB_MODE_DEFS[i]
		var sbtn := CACtrlButton.new(int(sdef["ctrl_id"]), Vector2(247.0, 121.0 + float(i) * 32.0))
		sbtn.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_RADIO_TAB
		sbtn.no_fallback_draw = true
		sbtn.fixed_hitbox_size = Vector2(130.0, 26.0)
		sbtn.click_sound_wave = "Bt_c_Pop"
		sbtn.hover_sound_wave = "Bt_r_Default"
		sbtn.z_index = 6
		var cap_mode: int = int(sdef["mode_id"])
		sbtn.pressed.connect(func() -> void: _select_full_mode(cap_mode))
		_panel.add_child(sbtn)
		_sub_mode_btns.append(sbtn)

	# Front overlay draws selection highlight (RoomInfo_On) and sub-mode icons + Vietnamese names
	_front_overlay = Control.new()
	_front_overlay.position = Vector2.ZERO
	_front_overlay.size = FULL_FALLBACK_SIZE
	_front_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_front_overlay.z_index = 8
	_front_overlay.draw.connect(_draw_front_overlay)
	_panel.add_child(_front_overlay)

	# Room title edit (Full ID 5003: (138, 285, 250, 19); Simple ID 5000: (121, 76, 275, 19))
	_title_edit = CACtrlEdit.new(5003, 22, false)
	_title_edit.no_fallback_draw = true
	_title_edit.z_index = 10
	_title_edit.set_orig_rect(138.0, 285.0, 250.0, 19.0)
	_title_edit.apply_orig_style(false, 10)
	_title_edit.text_changed.connect(func(_nt: String) -> void: _sync_ok_enabled())
	_title_edit.text_submitted.connect(func(_nt: String) -> void: confirm())
	_panel.add_child(_title_edit)

	# Rule checkboxes/radios (Full: 5000 Manner (137,310), 5001 Free (226,310), 5002 Random (315,310))
	_rule_manner_toggle = CACtrlToggle.new(5000, CACtrlToggle.EToggleMode.MODE_RADIO, "", true)
	_rule_manner_toggle.no_fallback_draw = true
	_rule_manner_toggle.group_id = 5000
	_rule_manner_toggle.z_index = 10
	_rule_manner_toggle.toggled_state.connect(func(on: bool) -> void:
		if on:
			rule_mode = 1
	)
	_panel.add_child(_rule_manner_toggle)

	_rule_free_toggle = CACtrlToggle.new(5001, CACtrlToggle.EToggleMode.MODE_RADIO, "", false)
	_rule_free_toggle.no_fallback_draw = true
	_rule_free_toggle.group_id = 5000
	_rule_free_toggle.z_index = 10
	_rule_free_toggle.toggled_state.connect(func(on: bool) -> void:
		if on:
			rule_mode = 0
	)
	_panel.add_child(_rule_free_toggle)

	_rule_random_toggle = CACtrlToggle.new(5002, CACtrlToggle.EToggleMode.MODE_RADIO, "", false)
	_rule_random_toggle.no_fallback_draw = true
	_rule_random_toggle.group_id = 5000
	_rule_random_toggle.z_index = 10
	_rule_random_toggle.toggled_state.connect(func(on: bool) -> void:
		if on:
			rule_mode = 2
	)
	_panel.add_child(_rule_random_toggle)

	var peers: Array[CACtrlToggle] = [_rule_manner_toggle, _rule_free_toggle, _rule_random_toggle]
	for pt: CACtrlToggle in peers:
		pt.set_radio_peers(peers)

	# Private checkbox (Full ID 5004: (137, 338); Simple ID 5003: (281, 155))
	_private_toggle = CACtrlToggle.new(5004, CACtrlToggle.EToggleMode.MODE_CHECKBOX, "", false)
	_private_toggle.no_fallback_draw = true
	_private_toggle.z_index = 10
	_private_toggle.toggled_state.connect(func(on: bool) -> void:
		is_private_room = on
		_sync_password_visibility()
	)
	_panel.add_child(_private_toggle)

	# Password edit (Full ID 5005: (279, 339, 100, 19); Simple ID 5004: (121, 130, 275, 19))
	_password_edit = CACtrlEdit.new(5005, 8, true)
	_password_edit.no_fallback_draw = true
	_password_edit.z_index = 10
	_password_edit.set_orig_rect(279.0, 339.0, 100.0, 19.0)
	_password_edit.apply_orig_style(false, 10)
	_password_edit.text_submitted.connect(func(_nt: String) -> void: confirm())
	_panel.add_child(_password_edit)

	# OK (ID 1) & Cancel (ID 2)
	_btn_ok = CACtrlButton.new(1, Vector2(116.0, 384.0))
	_btn_ok.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
	_btn_ok.no_fallback_draw = true
	_btn_ok.click_sound_wave = "Bt_c_Success"
	_btn_ok.hover_sound_wave = "Bt_r_Default"
	_btn_ok.z_index = 10
	_btn_ok.pressed.connect(confirm)
	_panel.add_child(_btn_ok)

	_btn_cancel = CACtrlButton.new(2, Vector2(231.0, 384.0))
	_btn_cancel.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
	_btn_cancel.no_fallback_draw = true
	_btn_cancel.click_sound_wave = "Bt_c_Cancle"
	_btn_cancel.hover_sound_wave = "Bt_r_Default"
	_btn_cancel.z_index = 10
	_btn_cancel.pressed.connect(cancel)
	_panel.add_child(_btn_cancel)

	# Outlined C++ labels (sub_62F2A5 / sub_630B1E)
	_lbl_title = _make_field_label(5101, "Tên phòng")
	_lbl_mode = _make_field_label(5102, "Chế độ")
	_lbl_password = _make_field_label(5103, "Mật khẩu")
	_lbl_manner = _make_field_label(5104, "Lịch sự")
	_lbl_free = _make_field_label(5105, "Tự do")
	_lbl_random = _make_field_label(5106, "Ngẫu nhiên")
	_lbl_private = _make_field_label(5107, "Phòng khóa")


func _make_field_label(ctrl_id: int, txt: String) -> CACtrlLabel:
	var lbl := CACtrlLabel.new(ctrl_id, txt, Vector2.ZERO)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.z_index = 9
	lbl.apply_outline_style(11, Color.WHITE, Color(0.0, 0.25, 0.52), 2, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_CENTER)
	_panel.add_child(lbl)
	return lbl


func bind_image_lib(p_img_lib: CAImageLib) -> void:
	img_lib = p_img_lib
	_refresh_sprites()


func _load_bg_candidate(rel_path: String) -> CAImageResource:
	if img_lib == null or rel_path.is_empty():
		return null
	var res: CAImageResource = img_lib.load_sprite(rel_path)
	if res != null and res.is_valid():
		return res
	var bmp: CAImageResource = img_lib.load_static_bitmap(rel_path)
	if bmp != null and bmp.is_valid():
		return bmp
	return null


func _is_room_info_bg_entry_name(entry_name: String) -> bool:
	var low: String = entry_name.to_lower()
	if low.contains("pwd") or low.contains("pass") or low.contains("icon") or low.contains("btn") or low.contains("bt_") or low.ends_with("_on"):
		return false
	return (
		low.begins_with("dlg_pre-r")
		or low.begins_with("dlg_pre_r")
		or low.begins_with("dlg_room")
		or low.contains("roominfo")
		or low.contains("room_info")
		or low.contains("modifyroom")
	)


func _discover_room_info_bgs() -> void:
	_bg_full_res = null
	_bg_simple_res = null
	_bg_full_path = ""
	_bg_simple_path = ""
	if img_lib == null:
		return

	# 1. Try registry candidates first (preserving exact C++ priority)
	for cand_v: Variant in CAUISkinRegistry.get_dialog_backgrounds("prepare_room_info_dlg"):
		var cand: String = str(cand_v)
		var r: CAImageResource = _load_bg_candidate(cand)
		if r != null and r.is_valid():
			var sz: Vector2 = r.get_frame_size(0)
			if sz.x >= 280.0 and sz.y >= 320.0:
				_bg_full_res = r
				_bg_full_path = cand
				break

	for cand_v: Variant in CAUISkinRegistry.get_dialog_backgrounds("prepare_room_info_simple_dlg"):
		var cand: String = str(cand_v)
		var r: CAImageResource = _load_bg_candidate(cand)
		if r != null and r.is_valid():
			var sz: Vector2 = r.get_frame_size(0)
			if sz.x >= 280.0 and sz.y >= 160.0 and sz.y <= 340.0:
				_bg_simple_res = r
				_bg_simple_path = cand
				break

	# 2. Dynamically scan fx/Prepare/ for any Dlg_PRE-R* / Dlg_*Room* sprites on disk
	var prep_entries: Array[String] = img_lib.list_entries("Prepare", "fx")
	var prep_dlgs: Array[String] = []
	var best_full_score: float = 999999.0
	var best_simple_score: float = 999999.0
	for entry: String in prep_entries:
		var low: String = entry.to_lower()
		if low.begins_with("dlg") or low.contains("room"):
			prep_dlgs.append(entry)
		if not _is_room_info_bg_entry_name(entry):
			continue
		var rel: String = "Prepare/" + entry
		var r: CAImageResource = _load_bg_candidate(rel)
		if r == null or not r.is_valid():
			continue
		var sz: Vector2 = r.get_frame_size(0)
		if sz.x < 260.0 or sz.y < 150.0:
			continue
		var is_simple_name: bool = low.contains("simple") or low.ends_with("_s") or low.ends_with("01")
		if _bg_full_res == null:
			var fscore: float = absf(sz.y - FULL_FALLBACK_SIZE.y) + absf(sz.x - FULL_FALLBACK_SIZE.x) * 0.25
			if is_simple_name:
				fscore += 180.0
			if fscore < best_full_score:
				best_full_score = fscore
				_bg_full_res = r
				_bg_full_path = rel
		if _bg_simple_res == null:
			var sscore: float = absf(sz.y - SIMPLE_FALLBACK_SIZE.y) + absf(sz.x - SIMPLE_FALLBACK_SIZE.x) * 0.25
			if not is_simple_name and sz.y > 340.0:
				sscore += 220.0
			if sscore < best_simple_score:
				best_simple_score = sscore
				_bg_simple_res = r
				_bg_simple_path = rel

	# 3. C++ sub_6308D5 fallback: Lobby/Dlg_LB-NMCreate / Lobby/Dlg_Creat* when Prepare/ has no distinct simple/full frame
	if _bg_full_res == null or _bg_simple_res == null:
		var lobby_entries: Array[String] = img_lib.list_entries("Lobby", "fx")
		var lobby_full_cands: Array[String] = ["Lobby/Dlg_Creat_MS2", "Lobby/Dlg_LB-MMCreate", "Lobby/Dlg_LB-NMCreate"]
		var lobby_simple_cands: Array[String] = ["Lobby/Dlg_LB-NMCreate", "Lobby/Dlg_LB-Create", "Lobby/Dlg_Creat_MS2"]
		for le: String in lobby_entries:
			var llow: String = le.to_lower()
			if llow.begins_with("dlg_") and (llow.contains("creat") or llow.contains("room")):
				var lrel: String = "Lobby/" + le
				if not lobby_full_cands.has(lrel):
					lobby_full_cands.append(lrel)
				if not lobby_simple_cands.has(lrel):
					lobby_simple_cands.append(lrel)
		if _bg_full_res == null:
			for cand: String in lobby_full_cands:
				var r: CAImageResource = _load_bg_candidate(cand)
				if r != null and r.is_valid():
					var sz: Vector2 = r.get_frame_size(0)
					if sz.x >= 280.0 and sz.y >= 300.0:
						_bg_full_res = r
						_bg_full_path = cand
						break
		if _bg_simple_res == null:
			for cand: String in lobby_simple_cands:
				var r: CAImageResource = _load_bg_candidate(cand)
				if r != null and r.is_valid():
					var sz: Vector2 = r.get_frame_size(0)
					if sz.x >= 260.0 and sz.y >= 160.0:
						_bg_simple_res = r
						_bg_simple_path = cand
						break

	# Final cross-fallback if only one variant existed on disk
	if _bg_full_res == null and _bg_simple_res != null:
		_bg_full_res = _bg_simple_res
		_bg_full_path = _bg_simple_path
	if _bg_simple_res == null and _bg_full_res != null:
		_bg_simple_res = _bg_full_res
		_bg_simple_path = _bg_full_path

	if not _bg_logged and not prep_entries.is_empty():
		_bg_logged = true
		var full_sz: Vector2 = _bg_full_res.get_frame_size(0) if _bg_full_res != null else Vector2.ZERO
		var simp_sz: Vector2 = _bg_simple_res.get_frame_size(0) if _bg_simple_res != null else Vector2.ZERO
		print("[ModifyRoomInfoDlgView] Prepare Dlg entries=", prep_dlgs, " | full=", _bg_full_path, " ", full_sz, " | simple=", _bg_simple_path, " ", simp_sz)


func _refresh_sprites() -> void:
	if img_lib == null:
		return
	_discover_room_info_bgs()
	_pwd_bg_full_res = img_lib.load_sprite_candidates(CAUISkinRegistry.get_dialog_backgrounds("prepare_room_info_pwd_bg"))
	_pwd_bg_simple_res = img_lib.load_sprite_candidates(CAUISkinRegistry.get_dialog_backgrounds("prepare_room_info_simple_pwd_bg"))
	_mode_on_res = img_lib.load_sprite_candidates(CAUISkinRegistry.get_dialog_backgrounds("prepare_room_info_on"))
	_sub_icon_res.clear()
	for sdef: Dictionary in FULL_SUB_MODE_DEFS:
		var icon_r: CAImageResource = img_lib.load_sprite_candidates(CAUISkinRegistry.get_button_candidates(str(sdef["icon"])))
		_sub_icon_res.append(icon_r)

	CAUISkinRegistry.bind_button(_btn_mode_normal, img_lib, "prepare_room_info_mode_normal", "Cổ điển", Vector2(180.0, 188.0), "blue", false)
	CAUISkinRegistry.bind_button(_btn_mode_gametype, img_lib, "prepare_room_info_mode_gametype", "Kiểu chơi", Vector2(164.0, 188.0), "blue", false)
	for i: int in range(mini(_sub_mode_btns.size(), FULL_SUB_MODE_DEFS.size())):
		var sbtn: CACtrlButton = _sub_mode_btns[i]
		var has_spr: bool = CAUISkinRegistry.bind_button(sbtn, img_lib, "prepare_room_info_mode_sub", str(FULL_SUB_MODE_DEFS[i]["label"]), Vector2(130.0, 26.0), "blue", false)
		if has_spr:
			sbtn.text = ""

	var cb_cands: Array = CAUISkinRegistry.get_button_candidates("create_checkbox")
	_rule_manner_toggle.bind_sprite(img_lib, cb_cands)
	_rule_free_toggle.bind_sprite(img_lib, cb_cands)
	_rule_random_toggle.bind_sprite(img_lib, cb_cands)
	_private_toggle.bind_sprite(img_lib, cb_cands)

	CAUISkinRegistry.bind_button(_btn_ok, img_lib, "common_ok", "Đồng ý", Vector2(96.0, 28.0), "gold", false)
	CAUISkinRegistry.bind_button(_btn_cancel, img_lib, "common_cancel", "Hủy", Vector2(96.0, 28.0), "blue", false)
	_apply_layout()


func open_dialog(state: Dictionary) -> void:
	var mode_id: int = int(state.get("mode_id", GameplayEnums.EGameMode.MODE_NORMAL))
	is_simple_mode = should_use_simple_dialog(mode_id)
	selected_mode = mode_id
	rule_mode = clampi(int(state.get("rule_mode", 1)), 0, 2)
	var title_str: String = str(state.get("room_title", "")).strip_edges()
	var pwd_str: String = str(state.get("room_password", ""))
	is_private_room = bool(state.get("room_private", not pwd_str.is_empty()))

	if is_simple_mode:
		sim_dialog = SimpleModifyRoomInfoDlg.new()
		if rule_mode == 2:
			rule_mode = 1
	else:
		sim_dialog = ModifyRoomInfoDlg.new()
		if selected_mode != GameplayEnums.EGameMode.MODE_NORMAL and rule_mode == 2:
			rule_mode = 1
	sim_dialog.create({"id": 5003, "simple": is_simple_mode}, true)
	sim_dialog.room_title = title_str
	sim_dialog.room_password = pwd_str

	_title_edit.text = title_str
	_password_edit.text = pwd_str
	_private_toggle.set_checked(is_private_room, false)

	_apply_layout()
	_sync_mode_visuals()
	_sync_rule_toggles()
	_sync_password_visibility()
	_sync_ok_enabled()
	visible = true


func _apply_layout() -> void:
	var fallback_sz: Vector2 = SIMPLE_FALLBACK_SIZE if is_simple_mode else FULL_FALLBACK_SIZE
	if img_lib != null and _bg_full_res == null and _bg_simple_res == null:
		_discover_room_info_bgs()
	var loaded_bg: CAImageResource = _bg_simple_res if is_simple_mode else _bg_full_res
	if loaded_bg != null and loaded_bg.is_valid():
		_panel.set_bg_image(loaded_bg, true)
	else:
		_panel.set_bg_image(null, false)
		_panel.custom_minimum_size = fallback_sz
		_panel.size = fallback_sz

	var psz: Vector2 = _panel.size
	if psz.x <= 1.0 or psz.y <= 1.0:
		psz = fallback_sz
		_panel.size = psz
	_panel.position = Vector2(roundf((800.0 - psz.x) * 0.5), roundf((600.0 - psz.y) * 0.5))
	if _back_overlay != null:
		_back_overlay.size = psz
	if _front_overlay != null:
		_front_overlay.size = psz

	var show_full: bool = not is_simple_mode
	_btn_mode_normal.visible = show_full
	_btn_mode_gametype.visible = show_full
	for sbtn: CACtrlButton in _sub_mode_btns:
		sbtn.visible = show_full
	_rule_random_toggle.visible = show_full
	_lbl_random.visible = show_full

	if is_simple_mode:
		# CSimpleModifyRoomInfoDlg exact C++ coordinates (ca_part1.c:458530-459200)
		_title_edit.control_id = 5000
		_title_edit.set_orig_rect(121.0, 76.0, 275.0, 19.0)
		_rule_manner_toggle.control_id = 5001
		_rule_manner_toggle.set_orig_pos(119.0, 101.0)
		_rule_free_toggle.control_id = 5002
		_rule_free_toggle.set_orig_pos(281.0, 101.0)
		_private_toggle.control_id = 5003
		_private_toggle.set_orig_pos(281.0, 155.0)
		_password_edit.control_id = 5004
		_password_edit.set_orig_rect(121.0, 130.0, 275.0, 19.0)
		_btn_ok.set_orig_pos(98.0, 195.0)
		_btn_cancel.set_orig_pos(214.0, 195.0)

		_lbl_title.set_orig_rect(44.0, 76.0, 72.0, 18.0)
		_lbl_mode.set_orig_rect(44.0, 103.0, 72.0, 18.0)
		_lbl_password.set_orig_rect(44.0, 130.0, 72.0, 18.0)
		_lbl_manner.set_orig_rect(159.0, 103.0, 108.0, 18.0)
		_lbl_free.set_orig_rect(321.0, 103.0, 90.0, 18.0)
		_lbl_private.set_orig_rect(321.0, 156.0, 96.0, 18.0)
	else:
		# CModifyRoomInfoDlg exact C++ coordinates (ca_part1.c:457154-458422)
		_btn_mode_normal.set_orig_pos(43.0, 77.0)
		_btn_mode_gametype.set_orig_pos(230.0, 77.0)
		for i: int in range(_sub_mode_btns.size()):
			_sub_mode_btns[i].set_orig_pos(247.0, 121.0 + float(i) * 32.0)

		_title_edit.control_id = 5003
		_title_edit.set_orig_rect(138.0, 285.0, 250.0, 19.0)
		_rule_manner_toggle.control_id = 5000
		_rule_manner_toggle.set_orig_pos(137.0, 310.0)
		_rule_free_toggle.control_id = 5001
		_rule_free_toggle.set_orig_pos(226.0, 310.0)
		_rule_random_toggle.control_id = 5002
		_rule_random_toggle.set_orig_pos(315.0, 310.0)
		_private_toggle.control_id = 5004
		_private_toggle.set_orig_pos(137.0, 338.0)
		_password_edit.control_id = 5005
		_password_edit.set_orig_rect(279.0, 339.0, 100.0, 19.0)
		_btn_ok.set_orig_pos(116.0, 384.0)
		_btn_cancel.set_orig_pos(231.0, 384.0)

		_lbl_title.set_orig_rect(54.0, 286.0, 78.0, 18.0)
		_lbl_mode.set_orig_rect(54.0, 313.0, 78.0, 18.0)
		_lbl_password.set_orig_rect(54.0, 340.0, 78.0, 18.0)
		_lbl_manner.set_orig_rect(174.0, 313.0, 52.0, 18.0)
		_lbl_free.set_orig_rect(264.0, 313.0, 50.0, 18.0)
		_lbl_random.set_orig_rect(354.0, 312.0, 74.0, 18.0)
		_lbl_private.set_orig_rect(174.0, 340.0, 92.0, 18.0)

	if _back_overlay != null:
		_back_overlay.queue_redraw()
	if _front_overlay != null:
		_front_overlay.queue_redraw()


func _select_full_mode(mode_id: int) -> void:
	if is_simple_mode:
		return
	selected_mode = mode_id
	# C++ sub_62EC33: Random rule (5002) is only allowed in MODE_NORMAL
	if selected_mode != GameplayEnums.EGameMode.MODE_NORMAL and rule_mode == 2:
		rule_mode = 1
	_sync_mode_visuals()
	_sync_rule_toggles()


func _sync_mode_visuals() -> void:
	if is_simple_mode:
		return
	var is_sub: bool = is_sub_gametype_mode(selected_mode)
	_btn_mode_normal.set_selected(selected_mode == GameplayEnums.EGameMode.MODE_NORMAL)
	_btn_mode_gametype.set_selected(is_sub)
	for i: int in range(mini(_sub_mode_btns.size(), FULL_SUB_MODE_DEFS.size())):
		var mid: int = int(FULL_SUB_MODE_DEFS[i]["mode_id"])
		_sub_mode_btns[i].set_selected(selected_mode == mid)
	if _front_overlay != null:
		_front_overlay.queue_redraw()


func _sync_rule_toggles() -> void:
	var allow_random: bool = (not is_simple_mode) and (selected_mode == GameplayEnums.EGameMode.MODE_NORMAL)
	if not allow_random and rule_mode == 2:
		rule_mode = 1
	_rule_manner_toggle.set_checked(rule_mode == 1, false)
	_rule_free_toggle.set_checked(rule_mode == 0, false)
	_rule_random_toggle.set_checked(rule_mode == 2, false)
	_rule_random_toggle.set_enabled(allow_random)
	_lbl_random.modulate = Color.WHITE if allow_random else Color(0.65, 0.72, 0.80, 0.85)


func _sync_password_visibility() -> void:
	_password_edit.visible = is_private_room
	_password_edit.editable = is_private_room
	if not is_private_room:
		_password_edit.text = ""
	if _back_overlay != null:
		_back_overlay.queue_redraw()


func _sync_ok_enabled() -> void:
	var has_title: bool = not _title_edit.text.strip_edges().is_empty()
	_btn_ok.enable_btn(has_title)


func _draw_back_overlay() -> void:
	if not is_private_room or _back_overlay == null:
		return
	var res: CAImageResource = _pwd_bg_simple_res if is_simple_mode else _pwd_bg_full_res
	if res == null or not res.is_valid():
		return
	var fidx: int = 0 if is_simple_mode else (1 if res.get_frame_count() > 1 else 0)
	var tex: Texture2D = res.get_frame_texture_wrapped(fidx)
	if tex != null:
		var anchor: Vector2 = Vector2(114.0, 124.0) if is_simple_mode else Vector2(273.0, 334.0)
		_back_overlay.draw_texture(tex, anchor + res.get_frame_offset_wrapped(fidx))


func _draw_front_overlay() -> void:
	if is_simple_mode or _front_overlay == null:
		return
	# Selection highlight overlay (Prepare/RoomInfo_On or Lobby/Gametype_On)
	if _mode_on_res != null and _mode_on_res.is_valid():
		var on_tex: Texture2D = _mode_on_res.get_frame_texture_wrapped(0)
		if on_tex != null:
			var on_pos: Vector2 = Vector2(43.0, 77.0) if selected_mode == GameplayEnums.EGameMode.MODE_NORMAL else Vector2(230.0, 77.0)
			_front_overlay.draw_texture(on_tex, on_pos + _mode_on_res.get_frame_offset_wrapped(0))
	# Sub-mode icons + Vietnamese labels (sub_62F2A5)
	var font: Font = ThemeDB.fallback_font
	for i: int in range(FULL_SUB_MODE_DEFS.size()):
		var y_row: float = 121.0 + float(i) * 32.0
		if i < _sub_icon_res.size() and _sub_icon_res[i] != null and _sub_icon_res[i].is_valid():
			var itex: Texture2D = _sub_icon_res[i].get_frame_texture_wrapped(0)
			if itex != null:
				_front_overlay.draw_texture(itex, Vector2(266.0, y_row) + _sub_icon_res[i].get_frame_offset_wrapped(0))
		if font != null:
			var is_sel: bool = (selected_mode == int(FULL_SUB_MODE_DEFS[i]["mode_id"]))
			var txt: String = str(FULL_SUB_MODE_DEFS[i]["label"])
			var col: Color = Color(1.0, 0.94, 0.35) if is_sel else Color.WHITE
			_front_overlay.draw_string_outline(font, Vector2(295.0, y_row + 18.0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, 2, Color(0.0, 0.18, 0.42))
			_front_overlay.draw_string(font, Vector2(295.0, y_row + 18.0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, col)


func confirm() -> void:
	var clean_title: String = _title_edit.text.strip_edges()
	if clean_title.is_empty():
		return
	var pwd: String = _password_edit.text if is_private_room else ""
	if sim_dialog != null:
		sim_dialog.apply_changes(clean_title, pwd, rule_mode != 0)
	var result: Dictionary = {
		"title": clean_title,
		"password": pwd,
		"is_private": is_private_room,
		"rule_mode": rule_mode,
		"mode_id": selected_mode,
		"is_simple": is_simple_mode,
	}
	visible = false
	room_info_applied.emit(result)
	dialog_closed.emit()


func cancel() -> void:
	if sim_dialog != null:
		sim_dialog.close()
	visible = false
	dialog_closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey:
		var kev: InputEventKey = event as InputEventKey
		if kev.pressed and not kev.echo and kev.keycode == KEY_ESCAPE:
			cancel()
			get_viewport().set_input_as_handled()
