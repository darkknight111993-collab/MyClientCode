# @orig_class: CUIItemSlot, CCtrlInner, CCtrlPosition
# @port_phase: P2_UI_CORE
class_name CACtrlSlotLayout
extends Control

# Mirrors CUIItemSlot (Client/sim/ui/ui_item_slot.gd) + CCtrlInner / CCtrlPosition layout anchors.
# Reusable item/equipment/shop/quickbar slot with icon rendering, stack count, lock badge, and gold selection frame.

signal slot_clicked(slot_index: int, item_id: int)
signal slot_double_clicked(slot_index: int, item_id: int)
signal slot_right_clicked(slot_index: int, item_id: int)
signal slot_hovered(slot_index: int, item_id: int, is_entering: bool)
signal slot_item_dropped(slot_index: int, payload: Dictionary)

var slot_index: int = 0
var sim_slot: UIItemSlot = null
var icon_renderer: CAIconRenderer = null
var bg_sprite: CAImageResource = null

var item_id: int = -1
var stack_count: int = 0
var locked: bool = false
var equipped: bool = false
var selected: bool = false
var hovered: bool = false
var icon_rel_path: String = ""
var inner_padding: Vector2 = Vector2(4.0, 4.0)
var drag_enabled: bool = false
var drag_tag: String = ""
var drag_payload: Dictionary = {}
var accept_drop_tags: Array[String] = []
var no_fallback_draw: bool = false
var is_new: bool = false
var is_timed: bool = false
var is_rent: bool = false
var slot_mode: int = 0 # 0=standard MyPage bag, 5=PetWnd
var compact_frame_mode: bool = false # True for category/emote/deco slots
var filled_bg_frame: int = -1 # MP_Img frame drawn behind item to mask "TRONG TRON" (sub_828BD7=6, sub_828D5E=4)
var compact_highlight_frame: int = 15 # MP_Img hover/select frame (sub_828BD7=7, sub_828D5E=5)
var frame_sprite: CAImageResource = null # MyInfo/MP_Img
var new_badge_sprite: CAImageResource = null # MyInfo/MP_IcoNew
var time_badge_sprite: CAImageResource = null # Shop/S_IconTime
var rent_badge_sprite: CAImageResource = null # Shop/S_IconRent
var lock_badge_sprite: CAImageResource = null # optional lock sprite
var _blink_accum: float = 0.0


func _init(p_slot_index: int = 0, p_size: Vector2 = Vector2(48.0, 48.0)) -> void:
	slot_index = p_slot_index
	size = p_size
	custom_minimum_size = p_size
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	mouse_entered.connect(_on_mouse_enter)
	mouse_exited.connect(_on_mouse_exit)


func bind_sim_slot(p_sim: UIItemSlot, p_icon_renderer: CAIconRenderer = null, p_icon_path: String = "") -> void:
	sim_slot = p_sim
	icon_renderer = p_icon_renderer
	icon_rel_path = p_icon_path
	sync_from_sim()


func sync_from_sim() -> void:
	if sim_slot != null:
		item_id = sim_slot.item_id
		stack_count = sim_slot.stack_count
		locked = sim_slot.locked
		selected = sim_slot.selected
	queue_redraw()


func set_slot_item(p_item_id: int, p_count: int = 1, p_icon_path: String = "") -> void:
	item_id = p_item_id
	stack_count = maxi(0, p_count)
	icon_rel_path = p_icon_path
	if sim_slot != null:
		sim_slot.set_item(item_id, stack_count)
	queue_redraw()


func clear_slot() -> void:
	item_id = -1
	stack_count = 0
	equipped = false
	selected = false
	is_new = false
	is_timed = false
	is_rent = false
	icon_rel_path = ""
	if sim_slot != null:
		sim_slot.clear_item()
	queue_redraw()


# Mirrors CCtrlPosition / CCtrlInner relative placement inside a parent container
static func place_inner(ctrl: Control, parent_size: Vector2, anchor_ratio: Vector2, offset: Vector2 = Vector2.ZERO) -> void:
	if ctrl == null:
		return
	ctrl.position = Vector2(
		parent_size.x * anchor_ratio.x - ctrl.size.x * anchor_ratio.x + offset.x,
		parent_size.y * anchor_ratio.y - ctrl.size.y * anchor_ratio.y + offset.y
	)


func _on_mouse_enter() -> void:
	hovered = true
	queue_redraw()
	slot_hovered.emit(slot_index, item_id, true)


func _on_mouse_exit() -> void:
	hovered = false
	queue_redraw()
	slot_hovered.emit(slot_index, item_id, false)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed:
			if mb.button_index == MOUSE_BUTTON_LEFT:
				if mb.double_click:
					slot_double_clicked.emit(slot_index, item_id)
				else:
					slot_clicked.emit(slot_index, item_id)
				accept_event()
			elif mb.button_index == MOUSE_BUTTON_RIGHT:
				slot_right_clicked.emit(slot_index, item_id)
				accept_event()


func _get_drag_data(_at_position: Vector2) -> Variant:
	if not drag_enabled or item_id < 0 or stack_count <= 0 or drag_payload.is_empty():
		return null
	var payload: Dictionary = drag_payload.duplicate(true)
	if not drag_tag.is_empty() and not payload.has("tag"):
		payload["tag"] = drag_tag
	var prev := Control.new()
	prev.size = size
	var prev_slot := CACtrlSlotLayout.new(slot_index, size)
	prev_slot.icon_renderer = icon_renderer
	prev_slot.set_slot_item(item_id, stack_count, icon_rel_path)
	prev_slot.modulate = Color(1.0, 1.0, 1.0, 0.85)
	prev.add_child(prev_slot)
	set_drag_preview(prev)
	return payload


func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	if accept_drop_tags.is_empty() or not (data is Dictionary):
		return false
	var d: Dictionary = data as Dictionary
	var tag: String = str(d.get("tag", ""))
	return not tag.is_empty() and accept_drop_tags.has(tag)


func _drop_data(_at_position: Vector2, data: Variant) -> void:
	if not _can_drop_data(Vector2.ZERO, data):
		return
	slot_item_dropped.emit(slot_index, (data as Dictionary).duplicate(true))


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	if bg_sprite != null and bg_sprite.is_valid():
		var btex: Texture2D = bg_sprite.get_frame_texture(0)
		if btex != null:
			draw_texture_rect(btex, r, false)
	elif not no_fallback_draw:
		draw_rect(r, Color(0.10, 0.24, 0.50, 0.88), true)
		draw_rect(r, Color(0.42, 0.72, 0.98, 0.90), false, 1.5)

	var inner_pos: Vector2 = inner_padding
	var inner_sz: Vector2 = Vector2(maxf(8.0, size.x - inner_padding.x * 2.0), maxf(8.0, size.y - inner_padding.y * 2.0))

	# Filled slot mask behind equipped item (IDA sub_828BD7: MP_Img frame 6; sub_828D5E: frame 4)
	if item_id >= 0 and stack_count > 0 and filled_bg_frame >= 0 and frame_sprite != null and frame_sprite.is_valid():
		if filled_bg_frame < frame_sprite.get_frame_count():
			var mtex: Texture2D = frame_sprite.get_frame_texture(filled_bg_frame)
			if mtex != null:
				draw_texture(mtex, frame_sprite.get_frame_offset(filled_bg_frame))

	# Frame highlight (C++ sub_88C053: MP_Img frame 0=hover, 1..2=selected blink, 3=equipped; sub_828BD7=7, sub_828D5E=5)
	if frame_sprite != null and frame_sprite.is_valid():
		var f_idx: int = -1
		if compact_frame_mode:
			if hovered or selected:
				f_idx = compact_highlight_frame if frame_sprite.get_frame_count() > compact_highlight_frame else 0
		else:
			if selected and slot_mode != 5:
				f_idx = 1 + (int(Time.get_ticks_msec() / 250) % 2)
			elif equipped:
				f_idx = 3 if frame_sprite.get_frame_count() > 3 else 0
			elif hovered:
				f_idx = 0
		if f_idx >= 0 and f_idx < frame_sprite.get_frame_count():
			var ftex: Texture2D = frame_sprite.get_frame_texture(f_idx)
			if ftex != null:
				if compact_frame_mode and (ftex.get_size().x > size.x + 6.0 or ftex.get_size().y > size.y + 6.0):
					draw_texture_rect(ftex, r, false)
				else:
					draw_texture(ftex, frame_sprite.get_frame_offset(f_idx))

	if item_id >= 0 and stack_count > 0:
		if icon_renderer != null:
			icon_renderer.draw_icon(self, item_id, inner_pos, 0, inner_sz, icon_rel_path, Color.WHITE, no_fallback_draw)
		elif not no_fallback_draw:
			draw_rect(Rect2(inner_pos, inner_sz), Color(0.24, 0.54, 0.92, 0.85), true)

		# NEW badge top-left (ca_part2.c:54423: MyInfo/MP_IcoNew)
		if is_new and new_badge_sprite != null and new_badge_sprite.is_valid():
			var ntex: Texture2D = new_badge_sprite.get_frame_texture(0)
			if ntex != null:
				draw_texture(ntex, Vector2(-3.0, -3.0) + new_badge_sprite.get_frame_offset(0))

		# Timed / Rent badge (ca_part2.c:54441-54453: Shop/S_IconTime, Shop/S_IconRent)
		if is_rent and rent_badge_sprite != null and rent_badge_sprite.is_valid():
			var rtex: Texture2D = rent_badge_sprite.get_frame_texture(0)
			if rtex != null:
				draw_texture(rtex, Vector2(3.0, size.y - rtex.get_size().y - 3.0) + rent_badge_sprite.get_frame_offset(0))
		elif is_timed and time_badge_sprite != null and time_badge_sprite.is_valid():
			var ttex: Texture2D = time_badge_sprite.get_frame_texture(0)
			if ttex != null:
				draw_texture(ttex, Vector2(3.0, size.y - ttex.get_size().y - 3.0) + time_badge_sprite.get_frame_offset(0))

		# Stack count (ca_part2.c:54470: xN bottom-right)
		if stack_count > 1:
			var font: Font = ThemeDB.fallback_font
			if font != null:
				var cnt_str: String = "x%d" % stack_count
				var is_tiny: bool = compact_frame_mode and size.x <= 36.0
				var fsize: int = 9 if is_tiny else 11
				var pad_x: float = 2.0 if is_tiny else 4.0
				var pos_y: float = size.y - (2.0 if is_tiny else 4.0)
				var draw_w: float = size.x - (pad_x * 2.0)
				draw_string_outline(font, Vector2(pad_x, pos_y), cnt_str, HORIZONTAL_ALIGNMENT_RIGHT, draw_w, fsize, 2, Color(0.05, 0.08, 0.16))
				draw_string(font, Vector2(pad_x, pos_y), cnt_str, HORIZONTAL_ALIGNMENT_RIGHT, draw_w, fsize, Color(1.0, 0.96, 0.74))

	if locked:
		if lock_badge_sprite != null and lock_badge_sprite.is_valid():
			var ltex: Texture2D = lock_badge_sprite.get_frame_texture(0)
			if ltex != null:
				draw_texture(ltex, Vector2(2.0, 2.0) + lock_badge_sprite.get_frame_offset(0))
		elif not no_fallback_draw:
			draw_rect(r, Color(0.04, 0.08, 0.16, 0.52), true)
		var font2: Font = ThemeDB.fallback_font
		if font2 != null and (lock_badge_sprite == null or not lock_badge_sprite.is_valid()):
			draw_string_outline(font2, Vector2(0.0, size.y * 0.62), "KHÓA", HORIZONTAL_ALIGNMENT_CENTER, size.x, 10, 2, Color(0.04, 0.08, 0.16))
			draw_string(font2, Vector2(0.0, size.y * 0.62), "KHÓA", HORIZONTAL_ALIGNMENT_CENTER, size.x, 10, Color(1.0, 0.72, 0.36))

	if not no_fallback_draw:
		if equipped:
			var eq_badge := Rect2(Vector2(2.0, 2.0), Vector2(16.0, 14.0))
			draw_rect(eq_badge, Color(0.12, 0.72, 0.30, 0.95), true)
			draw_rect(eq_badge, Color(0.88, 1.0, 0.86, 0.95), false, 1.0)
			var font_eq: Font = ThemeDB.fallback_font
			if font_eq != null:
				draw_string(font_eq, Vector2(2.0, 12.5), "E", HORIZONTAL_ALIGNMENT_CENTER, 16.0, 10, Color(1.0, 1.0, 1.0))
		if selected:
			draw_rect(r, Color(1.0, 0.86, 0.18, 1.0), false, 2.5)
		elif equipped:
			draw_rect(r, Color(0.28, 0.92, 0.46, 0.92), false, 1.8)
		elif hovered:
			draw_rect(r, Color(0.84, 0.96, 1.0, 0.95), false, 2.0)
