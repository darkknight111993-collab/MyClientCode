# @orig_class: CGOBomb
# @status: done
class_name GOBomb
extends GameObject

const TILE_SIZE: int = 40
const TILE_BOTTOM_OFFSET: int = 39

# dword_C7B88C (0x00C7B88C): 0=LEFT, 1=UP, 2=RIGHT, 3=DOWN (distinct from GameplayEnums.EDirection).
const DIR_LEFT: int = 0
const DIR_UP: int = 1
const DIR_RIGHT: int = 2
const DIR_DOWN: int = 3
const BOMB_DIR_DELTAS: Array[Vector2i] = [
	Vector2i(-1, 0),
	Vector2i(0, -1),
	Vector2i(1, 0),
	Vector2i(0, 1),
]

const FLAG_REMOTE: int = 0x04
const FLAG_STEALTH: int = 0x08
const FLAG_OWNER_VISIBLE: int = 0x10
const FLAG_EXTRA_32: int = 0x20

const SLIDE_IDLE: int = 0
const SLIDE_THROW_NORMAL: int = 1
const SLIDE_THROW_FAR: int = 2
const SLIDE_KICK: int = 3
const SLIDE_LANDED: int = 4

const RENDER_LAYER_NORMAL: int = 10010
const RENDER_LAYER_MOVING: int = 10012
const MAX_THROW_BOUNCES: int = 16

const THROW_P1_SPD_NORMAL: Array[int] = [16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16]
const THROW_P1_Z_NORMAL: Array[int] = [-33, -33, -33, -33, -33, -33, -33, -33, -33, -33, -32, -30, -27, -23, -18]
const THROW_P1_SPD_FAR: Array[int] = [16, 16, 16, 16, 16, 16, 16, 16, 16, 16]
const THROW_P1_Z_FAR: Array[int] = [-33, -33, -33, -33, -33, -32, -30, -27, -23, -18]
const THROW_P2_SPD: Array[int] = [10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10]
const THROW_P2_Z: Array[int] = [-35, -55, -70, -80, -85, -80, -75, -70, -60, -45, -30, -18]
const THROW_P3_SPD: Array[int] = [10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10]
const THROW_P3_Z: Array[int] = [-12, -17, -20, -17, -12, -17, -20, -17, -12, -17, -20, -17]
const THROW_P4_SPD: Array[int] = [10, 10, 10, 10]
const THROW_P4_Z: Array[int] = [-12, -17, -20, -17]

var sensor_trigger: SensorTrigger = SensorTrigger.new(1)

var aux_39: int = -1
var fuse_state_42: int = -1
var power: int = 0
var sub_power_48: int = 0
var kick_flag: int = 0
var bomb_flags: int = 0
var landed_flag: int = 0
var throw_start_x: int = -1
var throw_start_y: int = -1
var is_thrown_arc: int = 0
var throw_step: int = 0
var aux_66: int = 0
var aux_67: int = -1
var owner_slot: int = -1
var slide_blocked: bool = false
var reserved_74: int = 0
var deco_id: int = -1
var sub_id_78: int = 0
var exp_deco_id: int:
	get:
		return sub_id_78
	set(v):
		sub_id_78 = s32(v)
var param_82: int = 0
var param_85: int = 0
var param_88: int = -1
var param_91: int = 0
var bomb_type: int = 0
var spawn_time_lo: int = 0
var spawn_time_hi: int = 0
var mode_flag_100: int = 1
var snow_flag: int = 0
var settled_on_grid: bool = true # this + 51 (offset +204): sub_5910CA / sub_591209

var stage: RefCounted = null
var map_grid: TileGrid = null
var grid_row: int = 0
var grid_col: int = 0
var kick_dir: int = 0
var slide_state: int = SLIDE_IDLE
var throw_phase: int = 0
var throw_ticks: int = 0
var throw_x: int = 0
var throw_y: int = 0
var throw_z_offset: int = 0
var throw_dir: int = 0
var throw_bounce_count: int = 0
var throw_has_dest: bool = false
var last_z_bias: int = 0

var sensor_registered: bool = false
var detonation_pending: bool = false

var _owner_ref: WeakRef = null
var bomb_owner_ref: RefCounted:
	get:
		if _owner_ref == null:
			return null
		return _owner_ref.get_ref() as RefCounted
	set(v):
		_owner_ref = weakref(v) if v != null else null

var _wrap_x_cb: Callable = Callable()
var _wrap_y_cb: Callable = Callable()
var _bomb_at_cell_cb: Callable = Callable()
var _passable_cell_cb: Callable = Callable()
var _high_wall_cb: Callable = Callable()


static func u8(v: int) -> int:
	return v & 0xFF


static func u32(v: int) -> int:
	return v & 0xFFFFFFFF


# @orig_method: 0x0058FFBE CGOBomb::CGOBomb
func _init() -> void:
	sensor_trigger = SensorTrigger.new(1)
	aux_39 = -1
	fuse_state_42 = -1
	power = 0
	sub_power_48 = 0
	kick_flag = 0
	bomb_flags = 0
	landed_flag = 0
	throw_start_x = -1
	throw_start_y = -1
	is_thrown_arc = 0
	throw_step = 0
	aux_66 = 0
	aux_67 = -1
	owner_slot = -1
	slide_blocked = false
	reserved_74 = 0
	deco_id = -1
	sub_id_78 = 0
	param_82 = 0
	param_85 = 0
	param_88 = -1
	param_91 = 0
	bomb_type = 0
	spawn_time_lo = 0
	spawn_time_hi = 0
	mode_flag_100 = 1
	snow_flag = 0
	settled_on_grid = true
	stage = null
	map_grid = null
	grid_row = 0
	grid_col = 0
	kick_dir = 0
	slide_state = SLIDE_IDLE
	throw_phase = 0
	throw_ticks = 0
	throw_bounce_count = 0
	throw_has_dest = false
	throw_x = 0
	throw_y = 0
	throw_z_offset = 0
	throw_dir = 0
	last_z_bias = 0
	sensor_registered = false
	detonation_pending = false


# @orig_method: 0x00951748 CMovable::CalcSlideStep (ca_part2.c:224205..224217)
static func calc_slide_step(from_px: int, to_px: int) -> int:
	var dist: int = absi(to_px - from_px)
	if dist > 520:
		return 40
	if dist > 152:
		return int((dist - 1) / 8) + 1
	if dist > 20:
		return 20
	return dist


# @orig_method: 0x0058FA55 CGOBomb::SetStage
func set_stage(p_stage: RefCounted) -> void:
	stage = p_stage


func set_map_grid(p_map: TileGrid) -> void:
	map_grid = p_map


# @orig_method: 0x0058FADD CGOBomb::SetSnowFlag
func set_snow_flag(v: int) -> void:
	snow_flag = s32(v)


# @orig_method: 0x0058FAC2 CGOBomb::SetPos
func set_pos(x: int, y: int) -> void:
	super.set_pos(x, y)


func set_wrap_callbacks(on_wrap_x: Callable = Callable(), on_wrap_y: Callable = Callable()) -> void:
	_wrap_x_cb = on_wrap_x
	_wrap_y_cb = on_wrap_y


func set_cell_callbacks(
	on_bomb_at: Callable = Callable(),
	on_passable: Callable = Callable(),
	on_high_wall: Callable = Callable()
) -> void:
	_bomb_at_cell_cb = on_bomb_at
	_passable_cell_cb = on_passable
	_high_wall_cb = on_high_wall


# @orig_method: 0x0059107C CGOBomb::GetGridRow
func get_grid_row() -> int:
	return grid_row


# @orig_method: 0x00591087 CGOBomb::GetGridCol
func get_grid_col() -> int:
	return grid_col


# Current physical cell while sliding/flying (ca_part1.c:332984..332985 sub_59164B: pos_x / 40, pos_y / 40).
func get_current_grid_cell() -> Vector2i:
	if is_sliding_or_thrown():
		var cx: int = int(floor(float(pos_x + 20) / float(TILE_SIZE)))
		var cy: int = int(floor(float(pos_y - 19) / float(TILE_SIZE)))
		if map_grid != null:
			cx = clampi(cx, 0, maxi(map_grid.cols - 1, 0))
			cy = clampi(cy, 0, maxi(map_grid.rows - 1, 0))
		return Vector2i(cx, cy)
	return Vector2i(grid_col, grid_row)


# @orig_method: 0x00591092 CGOBomb::GetPower
func get_power() -> int:
	return power


# @orig_method: 0x0089FC1B CGOBomb::GetTriggerType
func get_trigger_type() -> int:
	return sensor_trigger.get_trigger_type()


# @orig_method: 0x00591B38 CGOBomb::GetEffectiveTriggerType
func get_effective_trigger_type() -> int:
	return sensor_trigger.get_effective_trigger_type()


func set_suppress_flag(flag: int) -> void:
	sensor_trigger.suppress_flag = flag


# @orig_method: 0x0059111A CGOBomb::IsExplodingOrPending
func is_exploding_or_pending() -> bool:
	return detonation_pending


# @orig_method: 0x0059119D CGOBomb::GetBombType
func get_bomb_type() -> int:
	return bomb_type


# @orig_method: 0x005910A9 CGOBomb::GetDecoId
func get_deco_id() -> int:
	return deco_id


# @orig_method: 0x005910B4 CGOBomb::GetExpDecoId
func get_exp_deco_id() -> int:
	return sub_id_78


# @orig_method: 0x005910FB CGOBomb::GetBombFlags
func get_bomb_flags() -> int:
	return bomb_flags


# @orig_method: 0x00591BB0 CGOBomb::IsStealth
func is_stealth() -> bool:
	return (bomb_flags & FLAG_STEALTH) != 0


# @orig_method: 0x00591BC0 CGOBomb::IsOwnerVisible
func is_owner_visible() -> bool:
	return (bomb_flags & FLAG_OWNER_VISIBLE) != 0


# @orig_method: 0x005910CA CGOBomb::IsSettledOnGrid (this + 51)
func is_settled_on_grid() -> bool:
	return settled_on_grid


# @orig_method: 0x00591209 CGOBomb::SetSettledOnGrid (this + 51 = 1)
func set_settled_on_grid(val: bool = true) -> void:
	settled_on_grid = val


# @orig_method: 0x00591187 CGOBomb::CanChainDetonate (default 1, 0 on CGOBombDomino)
func can_chain_detonate() -> bool:
	return is_valid and settled_on_grid and mode_flag_100 != 0


# @orig_method: 0x00591125 CGOBomb::IsKickSliding
func is_kick_sliding() -> bool:
	return slide_state == SLIDE_KICK


# @orig_method: 0x00591133 / 0x00591141 / 0x00591BD0 CGOBomb::IsThrown
func is_thrown() -> bool:
	return slide_state == SLIDE_THROW_NORMAL or slide_state == SLIDE_THROW_FAR


# Helper for physical movement/blast queries (includes kick slide and sprinkler arc in addition to sub_591BD0).
func is_sliding_or_thrown() -> bool:
	return is_thrown() or is_kick_sliding() or is_thrown_arc != 0


# @orig_method: 0x00591BEE CGOBomb::GetRenderLayerType
func get_render_layer_type() -> int:
	return RENDER_LAYER_MOVING if is_thrown() else RENDER_LAYER_NORMAL


# @orig_method: 0x00591C41 CGOBomb::CanDraw
func can_draw(tile_allows_bomb: bool = true) -> bool:
	if not is_valid:
		return false
	if is_thrown() and throw_phase == 0:
		return false
	if not is_thrown() and not is_kick_sliding():
		if not tile_allows_bomb:
			return false
	return true


# @orig_method: 0x00591CE3 CGOBomb::Render
func compute_throw_render_y() -> int:
	if is_thrown_arc != 0:
		var v8: float = 7.5 - float(absi(throw_step - 7))
		var lift: int = int(960 * int(v8 * v8) / 225)
		return s32(pos_y - lift)
	return s32(pos_y + throw_z_offset)


func get_draw_alpha(is_local_or_ally: bool = false) -> int:
	if is_stealth():
		return 128 if (is_local_or_ally and is_owner_visible()) else 8
	return 255


# @orig_method: 0x00591DB0 CGOBomb::RenderShadow
# @orig_method: 0x00591DB0 CGOBomb::CanDrawShadow
func can_draw_shadow(tile_has_shadow_suppression: bool = false) -> bool:
	if is_thrown():
		return true
	if not is_valid:
		return false
	return not tile_has_shadow_suppression


# @orig_method: 0x0059028D CGOBomb::ResetBomb
func reset_bomb(p_mode: int = 0) -> void:
	aux_39 = s32(p_mode)
	landed_flag = 0
	aux_67 = -1
	mode_flag_100 = 1
	is_thrown_arc = 0
	throw_step = 0
	slide_state = SLIDE_IDLE
	slide_blocked = false
	throw_phase = 0
	throw_ticks = 0
	throw_bounce_count = 0
	throw_has_dest = false
	throw_z_offset = 0
	last_z_bias = 0
	set_draw_z_bias(0)
	sensor_trigger.suppress_flag = GameplayEnums.ESensorSuppressFlag.SENSOR_ACTIVE
	sensor_registered = false
	detonation_pending = false
	settled_on_grid = false
	set_valid(false)


# @orig_method: 0x0058FA7E CGOBomb::IsRpgMonsterBomb (ca_part1.c:331646-331649)
func is_rpg_monster_bomb(is_rpg_mode: bool = false) -> bool:
	return is_rpg_mode and u32(aux_67) > 11 and state == 0


# @orig_method: 0x00592463 CGOBomb::ResolveBombTemplate (ca_part1.c:333686-333777)
func resolve_bomb_template(deco_man: BombDecoMan = null, is_rpg_mode: bool = false) -> String:
	if is_rpg_monster_bomb(is_rpg_mode):
		return "Bomb/RPGMonBomb01"
	# @c_ref: ca_part1.c:333726..333737 (sub_5911BE reads this+248 / this[62] = is_thrown_arc)
	if is_thrown_arc != 0:
		return "Bomb/SprinklerBomb"
	# @c_ref: ca_part1.c:333738..333743 (sub_591BB8 checks FLAG_REMOTE 0x04)
	if (bomb_flags & FLAG_REMOTE) != 0:
		return "Bomb/RemoteBomb"
	if deco_id > 0:
		if deco_man == null or deco_man.check_bomb_deco_table(deco_id):
			return BombDecoMan.format_bomb_deco_path(deco_id)
	return "Bomb/BasicBomb"


# @orig_method: 0x00592609 CGOBomb::SpawnInit
func spawn_init(desc: Dictionary, p_map: TileGrid = null, deco_man: BombDecoMan = null, is_rpg_mode: bool = false) -> void:
	if p_map != null:
		map_grid = p_map
	owner_slot = s32(int(desc.get("owner_slot", owner_slot)))
	power = s32(int(desc.get("power", power)))
	sub_power_48 = s32(int(desc.get("sub_power", sub_power_48)))
	grid_row = s32(int(desc.get("row", grid_row)))
	grid_col = s32(int(desc.get("col", grid_col)))
	bomb_type = u8(int(desc.get("bomb_type", bomb_type)))
	deco_id = s32(int(desc.get("deco_id", deco_id)))
	sub_id_78 = s32(int(desc.get("exp_deco_id", desc.get("sub_id_78", sub_id_78))))
	bomb_flags = u8(int(desc.get("flags", bomb_flags)))
	fuse_state_42 = s32(int(desc.get("fuse", fuse_state_42)))
	kick_dir = s32(int(desc.get("dir", kick_dir)))
	spawn_time_lo = u32(int(desc.get("time_lo", spawn_time_lo)))
	spawn_time_hi = u32(int(desc.get("time_hi", spawn_time_hi)))
	aux_67 = s32(int(desc.get("aux_67", desc.get("owner_uid", aux_67))))
	param_82 = s32(int(desc.get("param_82", param_82)))
	param_85 = s32(int(desc.get("param_85", param_85)))
	param_88 = s32(int(desc.get("param_88", param_88)))
	param_91 = s32(int(desc.get("param_91", param_91)))

	set_pos(s32(TILE_SIZE * grid_col), s32(TILE_SIZE * grid_row + TILE_BOTTOM_OFFSET))
	if desc.has("state"):
		set_state(s32(int(desc.get("state", 0))))
	set_valid(true)
	settled_on_grid = bool(desc.get("settled", int(desc.get("this_51", 1)) != 0))
	sync_last_update_pos()
	sensor_trigger.suppress_flag = GameplayEnums.ESensorSuppressFlag.SENSOR_ACTIVE
	sensor_registered = owner_slot != -17
	var tpl: String = resolve_bomb_template(deco_man, is_rpg_mode)
	bind_template(tpl, -1, _template_states)


func _wrap_grid_coords(c: int, r: int) -> Vector2i:
	if map_grid == null or map_grid.cols <= 0 or map_grid.rows <= 0:
		return Vector2i(c, r)
	var wc: int = c
	var wr: int = r
	while wc < 0:
		wc += map_grid.cols
	while wc >= map_grid.cols:
		wc -= map_grid.cols
	while wr < 0:
		wr += map_grid.rows
	while wr >= map_grid.rows:
		wr -= map_grid.rows
	return Vector2i(wc, wr)


# @orig_method: 0x0058F9A6 CGOBomb::CanLandAtCell (ca_part1.c:331573..331586)
func can_land_at_cell(col: int, row: int, dir: int) -> bool:
	if map_grid == null:
		return true
	if not map_grid.is_in_bounds(col, row):
		return false
	if map_grid.is_solid_blocked(col, row) or map_grid.is_box_blocked(col, row):
		return false
	if _passable_cell_cb.is_valid() and not bool(_passable_cell_cb.call(col, row, dir)):
		return false
	var prev_state: int = slide_state
	var prev_dir: int = throw_dir
	slide_state = SLIDE_THROW_NORMAL
	throw_dir = clampi(dir, 0, 3)
	var blocked: bool = _bomb_at_cell_cb.is_valid() and bool(_bomb_at_cell_cb.call(col, row, self))
	slide_state = prev_state
	throw_dir = prev_dir
	return not blocked


# @orig_method: 0x0059187C CGOBomb::CalcThrowTarget (ca_part1.c:333032..333192)
func calc_throw_target(
	dir: int,
	can_land_cb: Callable = Callable(),
	is_high_wall_cb: Callable = Callable()
) -> Dictionary:
	var dir_idx: int = clampi(dir, 0, 3)
	var delta: Vector2i = BOMB_DIR_DELTAS[dir_idx]
	var start_col: int = grid_col
	var start_row: int = grid_row
	var c: int = start_col
	var r: int = start_row
	var extra_ms: int = 300
	var high_cb: Callable = is_high_wall_cb if is_high_wall_cb.is_valid() else _high_wall_cb
	var steps: int = 0
	while steps < 6:
		var wrapped: Vector2i = _wrap_grid_coords(c + delta.x, r + delta.y)
		c = wrapped.x
		r = wrapped.y
		extra_ms += 75
		if high_cb.is_valid() and bool(high_cb.call(c, r)):
			break
		steps += 1
	if steps < 6:
		extra_ms += 360
		var w2: Vector2i = _wrap_grid_coords(c + 3 * delta.x, r + 3 * delta.y)
		c = w2.x
		r = w2.y
	extra_ms += 360
	var w3: Vector2i = _wrap_grid_coords(c + 3 * delta.x, r + 3 * delta.y)
	c = w3.x
	r = w3.y
	var loop_mark_c: int = c
	var loop_mark_r: int = r
	var wrapped_once: bool = false
	var guard: int = 0
	var max_guard: int = maxi((map_grid.cols + map_grid.rows) * 4, 64) if map_grid != null else 64
	while guard < max_guard:
		guard += 1
		var wn: Vector2i = _wrap_grid_coords(c + delta.x, r + delta.y)
		c = wn.x
		r = wn.y
		extra_ms += 120
		var ok: bool = bool(can_land_cb.call(c, r, dir_idx, self)) if can_land_cb.is_valid() else can_land_at_cell(c, r, dir_idx)
		if ok:
			break
		if wrapped_once:
			if c == start_col and r == start_row:
				break
		elif c == loop_mark_c and r == loop_mark_r:
			wrapped_once = true
	extra_ms += 200
	return {
		"col": c,
		"row": r,
		"extra_ms": extra_ms,
		"hit_high_wall": steps < 6,
	}


# @orig_method: 0x00591E1D CGOBomb::CalcSharkSpitTarget (ca_part1.c:333377..333423)
func calc_shark_spit_target(
	dir: int,
	occupied_cells: Dictionary,
	can_land_cb: Callable = Callable()
) -> Dictionary:
	if map_grid == null:
		return {"ok": false}
	var dir_idx: int = clampi(dir, 0, 3)
	var delta: Vector2i = BOMB_DIR_DELTAS[dir_idx]
	var dist: int = 10
	while dist > 0:
		var tc: int = grid_col + dist * delta.x
		var tr: int = grid_row + dist * delta.y
		if map_grid.is_in_bounds(tc, tr):
			var ok: bool = bool(can_land_cb.call(tc, tr, dir_idx, self)) if can_land_cb.is_valid() else can_land_at_cell(tc, tr, dir_idx)
			if ok and not occupied_cells.has(Vector2i(tc, tr)):
				return {
					"ok": true,
					"col": tc,
					"row": tr,
					"flight_ms": 150 * (dist + 2),
					"dist": dist,
				}
		dist -= 1
	return {"ok": false}


# @orig_method: 0x005903C2 CGOBomb::StartKickSlide (ca_part1.c:332061..332076)
func start_kick_slide(dir: int, dest_col: int = -1, dest_row: int = -1, slide_flag: int = 1, chain_eligible: bool = false) -> void:
	kick_flag = s32(slide_flag)
	kick_dir = clampi(dir, 0, 3)
	slide_state = SLIDE_KICK
	settled_on_grid = chain_eligible # sub_6E9AF9 & packet handler pass a5 = 0
	slide_blocked = false
	sensor_trigger.suppress_flag = GameplayEnums.ESensorSuppressFlag.SENSOR_SUPPRESSED_2
	if dest_col >= 0 and dest_row >= 0:
		grid_col = s32(dest_col)
		grid_row = s32(dest_row)
		return
	# Fallback trace when caller didn't precompute sub_72EE99 destination (e.g. direct unit tests).
	var delta: Vector2i = BOMB_DIR_DELTAS[kick_dir]
	var cur_c: int = grid_col
	var cur_r: int = grid_row
	var best_c: int = cur_c
	var best_r: int = cur_r
	var max_steps: int = (map_grid.cols + map_grid.rows) if map_grid != null else 32
	for _step in range(max_steps):
		var nc: int = cur_c + delta.x
		var nr: int = cur_r + delta.y
		var blocked: bool = false
		if map_grid != null and not map_grid.is_in_bounds(nc, nr):
			blocked = true
		elif _bomb_at_cell_cb.is_valid():
			grid_col = s32(cur_c)
			grid_row = s32(cur_r)
			blocked = bool(_bomb_at_cell_cb.call(nc, nr, self))
		elif map_grid != null:
			blocked = map_grid.is_blocked(nc, nr, true)
		if blocked:
			break
		cur_c = nc
		cur_r = nr
		best_c = nc
		best_r = nr
		if map_grid != null and map_grid.has_cell_pin_dir(nc, nr, -1):
			break
	grid_col = s32(best_c)
	grid_row = s32(best_r)


# @orig_method: 0x00590450 CGOBomb::StartThrow (ca_part1.c:332079..332109)
func start_throw(dir: int, far: bool = false, p_col: int = -1, p_row: int = -1, has_dest: bool = false) -> void:
	throw_dir = clampi(dir, 0, 3)
	slide_state = SLIDE_THROW_FAR if far else SLIDE_THROW_NORMAL
	settled_on_grid = false # sub_590450 resets this + 51 = 0
	throw_phase = 0
	throw_ticks = 0
	throw_bounce_count = 0
	throw_x = pos_x
	throw_y = pos_y
	throw_z_offset = 0
	last_z_bias = draw_z_bias
	sensor_trigger.suppress_flag = GameplayEnums.ESensorSuppressFlag.SENSOR_SUPPRESSED_1
	if has_dest and p_col >= 0 and p_row >= 0:
		grid_col = s32(p_col)
		grid_row = s32(p_row)
		throw_has_dest = true
		return
	if p_col >= 0:
		grid_col = s32(p_col)
	if p_row >= 0:
		grid_row = s32(p_row)
	if not far and map_grid != null:
		var tgt: Dictionary = calc_throw_target(throw_dir)
		grid_col = s32(int(tgt.get("col", grid_col)))
		grid_row = s32(int(tgt.get("row", grid_row)))
		throw_has_dest = true
	else:
		throw_has_dest = (p_col >= 0 and p_row >= 0)


# @orig_method: 0x00590533 CGOBomb::SnapToGrid (ca_part1.c:332112..332130)
func snap_to_grid(col: int, row: int) -> void:
	grid_col = s32(col)
	grid_row = s32(row)
	set_pos(s32(TILE_SIZE * grid_col), s32(TILE_SIZE * grid_row + TILE_BOTTOM_OFFSET))
	slide_state = SLIDE_LANDED
	settled_on_grid = true # sub_6E9994 (a3 == 1) -> sub_591209
	is_thrown_arc = 0
	throw_phase = 0
	throw_ticks = 0
	throw_bounce_count = 0
	throw_has_dest = false
	throw_z_offset = 0
	set_draw_z_bias(0)
	sensor_trigger.suppress_flag = GameplayEnums.ESensorSuppressFlag.SENSOR_ACTIVE
	sensor_registered = owner_slot != -17


func _apply_throw_bounds(is_far: bool) -> void:
	if map_grid == null:
		return
	var map_w: int = TILE_SIZE * map_grid.cols
	var map_h: int = TILE_SIZE * map_grid.rows
	if map_w > 0:
		if throw_x < 0:
			throw_x = 0 if is_far else s32(throw_x + map_w)
			if _wrap_x_cb.is_valid():
				_wrap_x_cb.call(throw_x)
		elif throw_x >= map_w:
			throw_x = s32(map_w) if is_far else s32(throw_x - map_w)
			if _wrap_x_cb.is_valid():
				_wrap_x_cb.call(throw_x)
	if map_h > 0:
		if throw_y < 0:
			throw_y = 0 if is_far else s32(throw_y + map_h)
			if _wrap_y_cb.is_valid():
				_wrap_y_cb.call(throw_y)
		elif throw_y >= map_h:
			throw_y = s32(map_h) if is_far else s32(throw_y - map_h)
			if _wrap_y_cb.is_valid():
				_wrap_y_cb.call(throw_y)


# @orig_method: 0x0059164B CGOBomb::CheckLandingCollision
func check_landing_collision() -> bool:
	var cur_c: int = int(floor(float(throw_x + 20) / float(TILE_SIZE)))
	var cur_r: int = int(floor(float(throw_y - 19) / float(TILE_SIZE)))
	return not can_land_at_cell(cur_c, cur_r, throw_dir)


# @orig_method: 0x005905C1 / 0x00590A6C CGOBomb::UpdateThrowArcNormal / UpdateThrowArcFar
# (ca_part1.c:332139..332585)
func _step_throw_arc(is_far: bool) -> void:
	var dir_idx: int = clampi(throw_dir, 0, 3)
	var delta: Vector2i = BOMB_DIR_DELTAS[dir_idx]

	throw_ticks = s32(throw_ticks + 1)
	if throw_phase == 0:
		if throw_ticks >= 3:
			if is_far and throw_has_dest:
				var cur_c0: int = int(throw_x / TILE_SIZE)
				var cur_r0: int = int(throw_y / TILE_SIZE)
				if absi(cur_c0 - grid_col) + absi(cur_r0 - grid_row) < 2:
					throw_phase = 4
				else:
					throw_phase = 1
			else:
				throw_phase = 1
			throw_ticks = 0
	elif throw_phase == 1:
		var limit1: int = 9 if is_far else 14
		if throw_ticks > limit1:
			throw_phase = 3
			throw_ticks = 0
	elif throw_phase == 2:
		if throw_ticks > 11:
			throw_phase = 3
			throw_ticks = 0
	elif throw_phase == 3:
		if throw_ticks > 11:
			throw_phase = 4
			throw_ticks = 0
	elif throw_phase == 4:
		if throw_ticks > 3:
			throw_ticks = 0
			throw_bounce_count = s32(throw_bounce_count + 1)

	if throw_phase == 0:
		return

	var spd: int = 0
	if throw_phase == 1:
		var spd_tbl: Array[int] = THROW_P1_SPD_FAR if is_far else THROW_P1_SPD_NORMAL
		var z_tbl: Array[int] = THROW_P1_Z_FAR if is_far else THROW_P1_Z_NORMAL
		var idx1: int = clampi(throw_ticks, 0, spd_tbl.size() - 1)
		spd = spd_tbl[idx1]
		throw_z_offset = z_tbl[idx1]
	elif throw_phase == 2:
		var idx2: int = clampi(throw_ticks, 0, THROW_P2_SPD.size() - 1)
		spd = THROW_P2_SPD[idx2]
		throw_z_offset = THROW_P2_Z[idx2]
	elif throw_phase == 3:
		var idx3: int = clampi(throw_ticks, 0, THROW_P3_SPD.size() - 1)
		spd = THROW_P3_SPD[idx3]
		throw_z_offset = THROW_P3_Z[idx3]
	elif throw_phase == 4:
		var idx4: int = clampi(throw_ticks, 0, THROW_P4_SPD.size() - 1)
		spd = THROW_P4_SPD[idx4]
		throw_z_offset = THROW_P4_Z[idx4]

	throw_x = s32(throw_x + delta.x * spd)
	throw_y = s32(throw_y + delta.y * spd)
	_apply_throw_bounds(is_far)
	set_pos(throw_x, throw_y)

	var aligned: bool = ((throw_y - TILE_BOTTOM_OFFSET) % TILE_SIZE == 0) and (throw_x % TILE_SIZE == 0)
	var cur_c: int = int(throw_x / TILE_SIZE)
	var cur_r: int = int(throw_y / TILE_SIZE)

	# @c_ref: ca_part1.c:332521..332535 (sub_590A6C) — Shark/Far throw drops to phase 4 once within < 2 tiles of target.
	if is_far and throw_has_dest and throw_phase >= 1 and throw_phase <= 3 and aligned:
		if absi(cur_c - grid_col) + absi(cur_r - grid_row) < 2:
			throw_phase = 4
			throw_ticks = 0

	# @c_ref: ca_part1.c:332295..332307 & 332536..332548 — land on exact target cell when phase == 4 and aligned.
	if throw_phase == 4 and aligned:
		if throw_has_dest:
			if cur_c == grid_col and cur_r == grid_row:
				snap_to_grid(cur_c, cur_r)
				return
		else:
			if not check_landing_collision() or throw_bounce_count >= MAX_THROW_BOUNCES:
				snap_to_grid(cur_c, cur_r)
				return

	# @c_ref: ca_part1.c:332310..332336 & 332551..332578 — phase 1 hits tall obstacle (sub_729B30) -> enter phase 2.
	if throw_phase == 1 and _high_wall_cb.is_valid() and map_grid != null and map_grid.is_in_bounds(cur_c, cur_r):
		if bool(_high_wall_cb.call(cur_c, cur_r)):
			throw_x = s32(TILE_SIZE * cur_c)
			throw_y = s32(TILE_SIZE * cur_r + TILE_BOTTOM_OFFSET)
			set_pos(throw_x, throw_y)
			throw_phase = 2
			throw_ticks = 0


# @orig_method: 0x005905C1 CGOBomb::UpdateThrowArcNormal
func update_throw_arc_normal() -> void:
	_step_throw_arc(false)


# @orig_method: 0x00590A6C CGOBomb::UpdateThrowArcFar
func update_throw_arc_far() -> void:
	_step_throw_arc(true)


# @orig_method: 0x005913AF CGOBomb::UpdateSlide (ca_part1.c:332845..332964)
func update_slide() -> void:
	if slide_state != SLIDE_KICK:
		return
	var target_x: int = TILE_SIZE * grid_col
	var target_y: int = TILE_SIZE * grid_row + TILE_BOTTOM_OFFSET
	if pos_x != target_x or pos_y != target_y:
		var step_x: int = calc_slide_step(pos_x, target_x)
		var step_y: int = calc_slide_step(pos_y, target_y)
		var nx: int = pos_x
		var ny: int = pos_y
		if nx < target_x:
			nx = mini(target_x, nx + step_x)
		elif nx > target_x:
			nx = maxi(target_x, nx - step_x)
		if ny < target_y:
			ny = mini(target_y, ny + step_y)
		elif ny > target_y:
			ny = maxi(target_y, ny - step_y)
		# @c_ref: 0x005913AF (sub_5913AF) — check center pin along bomb center path and redirect target to pin tile center.
		if map_grid != null:
			var old_c: int = floori(float(pos_x + 20) / float(TILE_SIZE))
			var old_r: int = floori(float(pos_y - 19) / float(TILE_SIZE))
			var new_c: int = floori(float(nx + 20) / float(TILE_SIZE))
			var new_r: int = floori(float(ny - 19) / float(TILE_SIZE))
			if new_c != old_c:
				var dc: int = 1 if new_c > old_c else -1
				var cc: int = old_c + dc
				while true:
					if map_grid.has_cell_pin_dir(cc, old_r, -1):
						grid_col = s32(cc)
						target_x = TILE_SIZE * grid_col
						nx = mini(target_x, nx) if dc > 0 else maxi(target_x, nx)
						break
					if cc == new_c:
						break
					cc += dc
			if new_r != old_r:
				var dr: int = 1 if new_r > old_r else -1
				var rr: int = old_r + dr
				while true:
					if map_grid.has_cell_pin_dir(new_c, rr, -1):
						grid_row = s32(rr)
						target_y = TILE_SIZE * grid_row + TILE_BOTTOM_OFFSET
						ny = mini(target_y, ny) if dr > 0 else maxi(target_y, ny)
						break
					if rr == new_r:
						break
					rr += dr
		set_pos(nx, ny)

	if pos_x == target_x and pos_y == target_y:
		var dir_idx: int = clampi(kick_dir, 0, 3)
		slide_blocked = true
		snap_to_grid(grid_col, grid_row)
		if map_grid != null and map_grid.has_cell_pin_dir(grid_col, grid_row, -1):
			detonation_pending = true
			return
		# @c_ref: ca_part1.c:332949..332960 (sub_7299A8(dest_row + dy, dest_col + dx, kick_dir))
		var delta: Vector2i = BOMB_DIR_DELTAS[dir_idx]
		var next_col: int = grid_col + delta.x
		var next_row: int = grid_row + delta.y
		if map_grid != null and map_grid.is_in_bounds(next_col, next_row) and map_grid.has_cell_pin_dir(next_col, next_row, dir_idx):
			detonation_pending = true


# @orig_method: 0x00591263 CGOBomb::Tick
func step_anim() -> int:
	var res: int = super.step_anim()
	if is_thrown_arc != 0:
		var v2: int = (throw_step - 15) * (throw_step - 15)
		var target_x: int = TILE_SIZE * grid_col
		var target_y: int = TILE_SIZE * grid_row + TILE_BOTTOM_OFFSET
		var x: int = target_x + int(v2 * (throw_start_x - target_x) / 225)
		var y: int = target_y + int(v2 * (throw_start_y - target_y) / 225)
		set_pos(x, y)
		if throw_step == 15:
			is_thrown_arc = 0
			throw_step = 0
			set_pos(target_x, target_y)
			set_draw_z_bias(0)
		else:
			throw_step = s32(throw_step + 1)
		return res

	if slide_state == SLIDE_THROW_NORMAL:
		update_throw_arc_normal()
	elif slide_state == SLIDE_THROW_FAR:
		update_throw_arc_far()
	elif slide_state == SLIDE_KICK:
		update_slide()
	return res
