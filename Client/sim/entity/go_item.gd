# @orig_class: CGOItem
# @status: done
class_name GOItem
extends GameObject

const SFX_ITEM_SPAWN: int = 69
const TILE_PIXEL_SIZE: int = 40
const ITEM_CLOVER_CODE: int = AssetEnums.EItemCode.ITEM_ITEM_CLOVER
const EXPIRE_ALPHA_FULL_THRESHOLD: int = 166
const EXPIRE_ALPHA_MID_THRESHOLD: int = 66

const BOUNCE_H_PHASE1: Array[int] = [-33, -33, -33, -33, -33, -33, -33, -33, -33, -33, -32, -30, -27, -23, -18]
const BOUNCE_SPD_PHASE1: Array[int] = [16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16]
const BOUNCE_H_PHASE2: Array[int] = [-35, -55, -70, -80, -85, -80, -75, -70, -60, -45, -30, -18]
const BOUNCE_SPD_PHASE2: Array[int] = [10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10]
const BOUNCE_H_PHASE3: Array[int] = [-12, -17, -20, -17, -12, -17, -20, -17, -12, -17, -20, -17]
const BOUNCE_SPD_PHASE3: Array[int] = [10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10]
const BOUNCE_H_PHASE4: Array[int] = [-12, -17, -20, -17]
const BOUNCE_SPD_PHASE4: Array[int] = [10, 10, 10, 10]
const BOUNCE_DIR_X: Array[int] = [-1, 0, 1, 0]
const BOUNCE_DIR_Y: Array[int] = [0, -1, 0, 1]
# @c_ref: sub_8D661F / sub_8D68A5 / sub_8D6B63 (CDataI16Item 3-frame outline palette)
const OUTLINE_FRAME_COUNT: int = 3
const OUTLINE_COLORS: Array[Color] = [
	Color8(255, 255, 255, 255),
	Color8(255, 255, 20, 255),
	Color8(255, 152, 0, 255),
]

var alpha: int = 255
var spawn_delay_ticks: int = 0
var slot_id: int = -1
var item_code: int = -1
var src_pos_x: int = 0
var src_pos_y: int = 0
var arc_duration: int = 5
var has_sprite: bool = false
var sprite_anim_count: int = 0
var is_animated_template: bool = false
var bounce_tick: int = 0
var bounce_phase: int = 0
var is_bouncing: bool = false
var move_dir: int = 0
var bounce_pos_x: int = 0
var bounce_pos_y: int = 0
var bounce_height_offset: int = 0
var dest_row: int = 0
var dest_col: int = 0
var drop_param: int = -1
var expire_timer: int = -1
var default_idle_state: int = 0
var idle_bob_tick: int = 0
var map_cols: int = 15
var map_rows: int = 13

var _tile_grid_ref: TileGrid = null
var _wall_check_callback: Callable = Callable()
var _on_bounce_start_cb: Callable = Callable()
var _on_wrap_x_cb: Callable = Callable()
var _on_wrap_y_cb: Callable = Callable()
var bounce_events: Array[String] = []
var emitted_sounds: Array[int] = []
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


# @orig_method: 0x005B6003 CGOItem::CGOItem
func _init() -> void:
	alpha = 255
	spawn_delay_ticks = 0
	slot_id = -1
	item_code = -1
	src_pos_x = 0
	src_pos_y = 0
	arc_duration = 5
	has_sprite = false
	sprite_anim_count = 0
	is_animated_template = false
	bounce_tick = 0
	bounce_phase = 0
	is_bouncing = false
	move_dir = 0
	bounce_pos_x = 0
	bounce_pos_y = 0
	bounce_height_offset = 0
	dest_row = 0
	dest_col = 0
	drop_param = -1
	expire_timer = -1
	default_idle_state = 0
	idle_bob_tick = 0


func set_map_grid(p_grid: TileGrid) -> void:
	_tile_grid_ref = p_grid
	if p_grid != null:
		map_cols = p_grid.get_cols()
		map_rows = p_grid.get_rows()


func set_wall_check_callback(cb: Callable) -> void:
	_wall_check_callback = cb


func set_bounce_hooks(on_start: Callable = Callable(), on_wrap_x: Callable = Callable(), on_wrap_y: Callable = Callable()) -> void:
	_on_bounce_start_cb = on_start
	_on_wrap_x_cb = on_wrap_x
	_on_wrap_y_cb = on_wrap_y


func _is_bounce_cell_blocked(cell_row: int, cell_col: int) -> bool:
	if _wall_check_callback.is_valid():
		return bool(_wall_check_callback.call(cell_row, cell_col))
	if _tile_grid_ref != null:
		return _tile_grid_ref.is_box_blocked(cell_col, cell_row)
	return false


# @orig_method: 0x005B617B CGOItem::CanSpawnItem
# @c_ref: code_0172.c sub_5B617B checks sub_414543(this+28)==1 ? sub_414543(this+164)!=209 : 1 (does not call sub_58D4DA)
func can_spawn_item(_p_item_code: int = -1) -> bool:
	if is_valid:
		return item_code != ITEM_CLOVER_CODE
	return true


# @orig_method: 0x005B5C2A CGOItem::Init
func init_item(
	_stage: Variant,
	p_slot_id: int,
	p_item_code: int,
	p_delay: int = 0,
	p_src_x: int = -1,
	p_src_y: int = -1,
	p_param8: int = -1,
	p_dest_x: int = 0,
	p_dest_y: int = 0
) -> void:
	slot_id = s32(p_slot_id)
	item_code = s32(p_item_code)
	spawn_delay_ticks = s32(p_delay)
	set_pos(p_dest_x, p_dest_y)
	if p_src_x == -1 or p_src_y == -1:
		arc_duration = 5
		src_pos_x = pos_x
		src_pos_y = pos_y
	else:
		arc_duration = 15
		src_pos_x = s32(p_src_x)
		src_pos_y = s32(p_src_y)
	drop_param = s32(p_param8)
	state = -1
	anim_index = 0
	anim_counter = 0
	idle_bob_tick = 0
	set_valid(true)
	sync_last_update_pos()


# @orig_method: 0x005B63DE CGOItem::BindIcon
func bind_icon(p_anim_count: int = 1) -> void:
	has_sprite = true
	sprite_anim_count = maxi(p_anim_count, 0)


# @c_ref: sub_89F9E0 (ca_part2.c:70472) — only "SItem/*" templates use animated ObjectTable playback.
static func is_animated_item_template_name(tpl_name: String) -> bool:
	var clean: String = tpl_name.strip_edges().to_lower()
	return clean.length() > 6 and clean.begins_with("sitem/")


# @orig_method: 0x005B6436 CGOItem::BindTemplate
func bind_item_template(t_name: String, t_id: int = -1, states: Array = []) -> bool:
	var ok: bool = bind_template(t_name, t_id, states)
	sprite_anim_count = states.size()
	has_sprite = ok
	return ok


# @orig_method: 0x005B6578 CGOItem::Spawn
func spawn_item(
	stage: Variant,
	p_slot_id: int,
	p_item_code: int,
	p_delay: int = 0,
	p_src_x: int = -1,
	p_src_y: int = -1,
	p_param8: int = -1,
	p_dest_x: int = 0,
	p_dest_y: int = 0,
	p_tpl_name: String = "",
	p_states: Array = [],
	p_is_animated: bool = false,
	p_expire_ticks: int = -1
) -> bool:
	if not can_spawn_item(p_item_code):
		return false
	is_animated_template = p_is_animated
	init_item(stage, p_slot_id, p_item_code, p_delay, p_src_x, p_src_y, p_param8, p_dest_x, p_dest_y)
	bind_item_template(p_tpl_name, p_item_code, p_states)
	expire_timer = s32(p_expire_ticks)
	return true


# @orig_method: 0x005B61D3 CGOItem::IsExpired
func is_expired() -> bool:
	return expire_timer == 0


# @orig_method: 0x005B61F3 CGOItem::UpdateExpireBlink
func update_expire_blink() -> void:
	if expire_timer <= 0:
		return
	expire_timer = s32(expire_timer - 1)
	if expire_timer > EXPIRE_ALPHA_FULL_THRESHOLD:
		alpha = 255
	elif expire_timer > EXPIRE_ALPHA_MID_THRESHOLD or (expire_timer & 3) < 2:
		alpha = 170
	else:
		alpha = 50


# @orig_method: 0x005B5D09 CGOItem::StepBounce
func step_bounce() -> void:
	if not is_bouncing:
		return
	bounce_tick = s32(bounce_tick + 1)
	match bounce_phase:
		0:
			if bounce_tick >= 3:
				bounce_phase = 1
				bounce_tick = 0
				bounce_events.append("bounce_start")
				if _on_bounce_start_cb.is_valid():
					_on_bounce_start_cb.call()
			else:
				return
		1:
			if bounce_tick > 14:
				bounce_phase = 3
				bounce_tick = 0
		2:
			if bounce_tick > 11:
				bounce_phase = 3
				bounce_tick = 0
		3:
			if bounce_tick > 11:
				bounce_phase = 4
				bounce_tick = 0
		4:
			if bounce_tick > 3:
				bounce_tick = 0
		_:
			return

	var spd: int = 0
	match bounce_phase:
		1:
			bounce_height_offset = BOUNCE_H_PHASE1[bounce_tick]
			spd = BOUNCE_SPD_PHASE1[bounce_tick]
		2:
			bounce_height_offset = BOUNCE_H_PHASE2[bounce_tick]
			spd = BOUNCE_SPD_PHASE2[bounce_tick]
		3:
			bounce_height_offset = BOUNCE_H_PHASE3[bounce_tick]
			spd = BOUNCE_SPD_PHASE3[bounce_tick]
		4:
			bounce_height_offset = BOUNCE_H_PHASE4[bounce_tick]
			spd = BOUNCE_SPD_PHASE4[bounce_tick]

	var dir_idx: int = clampi(move_dir, 0, 3)
	bounce_pos_x = s32(bounce_pos_x + spd * BOUNCE_DIR_X[dir_idx])
	bounce_pos_y = s32(bounce_pos_y + spd * BOUNCE_DIR_Y[dir_idx])

	var max_w: int = TILE_PIXEL_SIZE * map_cols
	var max_h: int = TILE_PIXEL_SIZE * map_rows
	if max_w > 0:
		if bounce_pos_x < 0:
			bounce_pos_x = s32(bounce_pos_x + max_w)
			bounce_events.append("wrap_x")
			if _on_wrap_x_cb.is_valid():
				_on_wrap_x_cb.call()
		elif bounce_pos_x >= max_w:
			bounce_pos_x = s32(bounce_pos_x - max_w)
			bounce_events.append("wrap_x")
			if _on_wrap_x_cb.is_valid():
				_on_wrap_x_cb.call()
	if max_h > 0:
		if bounce_pos_y < 0:
			bounce_pos_y = s32(bounce_pos_y + max_h)
			bounce_events.append("wrap_y")
			if _on_wrap_y_cb.is_valid():
				_on_wrap_y_cb.call()
		elif bounce_pos_y >= max_h:
			bounce_pos_y = s32(bounce_pos_y - max_h)
			bounce_events.append("wrap_y")
			if _on_wrap_y_cb.is_valid():
				_on_wrap_y_cb.call()

	set_pos(bounce_pos_x, s32(bounce_pos_y + bounce_height_offset))

	if bounce_phase == 4:
		if (
			(bounce_pos_y - 39) % TILE_PIXEL_SIZE == 0
			and bounce_pos_x % TILE_PIXEL_SIZE == 0
			and int(bounce_pos_y / TILE_PIXEL_SIZE) == dest_row
			and int(bounce_pos_x / TILE_PIXEL_SIZE) == dest_col
		):
			set_pos(TILE_PIXEL_SIZE * dest_col, TILE_PIXEL_SIZE * dest_row + 39)
			spawn_delay_ticks = 0
			is_bouncing = false
	elif bounce_phase == 1:
		if bounce_pos_x >= 0 and bounce_pos_x < max_w and bounce_pos_y >= 0 and bounce_pos_y < max_h:
			var cell_row: int = int(bounce_pos_y / TILE_PIXEL_SIZE)
			var cell_col: int = int(bounce_pos_x / TILE_PIXEL_SIZE)
			if _is_bounce_cell_blocked(cell_row, cell_col):
				bounce_pos_x = TILE_PIXEL_SIZE * cell_col
				bounce_pos_y = TILE_PIXEL_SIZE * cell_row + 39
				pos_y = s32(TILE_PIXEL_SIZE * cell_row + 9)
				bounce_tick = 0
				bounce_phase = 2


# @orig_method: 0x005B6282 CGOItem::StepAnim
func step_anim() -> int:
	update_expire_blink()
	if is_expired():
		set_valid(false)
	if sprite_anim_count == 0:
		return 0
	if not is_valid:
		set_state_and_reset(default_idle_state)
	if spawn_delay_ticks != 0:
		spawn_delay_ticks = s32(spawn_delay_ticks - 1)
		if spawn_delay_ticks != 0:
			return 4
		emitted_sounds.append(SFX_ITEM_SPAWN)
	if is_bouncing:
		step_bounce()
		return 4
	if state == -1:
		anim_index = s32(anim_index + 1)
		if anim_index == arc_duration:
			set_state_and_reset(default_idle_state)
			if is_animated_template:
				# @c_ref: code_0172.c sub_5B6282:1333 -> sub_654153(3u) % (10 * this[48])
				anim_index = (_rng.randi() % (10 * sprite_anim_count)) if sprite_anim_count > 0 else 0
		return 4
	if not is_animated_template:
		if anim_counter < 0:
			anim_counter = 0
		idle_bob_tick = s32(idle_bob_tick + 1)
		return 4
	var res: int = super.step_anim()
	if res == 2:
		if state != default_idle_state:
			set_state_and_reset(default_idle_state)
		# Godot guard: keep Bronze Item/Lucci (default_idle_state==0) from flipping to Silver state 1.
		# @c_ref: code_0172.c sub_5B6282:1356 has no template_name != "Item/Lucci" check.
		elif default_idle_state == 0 and template_name != "Item/Lucci" and (_rng.randi() % 100) < 30:
			set_state_and_reset(1)
	return res


# @orig_method: 0x005B5940 CGOItem::Draw (bobbing Y offset)
func get_bob_y_offset() -> int:
	if state == -1 or is_bouncing or is_animated_template:
		return 0
	var phase: int = int(int(maxi(idle_bob_tick, 0) % 60) / 5)
	return (9 - phase) if phase > 5 else (phase - 3)


# @orig_method: 0x005B5940 CGOItem::Draw (3-tick frame cycle for outlined icon)
func get_outline_frame_index(frame_count: int = OUTLINE_FRAME_COUNT) -> int:
	if frame_count <= 1 or state == -1 or is_bouncing or is_animated_template:
		return 0
	return int(int(maxi(idle_bob_tick, 0) % (3 * frame_count)) / 3)


# @orig_method: 0x005B5940 CGOItem::Draw
func get_arc_draw_pos() -> Vector2i:
	if state != -1 or arc_duration <= 0:
		return get_pos()
	var d: int = s32(arc_duration)
	var d2: int = s32(d * d)
	var half_d: int = s32(int(d / 2))
	var u: int = s32(anim_index - d)
	var v4: int = s32(u * u)
	var dx: int = s32(pos_x + int(s32(v4 * s32(src_pos_x - pos_x)) / d2))
	var dy: int = s32(pos_y + int(s32(v4 * s32(src_pos_y - pos_y)) / d2))
	if src_pos_x != pos_x or src_pos_y != pos_y:
		var h_diff: int = s32(anim_index - half_d)
		dy = s32(dy + s32(4 * int(s32(70 * s32(h_diff * h_diff)) / d2) - 40))
	return Vector2i(dx, dy)
