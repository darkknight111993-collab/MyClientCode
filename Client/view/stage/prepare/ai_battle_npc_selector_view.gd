# @orig_class: CAIBattleNpcSelector
# @port_phase: P3_3_LOBBY_PREPARE
class_name AIBattleNpcSelectorView
extends Control

# Authentic C++ CAIBattleNpcSelector popup (ca_part1.c: sub_6BB9D1, sub_6BBD02, sub_6D33C9).
# Uses Prepare/AIBattleSeason2_DlgSelecChar_L (slots 4..6, opens right) and _R (slot 7, opens left)
# with Close button (ID 5000) and all 12 selectable NPCs from AIBattleNpcSelector.NPC_ROSTER
# (Season 1 N01..N04, Season 2 N09..N12, Season 3 N13..N16) using authentic CharacterCatalog sprites.

signal npc_selected(slot_idx: int, char_id: int)
signal selector_closed

# TODO_VERIFY: extract dword_C52EA4, dword_E3D34C, dword_E3D350, dword_C52E8C, dword_E3D2DC, dword_E3D394, dword_C52E94 from IDA .i64 for sub_6BBD02 (ca_part1.c:565887-565947)
const FALLBACK_POPUP_SIZE: Vector2 = Vector2(316.0, 214.0)
const CELL_ORIGIN: Vector2 = Vector2(18.0, 42.0)
const CELL_STEP: Vector2 = Vector2(70.0, 52.0)
const CELL_SIZE: Vector2 = Vector2(66.0, 46.0)

var img_lib: CAImageLib = null
var sim_selector: AIBattleNpcSelector = null
var target_slot_idx: int = 4
var current_char_id: int = CharacterCatalog.CHAR_N01
var opens_right: bool = true

var _dismiss_catcher: Control = null
var _popup_panel: CAUIPanel = null
var _btn_close: CACtrlButton = null
var _npc_btns: Array[CACtrlButton] = []
var _npc_char_ids: Array[int] = []
var _header_lbl: CACtrlLabel = null


func _init() -> void:
	sim_selector = AIBattleNpcSelector.new()
	position = Vector2.ZERO
	custom_minimum_size = Vector2(800.0, 600.0)
	size = Vector2(800.0, 600.0)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	z_index = 45
	_build_ui()


func _build_ui() -> void:
	# Transparent full-viewport click catcher to dismiss popup when clicking outside
	_dismiss_catcher = Control.new()
	_dismiss_catcher.position = Vector2.ZERO
	_dismiss_catcher.size = Vector2(800.0, 600.0)
	_dismiss_catcher.mouse_filter = Control.MOUSE_FILTER_STOP
	_dismiss_catcher.gui_input.connect(_on_dismiss_gui_input)
	add_child(_dismiss_catcher)

	_popup_panel = CAUIPanel.new(5050, Vector2(26.0, 338.0), FALLBACK_POPUP_SIZE)
	_popup_panel.draw_fallback_frame = false
	_popup_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_popup_panel)

	_header_lbl = CACtrlLabel.new(5051, "Chọn nhân vật AI", Vector2(16.0, 10.0))
	_header_lbl.set_orig_rect(16.0, 10.0, 240.0, 18.0)
	_header_lbl.apply_outline_style(11, Color(1.0, 0.96, 0.72), Color(0.0, 0.22, 0.48), 2, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_CENTER)
	_popup_panel.add_child(_header_lbl)

	# Close button ID 5000 (sub_6BBD02)
	_btn_close = CACtrlButton.new(5000, Vector2(FALLBACK_POPUP_SIZE.x - 26.0, 8.0))
	_btn_close.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
	_btn_close.no_fallback_draw = true
	_btn_close.click_sound_wave = "Bt_c_Cancle"
	_btn_close.hover_sound_wave = "Bt_r_Default"
	_btn_close.pressed.connect(close_selector)
	_popup_panel.add_child(_btn_close)

	# 12 selectable AI Battle NPC buttons (IDs 5001..5012, 3 rows x 4 cols by Season 1/2/3)
	_npc_btns.clear()
	_npc_char_ids.clear()
	for i: int in range(AIBattleNpcSelector.NPC_ROSTER.size()):
		var entry: Dictionary = AIBattleNpcSelector.NPC_ROSTER[i]
		var cid: int = int(entry.get("char_id", CharacterCatalog.CHAR_N01))
		var row: int = int(i / 4)
		var col: int = i % 4
		var bpos := Vector2(CELL_ORIGIN.x + float(col) * CELL_STEP.x, CELL_ORIGIN.y + float(row) * CELL_STEP.y)
		var btn := CACtrlButton.new(5001 + i, bpos)
		btn.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_RADIO_TAB
		btn.hover_hold_last_frame = true
		btn.fixed_hitbox_size = CELL_SIZE
		btn.no_fallback_draw = true
		btn.click_sound_wave = "Bt_c_Pop"
		btn.hover_sound_wave = "Bt_r_Default"
		var short_name: String = _get_short_npc_name(cid, str(entry.get("name", "")))
		btn.tooltip_text = "%s (Mùa %d)" % [short_name, int(entry.get("season", 1))]
		var cap_cid: int = cid
		btn.pressed.connect(func() -> void: _on_npc_chosen(cap_cid))
		_popup_panel.add_child(btn)
		_npc_btns.append(btn)
		_npc_char_ids.append(cid)


static func _get_short_npc_name(cid: int, fallback_name: String) -> String:
	var vn: String = CAOrigUI.get_char_vn_name(cid).strip_edges()
	if vn.contains("·"):
		var parts: PackedStringArray = vn.split("·")
		vn = parts[parts.size() - 1].strip_edges()
	if not vn.is_empty():
		return vn
	return fallback_name


func bind_image_lib(p_img_lib: CAImageLib) -> void:
	img_lib = p_img_lib
	_refresh_sprites()


func _refresh_sprites() -> void:
	if img_lib == null:
		return
	var bg_key: String = "prepare_ai_dlg_select_l" if opens_right else "prepare_ai_dlg_select_r"
	var bg_res: CAImageResource = img_lib.load_sprite_candidates(CAUISkinRegistry.get_dialog_backgrounds(bg_key))
	if bg_res == null or not bg_res.is_valid():
		bg_res = img_lib.load_static_bitmap_candidates(CAUISkinRegistry.get_dialog_backgrounds(bg_key))
	if bg_res != null and bg_res.is_valid():
		_popup_panel.set_bg_image(bg_res, true)
	else:
		_popup_panel.set_bg_image(null, false)
		_popup_panel.custom_minimum_size = FALLBACK_POPUP_SIZE
		_popup_panel.size = FALLBACK_POPUP_SIZE
	var psz: Vector2 = _popup_panel.size
	if psz.x <= 1.0 or psz.y <= 1.0:
		psz = FALLBACK_POPUP_SIZE
		_popup_panel.size = psz

	var has_bg: bool = (_popup_panel.bg_image != null and _popup_panel.bg_image.is_valid())
	if _header_lbl != null:
		_header_lbl.visible = not has_bg

	_btn_close.set_orig_pos(maxf(8.0, psz.x - 24.0), 8.0)
	CAUISkinRegistry.bind_button(_btn_close, img_lib, "common_close", "X", Vector2(18.0, 18.0), "blue", true)

	# Compute responsive 4x3 grid inside actual loaded dialog texture
	var pad_x: float = 16.0
	var top_y: float = 36.0
	var inner_w: float = maxf(240.0, psz.x - pad_x * 2.0)
	var inner_h: float = maxf(140.0, psz.y - top_y - 14.0)
	var step_x: float = floorf(inner_w / 4.0)
	var step_y: float = floorf(inner_h / 3.0)
	var cell_sz := Vector2(maxf(48.0, step_x - 4.0), maxf(36.0, step_y - 4.0))

	for i: int in range(mini(_npc_btns.size(), _npc_char_ids.size())):
		var cid: int = _npc_char_ids[i]
		var btn: CACtrlButton = _npc_btns[i]
		var row: int = int(i / 4)
		var col: int = i % 4
		var bpos := Vector2(pad_x + float(col) * step_x, top_y + float(row) * step_y)
		btn.fixed_hitbox_size = cell_sz
		btn.set_orig_pos(bpos.x, bpos.y)
		var sel_path: String = CharacterCatalog.get_char_select_sprite(cid)
		var cands: Array[String] = []
		if not sel_path.is_empty():
			cands.append(sel_path)
		var fallback_lbl: String = _get_short_npc_name(cid, CharacterCatalog.get_char_code(cid))
		btn.bind_sprite(img_lib, cands, bpos, fallback_lbl, cell_sz, "card", true)


func open_for_slot(slot_idx: int, slot_pos: Vector2, p_current_char_id: int) -> void:
	target_slot_idx = clampi(slot_idx, 4, 7)
	current_char_id = p_current_char_id
	# C++ sub_6D33C9 (ca_part1.c:582525): v7 = a2 < 7 (slots 4..6 open right, slot 7 opens left)
	opens_right = (target_slot_idx < 7)
	_refresh_sprites()

	var psz: Vector2 = _popup_panel.size
	if psz.x <= 1.0 or psz.y <= 1.0:
		psz = FALLBACK_POPUP_SIZE
		_popup_panel.size = psz

	var px: float = (slot_pos.x - 1.0) if opens_right else (slot_pos.x + 99.0 - psz.x)
	var py: float = slot_pos.y + 99.0
	px = clampf(px, 8.0, maxf(8.0, 792.0 - psz.x))
	py = clampf(py, 48.0, maxf(48.0, 560.0 - psz.y))
	_popup_panel.position = Vector2(roundf(px), roundf(py))

	for i: int in range(mini(_npc_btns.size(), _npc_char_ids.size())):
		_npc_btns[i].set_selected(_npc_char_ids[i] == current_char_id)

	visible = true


func close_selector() -> void:
	if not visible:
		return
	visible = false
	selector_closed.emit()


func _on_npc_chosen(cid: int) -> void:
	current_char_id = cid
	var slot_out: int = target_slot_idx
	visible = false
	npc_selected.emit(slot_out, cid)
	selector_closed.emit()


func _on_dismiss_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed:
			close_selector()
			accept_event()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey:
		var kev: InputEventKey = event as InputEventKey
		if kev.pressed and not kev.echo and kev.keycode == KEY_ESCAPE:
			close_selector()
			get_viewport().set_input_as_handled()
