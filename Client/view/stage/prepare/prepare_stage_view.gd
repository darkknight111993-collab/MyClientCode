# @orig_class: CPrepareStage, CHiddenCatchPrepareStage, CHiddenCatchSinglePrepareStage, CPrepareStrategy, CPrepareStrategyDefault, CPrepareStrategyAIBattle, CPrepareStrategyBonusMap, CPrepareStrategyCAHero, CPrepareStrategyRPG, CPrepareStrategyStageClear, CPrepareStrategySuperFighter, CModifyRoomInfoDlg, CSimpleModifyRoomInfoDlg, CCmdPrepareBattleHiddenOpenPopup, CCmdPrepareEventTooltip, CCmdPrepareHeartPointEventStatus, CTakeCareOfEventWidgetForPrepareStage, IPrepareBonusMapComponent, IRPGQueryInsertSlotLayer, ITCDObserver, ITCDValidObserver, CGOConfusedFightReadyImage, CGOMonS2ReadyImage, CGOMonS2FinalReadyImage, CStartReadyBnbOlympicImage, CStartReadySnowBearImage
# @port_phase: P3_3_LOBBY_PREPARE
class_name PrepareStageView
extends CAStageBaseView

# Authentic 800x600 Crazy Arcade Prepare Room Screen mirroring CPrepareStage.
# Integrates CASlotViewerView (8 player/bot slots), MapSelectDlgView, team/char selector, and chat.

signal start_match_requested
signal leave_room_requested
signal open_map_select_requested
signal mode_changed(mode_id: int)
signal char_selected(char_id: int)
signal team_selected(team_id: int)
signal prepare_chat_sent(channel: int, target: String, msg: String)

var _header_lbl: Label = null
var _slot_grid: GridContainer = null
var _slot_views: Array[CASlotViewerView] = []
var _map_info_lbl: Label = null
var _mode_combo: CACtrlListCombo = null
var _msg_view: CACtrlMsgView = null
var _chat_edit: CACtrlChatEdit = null
var _btn_start: CACtrlButton = null
var _btn_leave: CACtrlButton = null
var _btn_map: CACtrlButton = null
var _map_thumb: TextureRect = null


func _init() -> void:
	super._init("PrepareStage")
	_build_ui()


func refresh_assets() -> void:
	load_stage_background(CAUISkinRegistry.get_stage_backgrounds("prepare"))
	if img_lib != null:
		CAUISkinRegistry.bind_button(_btn_leave, img_lib, "prepare_leave", "RỜI PHÒNG", Vector2(104.0, 28.0), "red", false)
		CAUISkinRegistry.bind_button(_btn_map, img_lib, "prepare_map", "CHỌN BẢN ĐỒ", Vector2(220.0, 30.0), "blue", false)
		CAUISkinRegistry.bind_button(_btn_start, img_lib, "prepare_start", "BẮT ĐẦU TRẬN ĐẤU", Vector2(220.0, 42.0), "gold", false)


func sync_room_state(room_title: String, map_name: String, slot_entries: Array) -> void:
	if _header_lbl != null:
		_header_lbl.text = "PHÒNG CHỜ — " + room_title
	if _map_info_lbl != null:
		_map_info_lbl.text = "Bản đồ: " + map_name
	if _map_thumb != null and img_lib != null:
		var tres: CAImageResource = CAUISkinRegistry.resolve_theme_preview(img_lib, map_name)
		_map_thumb.texture = tres.get_frame_texture(0) if (tres != null and tres.is_valid()) else null
		_map_thumb.visible = (_map_thumb.texture != null)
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
	# Header bar
	var top := PanelContainer.new()
	top.position = Vector2(12.0, 10.0)
	top.size = Vector2(776.0, 42.0)
	CAOrigUI.style_dialog_panel(top)
	add_child(top)

	var thb := HBoxContainer.new()
	thb.add_theme_constant_override("separation", 8)
	top.add_child(thb)

	_header_lbl = Label.new()
	_header_lbl.text = "PHÒNG CHỜ (CPrepareStage)"
	_header_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_label_title(_header_lbl, 15, Color(1.0, 0.96, 0.72))
	thb.add_child(_header_lbl)

	_btn_leave = CACtrlButton.new(3351, Vector2.ZERO)
	_btn_leave.click_sound_wave = "Bt_c_Out"
	_btn_leave.bind_sprite(null, [], Vector2.ZERO, "RỜI PHÒNG", Vector2(104.0, 28.0), "red", false)
	_btn_leave.pressed.connect(func() -> void: leave_room_requested.emit())
	thb.add_child(_btn_leave)

	# Left 8-slot grid (CSlotListMain)
	var slots_panel := PanelContainer.new()
	slots_panel.position = Vector2(12.0, 58.0)
	slots_panel.size = Vector2(520.0, 344.0)
	CAOrigUI.style_dialog_panel(slots_panel)
	add_child(slots_panel)

	_slot_grid = GridContainer.new()
	_slot_grid.columns = 4
	_slot_grid.add_theme_constant_override("h_separation", 8)
	_slot_grid.add_theme_constant_override("v_separation", 8)
	slots_panel.add_child(_slot_grid)

	for i in range(8):
		var sv := CASlotViewerView.new(i)
		_slot_grid.add_child(sv)
		_slot_views.append(sv)

	# Right side: Map, Mode, Character & Start button
	var side := PanelContainer.new()
	side.position = Vector2(540.0, 58.0)
	side.size = Vector2(248.0, 344.0)
	CAOrigUI.style_dialog_panel(side)
	add_child(side)

	var svb := VBoxContainer.new()
	svb.add_theme_constant_override("separation", 6)
	side.add_child(svb)

	_map_info_lbl = Label.new()
	_map_info_lbl.text = "Bản đồ: Patrit01"
	CAOrigUI.style_label_title(_map_info_lbl, 13, Color(1.0, 0.94, 0.56))
	svb.add_child(_map_info_lbl)

	_map_thumb = TextureRect.new()
	_map_thumb.custom_minimum_size = Vector2(220.0, 46.0)
	_map_thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_map_thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_map_thumb.visible = false
	svb.add_child(_map_thumb)

	_btn_map = CACtrlButton.new(3352, Vector2.ZERO)
	_btn_map.click_sound_wave = "Bt_c_Pop"
	_btn_map.bind_sprite(null, [], Vector2.ZERO, "CHỌN BẢN ĐỒ", Vector2(220.0, 30.0), "blue", false)
	_btn_map.pressed.connect(func() -> void: open_map_select_requested.emit())
	svb.add_child(_btn_map)

	_mode_combo = CACtrlListCombo.new(3353, CACtrlListCombo.EListMode.MODE_COMBOBOX, Vector2(220.0, 28.0))
	for lbl_m: String in ["Thường (Cổ điển)", "Săn Boss", "Đại dịch Zombie", "Cướp Cờ Vàng", "Đột kích RPG"]:
		_mode_combo.add_entry(lbl_m)
	_mode_combo.item_selected.connect(func(idx: int, _t: String) -> void: mode_changed.emit(idx))
	svb.add_child(_mode_combo)

	var char_row := GridContainer.new()
	char_row.columns = 4
	char_row.add_theme_constant_override("h_separation", 4)
	char_row.add_theme_constant_override("v_separation", 4)
	svb.add_child(char_row)
	for ci in range(CAAvatarRenderer.CHAR_SPRITE_PREFIXES.size()):
		var cb := Button.new()
		cb.text = CAAvatarRenderer.CHAR_SPRITE_PREFIXES[ci].substr(0, 3)
		cb.custom_minimum_size = Vector2(50.0, 26.0)
		CAOrigUI.style_button(cb, "blue")
		var c_cap: int = ci
		cb.pressed.connect(func() -> void: char_selected.emit(c_cap))
		char_row.add_child(cb)

	var team_row := HBoxContainer.new()
	team_row.add_theme_constant_override("separation", 6)
	svb.add_child(team_row)
	for ti in range(4):
		var tb := Button.new()
		tb.text = ["Đỏ", "Xanh", "Vàng", "Lá"][ti]
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		CAOrigUI.style_button(tb, ["red", "blue", "gold", "green"][ti])
		var t_cap: int = ti
		tb.pressed.connect(func() -> void: team_selected.emit(t_cap))
		team_row.add_child(tb)

	_btn_start = CACtrlButton.new(3354, Vector2.ZERO)
	_btn_start.click_sound_wave = "Bt_c_GameStart"
	_btn_start.bind_sprite(null, [], Vector2.ZERO, "BẮT ĐẦU TRẬN ĐẤU", Vector2(220.0, 42.0), "gold", false)
	_btn_start.pressed.connect(func() -> void:
		if ctx != null:
			ctx.emit_flag_fanfare()
		start_match_requested.emit()
	)
	svb.add_child(_btn_start)

	# Bottom chat bar
	_msg_view = CACtrlMsgView.new(3360, Vector2(776.0, 146.0))
	_msg_view.position = Vector2(12.0, 410.0)
	add_child(_msg_view)

	_chat_edit = CACtrlChatEdit.new(3361, 96)
	_chat_edit.set_orig_rect(12.0, 562.0, 776.0, 26.0)
	_chat_edit.chat_submitted.connect(func(ch: int, target: String, msg: String) -> void:
		prepare_chat_sent.emit(ch, target, msg)
	)
	add_child(_chat_edit)
