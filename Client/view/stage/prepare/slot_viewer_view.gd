# @orig_class: CGameSlot, CGameSessionSlot, CIDSlot, CSlotList, CSlotListMain, CSlotViewer, CSlotWndViewer, CSlotDecoWnd, CGOSlotDecorator, CGameSlotAutoEmotion, CGameSlotFanfare, CShopSlotWnd, CMarketSlotWnd, CMagicBookMarketSlotWnd, CSlotViewerStrategy
# @port_phase: P3_3_LOBBY_PREPARE
class_name CASlotViewerView
extends Control

# Authentic Crazy Arcade Prepare Room player slot mirroring CPrepareStage::DrawSlots (sub_6CE9B8),
# CPrepareStage::DrawSlotStatus (sub_6C2E81), CreateControls slot Open/Close (sub_6CA170 L576955-576992),
# CreateHeartButtons (sub_6C9F86 L576656-576719), and CPrepareStrategyTutorial / AIBattle (sub_6D6A76 L585744-585788).
# Strictly zero-invented UI: no synthetic StyleBoxFlat frames, no draw_rect fallbacks.

signal slot_clicked(slot_index: int)
signal slot_toggle_requested(slot_index: int)
signal team_cycle_requested(slot_index: int)
signal heart_clicked(slot_index: int)
signal practice_level_delta(slot_index: int, delta: int)
signal ai_level_cycle_requested(slot_index: int)
signal ai_select_requested(slot_index: int)

const STD_SLOT_SIZE: Vector2 = Vector2(102.0, 140.0)
const RPG_SLOT_SIZE: Vector2 = Vector2(178.0, 178.0)
const BTN_SIZE_STD: Vector2 = Vector2(98.0, 98.0)
const BTN_SIZE_RPG: Vector2 = Vector2(131.0, 110.0)
const AI_FLAG_DEFAULT_POS: Vector2 = Vector2(55.0, 20.0)
const AI_FLAG_DEFAULT_SIZE: Vector2 = Vector2(39.0, 68.0)
const AI_LEVEL_ICON_POS: Vector2 = Vector2(72.0, 60.0) # sub_64FFFE L480838 / sub_64FB6D L27693
# C++ sub_6D3C11: dword_E3DDA8 - dword_E3DD68 = (89, 261) - (27, 239) = (62, 22); Down = y + 56 = (62, 78)
const AI_LV_UP_ORIG_POS: Vector2 = Vector2(62.0, 22.0)
const AI_LV_DOWN_ORIG_POS: Vector2 = Vector2(62.0, 78.0)

var slot_index: int = 0
var slot_skin_mode: String = "normal" # normal | rpg | ai_battle | hc | practice
var no_fallback_draw: bool = true
var ai_level: int = 1

var _toggle_btn: CACtrlButton = null
var _game_slot: CAGameSlotView = null
var _ai_flag_ctrl: Control = null
var _ai_flag_hit: Control = null
var _rpg_lv_lbl: CACtrlLabel = null
var _name_lbl: CACtrlLabel = null
var _status_img: CACtrlImage = null
var _heart_btn: CACtrlButton = null
var _btn_ai_select: CACtrlButton = null
var _btn_lv_up: CACtrlButton = null
var _btn_lv_down: CACtrlButton = null

var _occupied: bool = false
var _closed: bool = false
var _locked: bool = false
var _is_master: bool = false
var _is_ready: bool = false
var _is_bot: bool = false
var _team_idx: int = 0
var _last_img_lib: CAImageLib = null
var _pre_img_res: CAImageResource = null
var _ai_lev_flag_res: CAImageResource = null
var _ai_lv_icon_res: CAImageResource = null
var sim_id_slot: IDSlot = null
var sim_fanfare: GameSlotFanfare = null


func _init(p_slot_index: int = 0) -> void:
	slot_index = p_slot_index
	sim_id_slot = IDSlot.new(slot_index)
	sim_fanfare = GameSlotFanfare.new()
	custom_minimum_size = STD_SLOT_SIZE
	size = STD_SLOT_SIZE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	# 1. Slot Open/Close full-slot button (ID 3400+i, sub_6CA170 L576955-576992):
	#    Placed at exact (slot_x, slot_y) = local (0, 0) with MODE_CA_PUSH.
	_toggle_btn = CACtrlButton.new(3400 + slot_index, Vector2.ZERO)
	_toggle_btn.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
	_toggle_btn.no_fallback_draw = true
	_toggle_btn.click_sound_wave = "Bt_c_Pop"
	_toggle_btn.hover_sound_wave = "Bt_r_Default"
	_toggle_btn.fixed_hitbox_size = BTN_SIZE_STD
	_toggle_btn.visible = false
	_toggle_btn.pressed.connect(func() -> void:
		slot_toggle_requested.emit(slot_index)
	)
	add_child(_toggle_btn)

	# 2. Shared CGameSlot (98x98 at (0, 0) — sub_650852 / sub_6CE9B8); reuses single IDDeco clip at (0, 106, 98, 18)
	_game_slot = CAGameSlotView.new("prepare", false)
	_game_slot.position = Vector2.ZERO
	_game_slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_game_slot.set_id_deco_override(true, Rect2(0.0, 106.0, 98.0, 18.0))
	_game_slot.visible = false
	add_child(_game_slot)

	# 2b. AI Level overlay: AI Battle draws AIBattle_Lev_Flag + LevelIcons; Practice draws LevelIcons only (sub_6D679F)
	_ai_flag_ctrl = Control.new()
	_ai_flag_ctrl.position = Vector2.ZERO
	_ai_flag_ctrl.size = BTN_SIZE_STD
	_ai_flag_ctrl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ai_flag_ctrl.draw.connect(_draw_ai_flag)
	_ai_flag_ctrl.visible = false
	add_child(_ai_flag_ctrl)

	_ai_flag_hit = Control.new()
	_ai_flag_hit.position = AI_FLAG_DEFAULT_POS
	_ai_flag_hit.size = AI_FLAG_DEFAULT_SIZE
	_ai_flag_hit.mouse_filter = Control.MOUSE_FILTER_STOP
	_ai_flag_hit.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_ai_flag_hit.gui_input.connect(_on_ai_flag_gui_input)
	_ai_flag_ctrl.add_child(_ai_flag_hit)

	# 3. RPG level label (sub_6CE9B8 L579534-579539: RGB(144, 255, 0) at (-23, -31))
	_rpg_lv_lbl = CACtrlLabel.new(3315 + slot_index, "", Vector2(-23.0, -31.0))
	_rpg_lv_lbl.set_orig_rect(-23.0, -31.0, 42.0, 16.0)
	_rpg_lv_lbl.apply_outline_style(10, Color(0.565, 1.0, 0.0), Color.BLACK, 2, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_CENTER)
	_rpg_lv_lbl.visible = false
	add_child(_rpg_lv_lbl)

	# 4. Player nickname (sub_6CE9B8 L579485, L579577: centered in 86px at (slot_x + 6, slot_y + 107))
	_name_lbl = CACtrlLabel.new(3330 + slot_index, "", Vector2(6.0, 101.0))
	_name_lbl.set_orig_rect(6.0, 101.0, 86.0, 15.0)
	_name_lbl.apply_outline_style(10, Color.WHITE, Color.BLACK, 2, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
	_name_lbl.visible = false
	add_child(_name_lbl)

	# 5. Ready / Master / Shop status strip (Prepare/PRE_Img frames 0..3 at (2, 122); RPG: RPG_Pre_Img at (0, 151))
	#    sub_6C2E81 L571515-571520 & sub_6CE9B8 L579651-579719
	_status_img = CACtrlImage.new(3340 + slot_index, Vector2(2.0, 122.0), Vector2(96.0, 18.0))
	_status_img.fallback_fill = Color(0.0, 0.0, 0.0, 0.0)
	_status_img.fallback_border = Color(0.0, 0.0, 0.0, 0.0)
	_status_img.visible = false
	add_child(_status_img)

	# 6. HeartPoint button (ID 3600+i, sub_6C9F86 L576695-576708: Prepare/HeartPoint at (3, 123), hidden by default)
	_heart_btn = CACtrlButton.new(3600 + slot_index, Vector2(3.0, 123.0))
	_heart_btn.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
	_heart_btn.no_fallback_draw = true
	_heart_btn.click_sound_wave = "Bt_c_Pop"
	_heart_btn.hover_sound_wave = "Bt_r_Default"
	_heart_btn.visible = false
	_heart_btn.pressed.connect(func() -> void:
		heart_clicked.emit(slot_index)
	)
	add_child(_heart_btn)

	# 6b. AI Battle Select AI Character button (ID 3900+i, sub_6D3C11 L582973-582980: (slot_x + 2, slot_y + 122))
	_btn_ai_select = CACtrlButton.new(3900 + slot_index, Vector2(2.0, 122.0))
	_btn_ai_select.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
	_btn_ai_select.no_fallback_draw = true
	_btn_ai_select.fixed_hitbox_size = Vector2(94.0, 18.0)
	_btn_ai_select.click_sound_wave = "Bt_c_Pop"
	_btn_ai_select.hover_sound_wave = "Bt_r_Default"
	_btn_ai_select.visible = false
	_btn_ai_select.pressed.connect(func() -> void:
		ai_select_requested.emit(slot_index)
	)
	add_child(_btn_ai_select)

	# 7. Practice / AI Battle LevelUp (4008+i) & LevelDown (4000+i) — aligned flush above/below LEVEL banner
	_btn_lv_up = CACtrlButton.new(4008 + slot_index, Vector2(70.0, 26.0))
	_btn_lv_up.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
	_btn_lv_up.no_fallback_draw = true
	_btn_lv_up.fixed_hitbox_size = Vector2(19.0, 18.0)
	_btn_lv_up.click_sound_wave = "Bt_c_Pop"
	_btn_lv_up.hover_sound_wave = "Bt_r_Default"
	_btn_lv_up.visible = false
	_btn_lv_up.pressed.connect(func() -> void:
		practice_level_delta.emit(slot_index, 1)
	)
	add_child(_btn_lv_up)

	_btn_lv_down = CACtrlButton.new(4000 + slot_index, Vector2(70.0, 76.0))
	_btn_lv_down.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
	_btn_lv_down.no_fallback_draw = true
	_btn_lv_down.fixed_hitbox_size = Vector2(19.0, 18.0)
	_btn_lv_down.click_sound_wave = "Bt_c_Pop"
	_btn_lv_down.hover_sound_wave = "Bt_r_Default"
	_btn_lv_down.visible = false
	_btn_lv_down.pressed.connect(func() -> void:
		practice_level_delta.emit(slot_index, -1)
	)
	add_child(_btn_lv_down)

	set_empty()


func set_transparent_over_sprite(_flag: bool) -> void:
	# Kept for API compatibility; slots are always transparent over CPrepareStage background art.
	pass


func set_skin_mode(p_mode: String) -> void:
	slot_skin_mode = p_mode
	var is_rpg: bool = (slot_skin_mode == "rpg")
	var target_sz: Vector2 = RPG_SLOT_SIZE if is_rpg else STD_SLOT_SIZE
	var btn_sz: Vector2 = BTN_SIZE_RPG if is_rpg else BTN_SIZE_STD
	custom_minimum_size = target_sz
	size = target_sz
	if _toggle_btn != null:
		_toggle_btn.fixed_hitbox_size = btn_sz
	if is_rpg:
		# Exact C++ sub_6CE9B8 (ca_part1.c:579539-579543, 579664-579667) & sub_6C2E81 (ca_part1.c:571518)
		if _game_slot != null:
			_game_slot.position = Vector2.ZERO
			_game_slot.set_id_deco_override(false)
		if _rpg_lv_lbl != null:
			_rpg_lv_lbl.set_orig_rect(-23.0, -31.0, 42.0, 16.0)
		_name_lbl.set_orig_rect(17.0, -31.0, 120.0, 16.0)
		_name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		_status_img.set_orig_pos(0.0, 161.0)
	else:
		if _game_slot != null:
			_game_slot.position = Vector2.ZERO
			_game_slot.set_id_deco_override(true, Rect2(0.0, 106.0, 98.0, 18.0))
		_name_lbl.set_orig_rect(6.0, 101.0, 86.0, 15.0)
		_name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_status_img.set_orig_pos(2.0, 122.0)
	queue_redraw()


static func get_ai_badge_level(p_ai_level: int) -> int:
	return AIBattleUtil.get_ai_level_badge_value(p_ai_level)


func get_ai_badge_composite_frames() -> Array[int]:
	var badge_lv: int = get_ai_badge_level(ai_level)
	var raw_frames: Array[int] = LevelIconDrawer.get_composite_frames(badge_lv)
	if _ai_lv_icon_res != null and _ai_lv_icon_res.is_valid():
		var lv_fcount: int = maxi(1, _ai_lv_icon_res.get_frame_count())
		var clamped_frames: Array[int] = []
		for raw_f: int in raw_frames:
			clamped_frames.append(clampi(raw_f, 0, lv_fcount - 1))
		return clamped_frames
	return raw_frames


func get_ai_badge_frame_index() -> int:
	var comp: Array[int] = get_ai_badge_composite_frames()
	return comp[2] if comp.size() >= 3 else 0


func set_ai_level(p_lv: int) -> void:
	ai_level = clampi(p_lv, 1, 5)
	if _ai_flag_ctrl != null:
		_ai_flag_ctrl.queue_redraw()


func get_avatar_renderer() -> CAAvatarRenderer:
	return _game_slot.get_avatar_renderer() if _game_slot != null else null


func get_game_slot_view() -> CAGameSlotView:
	return _game_slot


func play_slot_fanfare(fanfare_id: int, ticks: int = 60, with_couple_ring: bool = false) -> bool:
	if sim_fanfare != null:
		sim_fanfare.play_fanfare(maxi(1, fanfare_id), ticks)
	if _game_slot != null:
		return _game_slot.play_fanfare(fanfare_id, ticks, with_couple_ring)
	return false


func trigger_slot_emotion(p_cat: int, p_anim_id: int, p_loop: bool = false) -> bool:
	if _game_slot != null:
		return _game_slot.trigger_emotion_actor(p_cat, p_anim_id, p_loop)
	return false


func _slot_btn_skin_key(is_closed_slot: bool) -> String:
	# Authentic PNGs & sub_6C36C7 / sub_6D37D7 / sub_6D57C9:
	# PRE_Bt_Slot-Open has the X (slot is CLOSED -> click to open);
	# PRE_Bt_Slot-Close is the empty box (slot is OPEN/EMPTY -> click to close).
	if is_closed_slot:
		match slot_skin_mode:
			"rpg":
				return "prepare_slot_rpg_open"
			"ai_battle":
				return "prepare_slot_ai_open" if slot_index >= 4 else "prepare_slot_open"
			_:
				return "prepare_slot_open"
	return "prepare_slot_rpg_close" if slot_skin_mode == "rpg" else "prepare_slot_close"


func _ensure_pre_img(img_lib: CAImageLib) -> void:
	if img_lib == null:
		return
	_last_img_lib = img_lib
	_pre_img_res = img_lib.load_sprite_candidates(CAUISkinRegistry.get_button_candidates("prepare_img"))
	_ai_lev_flag_res = img_lib.load_sprite_candidates(CAUISkinRegistry.get_button_candidates("prepare_ai_lev_flag"))
	_ai_lv_icon_res = img_lib.load_sprite_candidates([LevelIconDrawer.get_sprite_key()])


func _sync_ai_flag_geometry() -> Rect2:
	var flag_rect := Rect2(AI_FLAG_DEFAULT_POS, AI_FLAG_DEFAULT_SIZE)
	if slot_skin_mode == "ai_battle" and _ai_lev_flag_res != null and _ai_lev_flag_res.is_valid():
		var tex: Texture2D = _ai_lev_flag_res.get_frame_texture_wrapped(0)
		if tex != null:
			var f_pos: Vector2 = _ai_lev_flag_res.get_frame_offset_wrapped(0)
			if f_pos == Vector2.ZERO:
				f_pos = AI_FLAG_DEFAULT_POS
			flag_rect = Rect2(f_pos, tex.get_size())
	if _ai_flag_hit != null:
		_ai_flag_hit.position = flag_rect.position
		_ai_flag_hit.size = flag_rect.size
	return flag_rect


func _sync_lv_button_positions(flag_rect: Rect2) -> void:
	# AI Battle uses exact C++ sub_6D3C11 origins (62, 22) / (62, 78); MODE_CA_PUSH applies frame_offset in _draw().
	var is_ai_battle: bool = (slot_skin_mode == "ai_battle")
	var col_center_x: float = AI_LEVEL_ICON_POS.x
	if absf(flag_rect.position.x - AI_FLAG_DEFAULT_POS.x) > 1.0:
		col_center_x = flag_rect.position.x + 17.0
	var up_bottom: float = 43.0 if is_ai_battle else 44.0
	var down_top: float = 78.0 if is_ai_battle else 70.0
	var btn_entries: Array = [
		[_btn_lv_up, AI_LV_UP_ORIG_POS if is_ai_battle else Vector2(col_center_x, 26.0)],
		[_btn_lv_down, AI_LV_DOWN_ORIG_POS if is_ai_battle else Vector2(col_center_x, 70.0)],
	]
	for entry_v: Variant in btn_entries:
		var entry: Array = entry_v as Array
		var btn: CACtrlButton = entry[0] as CACtrlButton
		var base_pos: Vector2 = entry[1] as Vector2
		if btn == null:
			continue
		var vis_sz := Vector2(19.0, 18.0)
		var f_off := Vector2.ZERO
		if btn.has_orig_sprite and btn.sprite_res != null and btn.sprite_res.is_valid():
			var tex: Texture2D = btn.sprite_res.get_frame_texture(0)
			if tex != null:
				vis_sz = tex.get_size()
			f_off = btn.sprite_res.get_frame_offset(0)
		btn.fixed_hitbox_size = Vector2(maxf(vis_sz.x, 19.0), maxf(vis_sz.y, 18.0))
		if is_ai_battle:
			btn.set_orig_pos(base_pos.x, base_pos.y)
		else:
			var target_x: float = roundf(base_pos.x - vis_sz.x * 0.5) - f_off.x
			btn.set_orig_pos(target_x, roundf(base_pos.y) - f_off.y)
		var vis_top: float = btn.position.y + f_off.y
		if btn == _btn_lv_up:
			up_bottom = vis_top + vis_sz.y
		else:
			down_top = vis_top
	if _ai_flag_hit != null:
		var mid_y0: float = maxf(flag_rect.position.y, up_bottom)
		var mid_y1: float = minf(flag_rect.end.y, down_top)
		if mid_y1 > mid_y0:
			_ai_flag_hit.position = Vector2(flag_rect.position.x, mid_y0)
			_ai_flag_hit.size = Vector2(flag_rect.size.x, mid_y1 - mid_y0)


func _draw_ai_flag() -> void:
	if _ai_flag_ctrl == null:
		return
	# Prepare/AIBattle_Lev_Flag belongs to AI Battle only; Practice draws LevelIcons only (sub_6D679F:585665)
	if slot_skin_mode == "ai_battle" and _ai_lev_flag_res != null and _ai_lev_flag_res.is_valid():
		var f_pos: Vector2 = AI_FLAG_DEFAULT_POS
		var tex: Texture2D = _ai_lev_flag_res.get_frame_texture_wrapped(0)
		if tex != null:
			var off_pos: Vector2 = _ai_lev_flag_res.get_frame_offset_wrapped(0)
			if off_pos != Vector2.ZERO:
				f_pos = off_pos
			_ai_flag_ctrl.draw_texture_rect(tex, Rect2(f_pos, tex.get_size()), false)
	# Authentic C++ CLevelIconEffector::Draw (sub_96EF69 -> sub_64FB6D L27693 -> sub_905BC0):
	# draw 3-layer Etc/LevelIcons badge at exact C++ (72, 60) with each frame's sprite.json offset
	if _ai_lv_icon_res != null and _ai_lv_icon_res.is_valid():
		var comp_frames: Array[int] = get_ai_badge_composite_frames()
		for f_idx: int in comp_frames:
			var l_tex: Texture2D = _ai_lv_icon_res.get_frame_texture_wrapped(f_idx)
			if l_tex != null:
				var l_off: Vector2 = _ai_lv_icon_res.get_frame_offset_wrapped(f_idx)
				_ai_flag_ctrl.draw_texture_rect(l_tex, Rect2(AI_LEVEL_ICON_POS + l_off, l_tex.get_size()), false)


func _on_ai_flag_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			var next_lv: int = (ai_level % 5) + 1
			var delta_lv: int = next_lv - ai_level
			if AppContext.active_instance != null:
				AppContext.active_instance.emit_ui_sound("Bt_c_Pop")
			ai_level_cycle_requested.emit(slot_index)
			practice_level_delta.emit(slot_index, delta_lv)
			accept_event()


func _bind_status_strip(frame_idx: int) -> void:
	if _status_img == null:
		return
	if _last_img_lib == null:
		_status_img.visible = false
		return
	var skin_key: String = "prepare_rpg_img" if slot_skin_mode == "rpg" else "prepare_img"
	var pos: Vector2 = Vector2(2.0, 122.0)
	if slot_skin_mode == "rpg":
		# sub_6CE9B8 (ca_part1.c:579664-579667, 579710-579712): frames 1/3 at (-46, 151); sub_6C2E81 (571518): (0, 161)
		pos = Vector2(-46.0, 151.0) if (frame_idx == 1 or frame_idx == 3) else Vector2(0.0, 161.0)
	var ok: bool = _status_img.bind_sprite(
		_last_img_lib,
		CAUISkinRegistry.get_button_candidates(skin_key),
		pos,
		false,
		Vector2(96.0, 18.0),
		false,
		false
	)
	if ok:
		_status_img.set_frame(frame_idx)
		_status_img.visible = true
	else:
		_status_img.visible = false


func apply_slot_data(data: Dictionary, img_lib: CAImageLib = null) -> void:
	if img_lib != null:
		_ensure_pre_img(img_lib)
	_occupied = bool(data.get("occupied", true))
	_closed = bool(data.get("closed", true))
	_locked = bool(data.get("locked", false))
	if _locked:
		set_empty(true, true)
		return
	if not _occupied:
		set_empty(_closed, false)
		return

	var nick: String = str(data.get("name", ""))
	_is_master = bool(data.get("master", false))
	_is_ready = bool(data.get("ready", false))
	_is_bot = bool(data.get("bot", false))
	var cid: int = int(data.get("char_id", 0))
	var raw_team: int = int(data.get("team", GameplayEnums.ETeamColor.TEAM_RED))
	_team_idx = clampi(raw_team - 1 if raw_team >= 1 else raw_team, 0, 7)
	var rpg_lv: int = int(data.get("rpg_level", 1))
	var p_lv: int = int(data.get("level", data.get("player_level", 0)))
	var p_gr: int = int(data.get("grade", data.get("player_grade", -1)))
	ai_level = clampi(int(data.get("ai_level", data.get("practice_level", 1))), 1, 5)

	# Occupied slot hides the empty Open/Close button (sub_6C36C7 L571953-571957)
	if _toggle_btn != null:
		_toggle_btn.visible = false

	# AI Battle & Practice AI Level Flag (AIBattle_Lev_Flag) + LevelUp/LevelDown (sub_6D6A76 L585744-585788)
	# Strictly only on AI Battle bottom opponent slots (slot_index >= 4) and Practice dummy bot — NEVER top player/ally slots 0..3.
	var show_ai_lv: bool = (slot_skin_mode == "practice" and _is_bot) or (slot_skin_mode == "ai_battle" and _is_bot and slot_index >= 4)
	var is_ai_npc_slot: bool = bool(data.get("is_ai_npc", show_ai_lv))

	# Shared CGameSlot (98x98 4-pass CGOSlotDecorator + 13-slot CGOAvatar + Pass-3 CGOPet + CGradeIconTab)
	var slot_ld_v: Variant = data.get("loadout", {})
	var slot_ld: Dictionary = slot_ld_v as Dictionary if slot_ld_v is Dictionary else {}
	if sim_id_slot != null:
		sim_id_slot.assign_player(nick, cid, _is_master, is_ai_npc_slot)
		sim_id_slot.team_color = raw_team
		sim_id_slot.is_ready = _is_ready
		sim_id_slot.is_closed = false
	if _game_slot != null:
		_game_slot.visible = true
		if _game_slot.sim_game_slot != null:
			sim_fanfare = _game_slot.sim_game_slot.fanfare
		_game_slot.bind_slot(_last_img_lib, null, cid, slot_ld, "", "prepare", raw_team, p_lv, p_gr, is_ai_npc_slot)

	# Nickname (+ RPG Lv.X in RPG mode)
	if _rpg_lv_lbl != null:
		_rpg_lv_lbl.visible = (slot_skin_mode == "rpg")
		if _rpg_lv_lbl.visible:
			_rpg_lv_lbl.text = "Lv.%d" % maxi(1, rpg_lv)
	if _name_lbl != null:
		_name_lbl.text = nick
		_name_lbl.visible = not nick.is_empty()

	# Authentic status strip (Prepare/PRE_Img frames: 0=Unready, 1=Ready, 2=Master, 3=Shop)
	# In AI Battle, occupied enemy slots 4..7 replace the (2, 122) strip with the AI Select button (ID 3904..3907, sub_6D3C11).
	var show_ai_select_btn: bool = (slot_skin_mode == "ai_battle" and _is_bot and slot_index >= 4)
	if show_ai_select_btn:
		if _status_img != null:
			_status_img.visible = false
		if _btn_ai_select != null:
			_btn_ai_select.visible = true
			_btn_ai_select.set_orig_pos(2.0, 122.0)
			_btn_ai_select.fixed_hitbox_size = Vector2(94.0, 18.0)
			CAUISkinRegistry.bind_button(_btn_ai_select, _last_img_lib, "prepare_ai_select_char", "", Vector2(94.0, 18.0), "blue", true)
	else:
		if _btn_ai_select != null:
			_btn_ai_select.visible = false
		var status_frame: int = 0
		if _is_master:
			status_frame = 2
		elif _is_ready:
			status_frame = 1
		_bind_status_strip(status_frame)

	# HeartPoint button (sub_6C9F86 L576708: hidden by default, only shown if explicitly enabled)
	if _heart_btn != null:
		var show_heart: bool = bool(data.get("show_heart", false))
		_heart_btn.visible = show_heart
		if show_heart and _last_img_lib != null:
			_heart_btn.set_orig_pos(3.0, 123.0)
			CAUISkinRegistry.bind_button(_heart_btn, _last_img_lib, "prepare_heart", "", Vector2(18.0, 18.0), "red", true)

	var flag_rect: Rect2 = _sync_ai_flag_geometry()
	if _ai_flag_ctrl != null:
		_ai_flag_ctrl.visible = show_ai_lv
		if show_ai_lv:
			_ai_flag_ctrl.queue_redraw()
	var lv_up_skin: String = "prepare_ai_level_up" if slot_skin_mode == "ai_battle" else "prepare_practice_level_up"
	var lv_down_skin: String = "prepare_ai_level_down" if slot_skin_mode == "ai_battle" else "prepare_practice_level_down"
	if _btn_lv_up != null:
		_btn_lv_up.visible = show_ai_lv
		if show_ai_lv:
			_btn_lv_up.fixed_hitbox_size = Vector2(19.0, 18.0)
			if _last_img_lib != null:
				CAUISkinRegistry.bind_button(_btn_lv_up, _last_img_lib, lv_up_skin, "", Vector2(19.0, 18.0), "gold", true)
	if _btn_lv_down != null:
		_btn_lv_down.visible = show_ai_lv
		if show_ai_lv:
			_btn_lv_down.fixed_hitbox_size = Vector2(19.0, 18.0)
			if _last_img_lib != null:
				CAUISkinRegistry.bind_button(_btn_lv_down, _last_img_lib, lv_down_skin, "", Vector2(19.0, 18.0), "blue", true)
	if show_ai_lv:
		_sync_lv_button_positions(flag_rect)

	queue_redraw()


func set_empty(closed: bool = true, locked: bool = false) -> void:
	_occupied = false
	_closed = closed
	_locked = locked
	_is_master = false
	_is_ready = false
	_is_bot = false
	ai_level = 1
	if sim_id_slot != null:
		sim_id_slot.clear_slot()
		sim_id_slot.is_closed = closed or locked

	if _game_slot != null:
		_game_slot.visible = false
		_game_slot.stop_fanfare()
		_game_slot.stop_emotion_actor()
	if _ai_flag_ctrl != null:
		_ai_flag_ctrl.visible = false
	if _name_lbl != null:
		_name_lbl.text = ""
		_name_lbl.visible = false
	if _rpg_lv_lbl != null:
		_rpg_lv_lbl.text = ""
		_rpg_lv_lbl.visible = false
	if _status_img != null:
		_status_img.visible = false
	if _heart_btn != null:
		_heart_btn.visible = false
	if _btn_ai_select != null:
		_btn_ai_select.visible = false
	if _btn_lv_up != null:
		_btn_lv_up.visible = false
	if _btn_lv_down != null:
		_btn_lv_down.visible = false

	# Empty/Closed slot displays authentic PRE_Bt_Slot-Open or PRE_Bt_Slot-Close at (0, 0)
	if _toggle_btn != null:
		var show_btn: bool = (slot_index > 0 or closed)
		_toggle_btn.visible = show_btn
		_toggle_btn.enable_btn(not locked)
		if show_btn:
			var btn_sz: Vector2 = BTN_SIZE_RPG if slot_skin_mode == "rpg" else BTN_SIZE_STD
			_toggle_btn.set_orig_pos(0.0, 0.0)
			_toggle_btn.fixed_hitbox_size = btn_sz
			CAUISkinRegistry.bind_button(
				_toggle_btn,
				_last_img_lib,
				_slot_btn_skin_key(closed or locked),
				"",
				btn_sz,
				"blue",
				true
			)
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if _locked:
		return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			if AppContext.active_instance != null:
				AppContext.active_instance.emit_ui_sound("Bt_c_Pop")
			slot_clicked.emit(slot_index)
			accept_event()
		elif mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed and _occupied:
			if AppContext.active_instance != null:
				AppContext.active_instance.emit_ui_sound("Bt_c_Pop")
			team_cycle_requested.emit(slot_index)
			accept_event()
