# @orig_class: CGOItemBird
# @c_ref: code_0172.c sub_5B6C51, sub_5B6D27, sub_5B6DD9, sub_5B69AA, sub_5B6714, sub_5B6683, sub_5B66BE (off_C3601C, TD 0x00E2FFC4, 380 B)
# @status: done
class_name GOItemBird
extends GameObject

const ORIG_VTABLE_ADDR: int = 0x00C3601C
const ORIG_RTTI_TD_ADDR: int = 0x00E2FFC4
const ORIG_SIZE_BYTES: int = 380

const TILE_PIXEL_SIZE: int = 40
const SPEED_PX_PER_TICK: int = 8           # this[36] = 8 in sub_5B6C51
const DROP_OFFSET_Y_PX: int = -119         # 40 * row - 119 in sub_5B69AA
const DROP_EXPIRE_TICKS: int = 100000      # expire arg 100000 in sub_728F9E call (sub_5B69AA)
const DRAW_SHADOW_OFFSET_Y_PX: int = 80    # v11 += 80 in sub_5B6714

# Exact C SFX IDs from sub_5B69AA (code_0172.c:1830, 1877-1878)
const SFX_AIRPLANE_LOOP: int = 70          # sub_6734D5(dword_E6083C, 70, 0, 1) on flight start fallback
const SFX_AIRPLANE_DROP: int = 71          # sub_6734D5(dword_E6083C, 71, 1, 0) on each item drop

# Verified Drive ObjectTable template names (strings 0xC360CC / 0xC360B0)
const TEMPLATE_AIRPLANE_DEFAULT: String = "Game/AirPlane1"
const TEMPLATE_AIRPLANE_SANTA: String = "Game/AirplaneSanta"

# Shared AirPlaneEvent constants (kept for CAirPlaneEvent / test_matrix_batches_004_019 compatibility)
const SANTA_COOLDOWN_MS: int = 2000
const MAX_SANTA_WAVES: int = 10
const TOOLTIP_BIG_SANTA: String = "Etc/BigSantaEventTooltip"
const TOOLTIP_RECT: Rect2i = Rect2i(123, 42, 195, 50)

var stage_ref: Variant = null              # this[37]
var speed_px_per_tick: int = SPEED_PX_PER_TICK # this[36]
var start_delay_ticks: int = 0             # this[38] (compared against 30 * stage_tick)
var is_flying: bool = false                # byte at this+156
var variant_type: int = 0                  # this[94]: 0=default, 1=Santa
var is_santa_variant: bool = false
var sound_channel_id: int = -1             # this[73]
var sound_path: String = ""                # this+260 (string)
var sprite_width: int = 0                  # this[93] (despawn threshold: pos_x < -sprite_width)
var flight_row: int = 0                    # this[74] (spawn Y = 40 * flight_row - 40)
var has_custom_effect: bool = false        # this[92]

# Multi-drop queue vectors (sub_5B6DD9: this[75..88], dropped flags byte[this+157+i])
var drop_count: int = 0                    # this[75]
var drop_item_codes: Array[int] = []       # this[76]
var drop_item_slots: Array[int] = []       # this[80]
var drop_cells: Array[Vector2i] = []       # this[84]: (col, row)
var drop_active_flags: Array[int] = []     # this[88]: 1=enabled, 0=canceled (sub_5B6683)
var drop_done_flags: Array[bool] = []      # byte[this+157+i]

# Legacy single-flight helper fields (used by compatibility step_flight wrapper)
var direction_x: int = -1                  # C flies right->left (x - speed)
var drop_target_x: int = 0
var has_dropped: bool = false
var last_played_sfx_ids: Array[int] = []


# @orig_method: 0x005B6C51 CGOItemBird::CGOItemBird
func _init(p_start_x: int = 0, p_start_y: int = 120, p_dir_x: int = -1, p_santa: bool = false) -> void:
	super._init()
	stage_ref = null
	speed_px_per_tick = SPEED_PX_PER_TICK
	start_delay_ticks = 0
	is_flying = false
	variant_type = 1 if p_santa else 0
	is_santa_variant = p_santa
	sound_channel_id = -1
	sound_path = ""
	sprite_width = 0
	flight_row = 0
	has_custom_effect = false
	drop_count = 0
	drop_item_codes = []
	drop_item_slots = []
	drop_cells = []
	drop_active_flags = []
	drop_done_flags = []
	pos_x = p_start_x
	pos_y = p_start_y
	# C sub_5B69AA always subtracts speed (right->left); keep explicit override only for legacy callers
	direction_x = -1 if p_dir_x <= 0 else 1
	drop_target_x = 0
	has_dropped = false
	last_played_sfx_ids = []
	set_valid(true)


# @orig_method: 0x005B6D27 CGOItemBird::~CGOItemBird
func dispose() -> void:
	dispose_sound()
	drop_item_codes.clear()
	drop_item_slots.clear()
	drop_cells.clear()
	drop_active_flags.clear()
	drop_done_flags.clear()
	drop_count = 0
	is_flying = false
	set_valid(false)


# @orig_method: 0x005B6DD9 CGOItemBird::Init
func init_bird(
	p_stage: Variant,
	p_variant: int,
	p_start_delay: int,
	p_item_codes: Array[int],
	p_cells: Array[Vector2i],
	p_item_slots: Array[int],
	p_sprite_width: int = 0,
	p_custom_template: String = "",
	p_custom_sound: String = ""
) -> bool:
	stage_ref = p_stage
	variant_type = p_variant
	is_santa_variant = (p_variant == 1)
	sound_path = ""
	if p_variant == 1:
		bind_template(TEMPLATE_AIRPLANE_SANTA, -1, [])
		sound_path = p_custom_sound
	elif p_variant == 0:
		if not p_custom_template.is_empty():
			bind_template(p_custom_template, -1, [])
			sound_path = p_custom_sound
		else:
			bind_template(TEMPLATE_AIRPLANE_DEFAULT, -1, [])
	if p_item_codes.size() != p_item_slots.size() or p_item_slots.size() != p_cells.size():
		return false
	drop_count = p_item_codes.size()
	drop_item_codes = p_item_codes.duplicate()
	drop_item_slots = p_item_slots.duplicate()
	drop_cells = p_cells.duplicate()
	drop_active_flags.clear()
	drop_done_flags.clear()
	for _i in range(drop_count):
		drop_active_flags.append(1)
		drop_done_flags.append(false)
	flight_row = p_cells[0].y if drop_count > 0 else 0
	sound_channel_id = -1
	is_flying = false
	start_delay_ticks = p_start_delay
	sprite_width = p_sprite_width
	set_valid(true)
	return true


# @orig_method: 0x005B6683 CGOItemBird::CancelDropSlot
func cancel_drop_slot(p_slot_id: int) -> void:
	for i in range(drop_cells.size()):
		if i < drop_item_slots.size() and drop_item_slots[i] == p_slot_id:
			if i < drop_active_flags.size():
				drop_active_flags[i] = 0


# @orig_method: 0x005B66BE CGOItemBird::StopSound
func dispose_sound() -> void:
	if sound_channel_id != -1:
		sound_channel_id = -1


# @orig_method: 0x005B69AA CGOItemBird::StepAnim
# Returns Dictionary with spawned drops and SFX emitted this tick (C returns 5 waiting, 1 despawned, else anim step).
func step_bird(stage_tick: int, map_cols: int, on_drop_cb: Callable = Callable()) -> Dictionary:
	var result: Dictionary = {
		"status": 5,
		"drops": [],
		"sfx_ids": [],
		"started": false,
		"despawned": false,
	}
	if not is_valid:
		result["status"] = 0
		return result
	if is_flying:
		set_pos(pos_x - speed_px_per_tick, pos_y)
		for i in range(drop_count):
			if i >= drop_done_flags.size() or drop_done_flags[i]:
				continue
			var cell: Vector2i = drop_cells[i]
			var active_flag: int = drop_active_flags[i] if i < drop_active_flags.size() else 0
			# C: if (v12 + this[36] + 2 < 40 * cell_col && active[i] == 1)
			if pos_x + speed_px_per_tick + 2 < TILE_PIXEL_SIZE * cell.x and active_flag == 1:
				drop_done_flags[i] = true
				var drop_info: Dictionary = {
					"col": cell.x,
					"row": cell.y,
					"pos_x": TILE_PIXEL_SIZE * cell.x + 20,
					"pos_y": TILE_PIXEL_SIZE * cell.y + DROP_OFFSET_Y_PX,
					"item_code": drop_item_codes[i],
					"slot_id": drop_item_slots[i],
					"expire_ticks": DROP_EXPIRE_TICKS,
				}
				if on_drop_cb.is_valid():
					var skip: bool = bool(on_drop_cb.call(drop_info))
					if skip:
						continue
				(result["drops"] as Array).append(drop_info)
				(result["sfx_ids"] as Array).append(SFX_AIRPLANE_DROP)
				last_played_sfx_ids.append(SFX_AIRPLANE_DROP)
		if pos_x < -sprite_width:
			set_valid(false)
			dispose_sound()
			result["status"] = 1
			result["despawned"] = true
			return result
		result["status"] = super.step_anim()
		return result
	# Waiting for 30 * stage_tick >= start_delay_ticks (sub_5B69AA:1777, 1855)
	if 30 * stage_tick >= start_delay_ticks:
		set_pos(TILE_PIXEL_SIZE * map_cols, TILE_PIXEL_SIZE * flight_row - 40)
		is_flying = true
		result["started"] = true
		if sound_channel_id == -1:
			sound_channel_id = SFX_AIRPLANE_LOOP
			(result["sfx_ids"] as Array).append(SFX_AIRPLANE_LOOP)
			last_played_sfx_ids.append(SFX_AIRPLANE_LOOP)
	result["status"] = 5
	return result


# @orig_method: 0x005B6714 CGOItemBird::Draw (ground/shadow anchor offset)
func get_draw_shadow_pos() -> Vector2i:
	return Vector2i(pos_x, pos_y + DRAW_SHADOW_OFFSET_Y_PX)


# Compatibility helper for callers expecting single-flight step_flight()
func step_flight() -> Dictionary:
	if not is_valid:
		return {"dropped": false}
	if not is_flying:
		is_flying = true
		if sound_channel_id == -1:
			sound_channel_id = SFX_AIRPLANE_LOOP
			last_played_sfx_ids.append(SFX_AIRPLANE_LOOP)
	pos_x += direction_x * speed_px_per_tick
	var dropped_now: bool = false
	if not has_dropped:
		if (direction_x < 0 and pos_x + speed_px_per_tick + 2 < drop_target_x) or (direction_x > 0 and pos_x >= drop_target_x):
			has_dropped = true
			dropped_now = true
			last_played_sfx_ids.append(SFX_AIRPLANE_DROP)
	return {
		"dropped": dropped_now,
		"drop_pos": Vector2i(pos_x, pos_y + DROP_OFFSET_Y_PX),
		"sfx_id": SFX_AIRPLANE_DROP if dropped_now else -1,
	}
