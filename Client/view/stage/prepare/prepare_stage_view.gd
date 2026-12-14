# @orig_class: CPrepareStage, CHiddenCatchPrepareStage, CHiddenCatchSinglePrepareStage, CPrepareStrategy, CPrepareStrategyDefault, CPrepareStrategyAIBattle, CPrepareStrategyBonusMap, CPrepareStrategyCAHero, CPrepareStrategyRPG, CPrepareStrategyStageClear, CPrepareStrategySuperFighter
# @port_phase: P3_3_LOBBY_PREPARE
class_name PrepareStageView
extends CAStageBaseView

# Authentic 800x600 Crazy Arcade Prepare Room Screen mirroring CPrepareStage.
# Exact C++ coordinates:
#   Title: (30, 9, 402, 20)
#   Room Info: (344, 61)
#   Slots 2x4: x = 27, 133, 239, 345 ; y = 94, 239 (102x140 each)
#   Character grid 4x3: x = 487, 559, 631, 703 ; y = 113, 160, 207 (72x47 each)
#   Map thumbnail: (536, 306, 144, 105)
#   Select map button: (646, 428)
#   Ready / Start button: (512, 494)
#   AutoReady CheckBox: (719, 525)
#   MsgView: (28, 396, 391, 116)
#   ChatEdit: (145, 528, 245, 18) & Speaker: (398, 520)

signal start_match_requested
signal leave_room_requested
signal open_map_select_requested
signal mode_changed(mode_id: int)
signal char_selected(char_id: int)
signal team_selected(team_id: int)
signal prepare_chat_sent(channel: int, target: String, msg: String)
signal feature_dialog_requested(dialog_key: String)

const SLOT_X: Array[float] = [27.0, 133.0, 239.0, 345.0]
const SLOT_Y: Array[float] = [94.0, 239.0]
const CHAR_X: Array[float] = [487.0, 559.0, 631.0, 703.0]
const CHAR_Y: Array[float] = [113.0, 160.0, 207.0]

var _header_lbl: CACtrlLabel = null
var _slot_views: Array[CASlotViewerView] = []
var _char_btns: Array[CACtrlButton] = []
var _char_imgs: Array[CACtrlImage] = []
var _team_btns: Array[CACtrlButton] = []
var _map_info_lbl: CACtrlLabel = null
var _map_thumb: CACtrlImage = null
var _mode_combo: CACtrlListCombo = null
var _msg_view: CACtrlMsgView = null
var _chat_edit: CACtrlChatEdit = null
var _scroll_bar: CACtrlScrollBar = null
var _global_bar: CACtrlGlobalBar = null
var _auto_ready_chk: CACtrlToggle = null
var _btn_roominfo: CACtrlButton = null
var _btn_start: CACtrlButton = null
var _btn_leave: CACtrlButton = null
var _btn_map: CACtrlButton = null
var _btn_speaker: CACtrlButton = null


func _init() -> void:
	super._init("PrepareStage")
	_build_ui()


func refresh_assets() -> void:
	load_stage_background(CAUISkinRegistry.get_stage_backgrounds("prepare"))
	for sv: CASlotViewerView in _slot_views:
		sv.set_transparent_over_sprite(has_bg_sprite)
	if img_lib != null:
		CAUISkinRegistry.bind_button(_btn_leave, img_lib, "prepare_leave", "RỜI PHÒNG", Vector2(78.0, 26.0), "red", false)
		CAUISkinRegistry.bind_button(_btn_roominfo, img_lib, "prepare_roominfo", "Thông tin", Vector2(88.0, 24.0), "blue", false)
		CAUISkinRegistry.bind_button(_btn_map, img_lib, "prepare_map", "CHỌN BẢN ĐỒ", Vector2(128.0, 30.0), "blue", false)
		CAUISkinRegistry.bind_button(_btn_start, img_lib, "prepare_start", "BẮT ĐẦU", Vector2(198.0, 48.0), "gold", false)
		CAUISkinRegistry.bind_button(_btn_speaker, img_lib, "lobby_speaker", "Loa", Vector2(28.0, 24.0), "gold", false)
		if _auto_ready_chk != null:
			_auto_ready_chk.bind_sprite(img_lib, CAUISkinRegistry.get_button_candidates("prepare_autoready"))
		for ci in range(_char_imgs.size()):
			var spr: String = CharacterCatalog.get_char_select_sprite(ci)
			_char_imgs[ci].bind_sprite(img_lib, [spr], _char_imgs[ci].orig_pos, false, Vector2(68.0, 43.0), false, false)
		for ti in range(_team_btns.size()):
			CAUISkinRegistry.bind_button(_team_btns[ti], img_lib, "prepare_team_%d" % ti, str(ti + 1), Vector2(22.0, 22.0), "card", false)
		if _global_bar != null:
			_global_bar.bind_assets(img_lib)
			_global_bar.configure_for_stage("prepare")


func sync_room_state(room_title: String, map_name: String, slot_entries: Array) -> void:
	if _header_lbl != null:
		_header_lbl.text = "PHÒNG CHỜ — " + room_title
	if _map_info_lbl != null:
		_map_info_lbl.text = "Bản đồ: " + map_name
	if _map_thumb != null and img_lib != null:
		var tres: CAImageResource = CAUISkinRegistry.resolve_theme_preview(img_lib, map_name)
		_map_thumb.bind_image(tres, Vector2(536.0, 306.0), false, false)
	for i in range(_slot_views.size()):
		var sv: CASlotViewerView = _slot_views[i]
		if i < slot_entries.size() and slot_entries[i] is Dictionary:
			var entry: Dictionary = (slot_entries[i] as Dictionary).duplicate(true)
			if i == 0 and ctx != null and not entry.has("loadout"):
				var cid: int = int(entry.get("char_id", ctx.selected_character_id))
				entry["loadout"] = ctx.get_active_cosmetic_loadout(cid)
			sv.apply_slot_data(entry, img_lib)
		else:
			sv.set_empty()


func _build_ui() -> void:
	# Header Room Title: sub_67BE81 (30, 9, 402, 20)
	_header_lbl = CACtrlLabel.new(3301, "PHÒNG CHỜ (CPrepareStage)", Vector2(30.0, 9.0))
	_header_lbl.set_orig_rect(30.0, 9.0, 402.0, 20.0)
	_header_lbl.apply_outline_style(13, Color(1.0, 0.96, 0.72), Color(0.05, 0.16, 0.38), 2)
	add_child(_header_lbl)

	# Leave / RoomInfo buttons
	_btn_leave = CACtrlButton.new(3351, Vector2(706.0, 8.0))
	_btn_leave.click_sound_wave = "Bt_c_Out"
	_btn_leave.bind_sprite(null, [], Vector2(706.0, 8.0), "RỜI PHÒNG", Vector2(82.0, 26.0), "red", true)
	_btn_leave.pressed.connect(func() -> void: leave_room_requested.emit())
	add_child(_btn_leave)

	_btn_roominfo = CACtrlButton.new(3003, Vector2(344.0, 61.0))
	_btn_roominfo.bind_sprite(null, [], Vector2(344.0, 61.0), "Thông tin", Vector2(90.0, 24.0), "blue", true)
	_btn_roominfo.pressed.connect(func() -> void: open_map_select_requested.emit())
	add_child(_btn_roominfo)

	# Team Selector Strip (x=28..228, y=58)
	for ti in range(8):
		var tb := CACtrlButton.new(3310 + ti, Vector2(28.0 + float(ti) * 24.0, 58.0))
		tb.bind_sprite(null, [], Vector2(28.0 + float(ti) * 24.0, 58.0), str(ti + 1), Vector2(22.0, 22.0), "card", true)
		var t_cap: int = ti
		tb.pressed.connect(func() -> void: team_selected.emit(t_cap))
		add_child(tb)
		_team_btns.append(tb)

	# 8 Player Slots (x=27,133,239,345 ; y=94,239 ; 102x140 each)
	for i in range(8):
		var col: int = i % 4
		var row: int = i / 4
		var sv := CASlotViewerView.new(i)
		sv.position = Vector2(SLOT_X[col], SLOT_Y[row])
		add_child(sv)
		_slot_views.append(sv)

	# Character 4x3 Grid (x=487,559,631,703 ; y=113,160,207 ; 72x47)
	for ci in range(8):
		var c_col: int = ci % 4
		var c_row: int = ci / 4
		var c_pos := Vector2(CHAR_X[c_col], CHAR_Y[c_row])
		var c_img := CACtrlImage.new(3320 + ci, c_pos + Vector2(2.0, 2.0), Vector2(68.0, 43.0))
		c_img.keep_aspect = true
		c_img.fallback_fill = Color(0.16, 0.42, 0.78, 0.35)
		c_img.fallback_border = Color(0.42, 0.76, 1.0, 0.65)
		add_child(c_img)
		_char_imgs.append(c_img)

		var cb := CACtrlButton.new(3330 + ci, c_pos)
		cb.bind_sprite(null, [], c_pos, CAAvatarRenderer.CHAR_SPRITE_PREFIXES[ci].substr(0, 3), Vector2(72.0, 47.0), "card", true)
		cb.modulate = Color(1.0, 1.0, 1.0, 0.25)
		var c_cap: int = ci
		cb.pressed.connect(func() -> void: char_selected.emit(c_cap))
		add_child(cb)
		_char_btns.append(cb)

	# Mode Dropdown (y=266, x=487)
	_mode_combo = CACtrlListCombo.new(3353, CACtrlListCombo.EListMode.MODE_COMBOBOX, Vector2(288.0, 26.0))
	_mode_combo.position = Vector2(487.0, 266.0)
	for lbl_m: String in ["Thường (Cổ điển)", "Săn Boss", "Đại dịch Zombie", "Cướp Cờ Vàng", "Đột kích RPG"]:
		_mode_combo.add_entry(lbl_m)
	_mode_combo.item_selected.connect(func(idx: int, _t: String) -> void: mode_changed.emit(idx))
	add_child(_mode_combo)

	# Map Preview 144x105 (536, 306) & Label (488, 412) & SelectMap (646, 428)
	_map_thumb = CACtrlImage.new(3355, Vector2(536.0, 306.0), Vector2(144.0, 105.0))
	_map_thumb.keep_aspect = true
	_map_thumb.fallback_fill = Color(0.10, 0.30, 0.58, 0.50)
	_map_thumb.fallback_border = Color(0.48, 0.78, 1.0, 0.75)
	add_child(_map_thumb)

	_map_info_lbl = CACtrlLabel.new(3356, "Bản đồ: Patrit01", Vector2(488.0, 418.0))
	_map_info_lbl.set_orig_rect(488.0, 418.0, 152.0, 24.0)
	_map_info_lbl.apply_outline_style(12, Color(1.0, 0.94, 0.56), Color(0.05, 0.16, 0.38), 2)
	add_child(_map_info_lbl)

	_btn_map = CACtrlButton.new(3352, Vector2(646.0, 428.0))
	_btn_map.click_sound_wave = "Bt_c_Pop"
	_btn_map.bind_sprite(null, [], Vector2(646.0, 428.0), "CHỌN BẢN ĐỒ", Vector2(128.0, 30.0), "blue", true)
	_btn_map.pressed.connect(func() -> void: open_map_select_requested.emit())
	add_child(_btn_map)

	# Ready / Start Button (512, 494) & AutoReady CheckBox (719, 525)
	_btn_start = CACtrlButton.new(3354, Vector2(512.0, 494.0))
	_btn_start.click_sound_wave = "Bt_c_GameStart"
	_btn_start.bind_sprite(null, [], Vector2(512.0, 494.0), "BẮT ĐẦU", Vector2(198.0, 48.0), "gold", true)
	_btn_start.pressed.connect(func() -> void:
		if ctx != null:
			ctx.emit_flag_fanfare()
		start_match_requested.emit()
	)
	add_child(_btn_start)

	_auto_ready_chk = CACtrlToggle.new(3617, CACtrlToggle.EToggleMode.MODE_CHECKBOX, "Tự SS", false)
	_auto_ready_chk.set_orig_pos(719.0, 525.0)
	add_child(_auto_ready_chk)

	# MsgView (28, 396, 391, 116) + ScrollBar (422, 396) + ChatEdit (145, 528, 245, 20) + Speaker (398, 520)
	_msg_view = CACtrlMsgView.new(3360, Vector2(391.0, 116.0))
	_msg_view.position = Vector2(28.0, 396.0)
	add_child(_msg_view)

	_scroll_bar = CACtrlScrollBar.new(3362, true, Vector2(14.0, 116.0))
	_scroll_bar.position = Vector2(422.0, 396.0)
	add_child(_scroll_bar)

	_chat_edit = CACtrlChatEdit.new(3361, 96)
	_chat_edit.set_orig_rect(145.0, 528.0, 245.0, 20.0)
	_chat_edit.chat_submitted.connect(func(ch: int, target: String, msg: String) -> void:
		prepare_chat_sent.emit(ch, target, msg)
	)
	add_child(_chat_edit)

	_btn_speaker = CACtrlButton.new(3363, Vector2(398.0, 520.0))
	_btn_speaker.bind_sprite(null, [], Vector2(398.0, 520.0), "Loa", Vector2(28.0, 24.0), "gold", true)
	_btn_speaker.pressed.connect(func() -> void: feature_dialog_requested.emit("social"))
	add_child(_btn_speaker)

	# Bottom Global Navigation Bar
	_global_bar = CACtrlGlobalBar.new("prepare")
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
