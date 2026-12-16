# @orig_class: CGameSlot, CGameSessionSlot, CIDSlot, CSlotList, CSlotListMain, CSlotViewer, CSlotWndViewer, CSlotDecoWnd, CGOSlotDecorator, CGameSlotAutoEmotion, CGameSlotFanfare, CShopSlotWnd, CMarketSlotWnd, CMagicBookMarketSlotWnd, CSlotViewerStrategy
# @port_phase: P3_3_LOBBY_PREPARE
class_name CASlotViewerView
extends Control

# Authentic Crazy Arcade Prepare Room player slot mirroring CPrepareStage::DrawSlots (sub_6CE9B8),
# CPrepareStage::DrawSlotStatus (sub_6C2E81), CreateControls slot Open/Close (sub_6CA170 L576955-576992),
# CreateHeartButtons (sub_6C9F86 L576656-576719), and CPrepareStrategyTutorial (sub_6D6A76 L585744-585788).
# Strictly zero-invented UI: no synthetic StyleBoxFlat frames, no invented Vietnamese badge clutter.

signal slot_clicked(slot_index: int)
signal slot_toggle_requested(slot_index: int)
signal team_cycle_requested(slot_index: int)
signal heart_clicked(slot_index: int)
signal practice_level_delta(slot_index: int, delta: int)

const STD_SLOT_SIZE: Vector2 = Vector2(102.0, 140.0)
const RPG_SLOT_SIZE: Vector2 = Vector2(178.0, 178.0)
const BTN_SIZE_STD: Vector2 = Vector2(98.0, 98.0)
const BTN_SIZE_RPG: Vector2 = Vector2(131.0, 110.0)

var slot_index: int = 0
var slot_skin_mode: String = "normal" # normal | rpg | ai_battle | hc | practice
var no_fallback_draw: bool = true

var _toggle_btn: CACtrlButton = null
var _avatar: CAAvatarRenderer = null
var _name_lbl: CACtrlLabel = null
var _rpg_lv_lbl: CACtrlLabel = null
var _status_img: CACtrlImage = null
var _heart_btn: CACtrlButton = null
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


func _init(p_slot_index: int = 0) -> void:
	slot_index = p_slot_index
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

	# 2. Occupied player avatar renderer (CGameSlot::OnDraw sub_650712 / sub_6CE9B8 L579647)
	_avatar = CAAvatarRenderer.new(CAAvatarRenderer.EContextMode.MODE_MY_INFO, Vector2(76.0, 80.0))
	_avatar.position = Vector2(13.0, 14.0)
	_avatar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_avatar.visible = false
	add_child(_avatar)

	# 3. RPG level label (sub_6CE9B8 L579534-579539: RGB(144, 255, 0), RPG mode only)
	_rpg_lv_lbl = CACtrlLabel.new(3315 + slot_index, "", Vector2(8.0, 4.0))
	_rpg_lv_lbl.set_orig_rect(8.0, 4.0, 42.0, 16.0)
	_rpg_lv_lbl.apply_outline_style(10, Color(0.565, 1.0, 0.0), Color.BLACK, 2, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_CENTER)
	_rpg_lv_lbl.visible = false
	add_child(_rpg_lv_lbl)

	# 4. Player nickname (sub_6CE9B8 L579485, L579577: centered in 86px at (slot_x + 6, slot_y + 107))
	_name_lbl = CACtrlLabel.new(3330 + slot_index, "", Vector2(6.0, 107.0))
	_name_lbl.set_orig_rect(6.0, 107.0, 86.0, 15.0)
	_name_lbl.apply_outline_style(10, Color.WHITE, Color.BLACK, 2, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
	_name_lbl.visible = false
	add_child(_name_lbl)

	# 5. Ready / Master / AI status strip (Prepare/PRE_Img frames 0..3 at (2, 122); RPG: RPG_Pre_Img at (0, 151))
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

	# 7. Practice AI LevelUp (4008+i) & LevelDown (4000+i, +44px Y) — sub_6D6A76 L585744-585788
	_btn_lv_up = CACtrlButton.new(4008 + slot_index, Vector2(78.0, 22.0))
	_btn_lv_up.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
	_btn_lv_up.no_fallback_draw = true
	_btn_lv_up.click_sound_wave = "Bt_c_Pop"
	_btn_lv_up.hover_sound_wave = "Bt_r_Default"
	_btn_lv_up.visible = false
	_btn_lv_up.pressed.connect(func() -> void:
		practice_level_delta.emit(slot_index, 1)
	)
	add_child(_btn_lv_up)

	_btn_lv_down = CACtrlButton.new(4000 + slot_index, Vector2(78.0, 66.0))
	_btn_lv_down.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
	_btn_lv_down.no_fallback_draw = true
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
		_avatar.position = Vector2(51.0, 34.0)
		_name_lbl.set_orig_rect(50.0, 4.0, 120.0, 16.0)
		_name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		_status_img.set_orig_pos(0.0, 151.0)
	else:
		_avatar.position = Vector2(13.0, 14.0)
		_name_lbl.set_orig_rect(6.0, 107.0, 86.0, 15.0)
		_name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_status_img.set_orig_pos(2.0, 122.0)
	queue_redraw()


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


func _bind_status_strip(frame_idx: int) -> void:
	if _status_img == null:
		return
	if _last_img_lib == null:
		_status_img.visible = false
		return
	var skin_key: String = "prepare_rpg_img" if slot_skin_mode == "rpg" else "prepare_img"
	var pos: Vector2 = Vector2(0.0, 151.0) if slot_skin_mode == "rpg" else Vector2(2.0, 122.0)
	var ok: bool = _status_img.bind_sprite(
		_last_img_lib,
		CAUISkinRegistry.get_button_candidates(skin_key),
		pos,
		false,
		Vector2(96.0, 18.0),
		true,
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
	_closed = bool(data.get("closed", false))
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

	# Occupied slot hides the empty Open/Close button (sub_6C36C7 L571953-571957)
	if _toggle_btn != null:
		_toggle_btn.visible = false

	# Avatar
	if _avatar != null:
		_avatar.visible = true
		var slot_ld_v: Variant = data.get("loadout", {})
		var slot_ld: Dictionary = slot_ld_v as Dictionary if slot_ld_v is Dictionary else {}
		_avatar.bind_context(_last_img_lib, null, cid, slot_ld)

	# Nickname (+ RPG Lv.X in RPG mode)
	if _rpg_lv_lbl != null:
		_rpg_lv_lbl.visible = (slot_skin_mode == "rpg")
		if _rpg_lv_lbl.visible:
			_rpg_lv_lbl.text = "Lv.%d" % maxi(1, rpg_lv)
	if _name_lbl != null:
		_name_lbl.text = nick
		_name_lbl.visible = not nick.is_empty()

	# Authentic status strip (Prepare/PRE_Img frames: 0=Normal, 1=Ready, 2=Master, 3=AI/Special)
	var status_frame: int = 0
	if _is_master:
		status_frame = 2
	elif _is_bot and (slot_skin_mode == "ai_battle" or slot_skin_mode == "practice"):
		status_frame = 3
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

	# Practice LevelUp/LevelDown (sub_6D6A76 L585744-585788: ONLY in Practice mode on AI slot)
	var show_prac_lv: bool = (slot_skin_mode == "practice" and _is_bot)
	if _btn_lv_up != null:
		_btn_lv_up.visible = show_prac_lv
		if show_prac_lv and _last_img_lib != null:
			_btn_lv_up.set_orig_pos(78.0, 22.0)
			CAUISkinRegistry.bind_button(_btn_lv_up, _last_img_lib, "prepare_practice_level_up", "", Vector2(20.0, 20.0), "gold", true)
	if _btn_lv_down != null:
		_btn_lv_down.visible = show_prac_lv
		if show_prac_lv and _last_img_lib != null:
			_btn_lv_down.set_orig_pos(78.0, 66.0)
			CAUISkinRegistry.bind_button(_btn_lv_down, _last_img_lib, "prepare_practice_level_down", "", Vector2(20.0, 20.0), "blue", true)

	queue_redraw()


func set_empty(closed: bool = false, locked: bool = false) -> void:
	_occupied = false
	_closed = closed
	_locked = locked
	_is_master = false
	_is_ready = false
	_is_bot = false

	if _avatar != null:
		_avatar.visible = false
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


func _draw() -> void:
	if not _occupied or slot_skin_mode == "rpg":
		return
	# Authentic team color badge inside occupied slot (sub_6CE9B8 L579590-579636):
	# Prepare/PRE_Img frame 12 drawn at (slot_x + 12, slot_y + 94), sliced by team_idx.
	if _pre_img_res != null and _pre_img_res.is_valid() and _pre_img_res.get_frame_count() > 12:
		var tex12: Texture2D = _pre_img_res.get_frame_texture(12)
		if tex12 != null:
			var tw: float = tex12.get_width()
			var th: float = tex12.get_height()
			var off12: Vector2 = _pre_img_res.get_frame_offset(12)
			var dst_pos := Vector2(12.0, 94.0) - off12
			if tw >= 160.0:
				# Multi-tile horizontal strip (8 teams + optional 9th AI tile, sub_6D679F L585654)
				var num_tiles: int = 9 if (int(tw) % 9 == 0 and int(tw) % 8 != 0) else 8
				var tile_w: float = tw / float(num_tiles)
				var tidx: int = clampi(_team_idx, 0, num_tiles - 1)
				var src_rect := Rect2(Vector2(float(tidx) * tile_w, 0.0), Vector2(tile_w, th))
				draw_texture_rect_region(tex12, Rect2(dst_pos, Vector2(tile_w, th)), src_rect)
			else:
				draw_texture(tex12, dst_pos)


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
