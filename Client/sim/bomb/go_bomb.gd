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
	stage = null
	map_grid = null
	grid_row = 0
	grid_col = 0
	kick_dir = 0
	slide_state = SLIDE_IDLE
	throw_phase = 0
	throw_ticks = 0
	throw_x = 0
	throw_y = 0
	throw_z_offset = 0
	throw_dir = 0
	last_z_bias = 0
	sensor_registered = false
	detonation_pending = false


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


func set_cell_callbacks(on_bomb_at: Callable = Callable(), on_passable: Callable = Callable()) -> void:
	_bomb_at_cell_cb = on_bomb_at
	_passable_cell_cb = on_passable


# @orig_method: 0x0059107C CGOBomb::GetGridRow
func get_grid_row() -> int:
	return grid_row


# @orig_method: 0x00591087 CGOBomb::GetGridCol
func get_grid_col() -> int:
	return grid_col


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


# @orig_method: 0x00591BD0 CGOBomb::IsSlidingOrThrown
func is_sliding_or_thrown() -> bool:
	return (slide_state != SLIDE_IDLE and slide_state != SLIDE_LANDED) or is_thrown_arc != 0


# @orig_method: 0x00591BEE CGOBomb::GetRenderLayerType
func get_render_layer_type() -> int:
	return RENDER_LAYER_MOVING if is_sliding_or_thrown() else RENDER_LAYER_NORMAL


# @orig_method: 0x00591C41 CGOBomb::CanDraw
func can_draw(tile_allows_bomb: bool = true) -> bool:
	if not is_valid:
		return false
	if is_sliding_or_thrown():
		return slide_state == SLIDE_KICK or throw_phase != 0 or is_thrown_arc != 0
	return tile_allows_bomb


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
func can_draw_shadow(tile_has_shadow_suppression: bool = false) -> bool:
	return is_valid and can_draw() and not tile_has_shadow_suppression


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
	throw_z_offset = 0
	last_z_bias = 0
	set_draw_z_bias(0)
	sensor_trigger.suppress_flag = GameplayEnums.ESensorSuppressFlag.SENSOR_ACTIVE
	sensor_registered = false
	detonation_pending = false
	set_valid(false)


# @orig_method: 0x00592463 CGOBomb::ResolveBombTemplate
func resolve_bomb_template(deco_man: BombDecoMan = null) -> String:
	if bomb_type == 9:
		return "Bomb/RPGMonBomb01"
	if bomb_type == 16:
		return "Bomb/SprinklerBomb"
	if (bomb_flags & FLAG_REMOTE) != 0:
		return "Bomb/RemoteBomb"
	if deco_id > 0:
		if deco_man == null or deco_man.check_bomb_deco_table(deco_id):
			return BombDecoMan.format_bomb_deco_path(deco_id)
	return "Bomb/BasicBomb"


# @orig_method: 0x00592609 CGOBomb::SpawnInit
func spawn_init(desc: Dictionary, p_map: TileGrid = null, deco_man: BombDecoMan = null) -> void:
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
	param_82 = s32(int(desc.get("param_82", param_82)))
	param_85 = s32(int(desc.get("param_85", param_85)))
	param_88 = s32(int(desc.get("param_88", param_88)))
	param_91 = s32(int(desc.get("param_91", param_91)))

	set_pos(s32(TILE_SIZE * grid_col), s32(TILE_SIZE * grid_row + TILE_BOTTOM_OFFSET))
	set_valid(true)
	sync_last_update_pos()
	sensor_trigger.suppress_flag = GameplayEnums.ESensorSuppressFlag.SENSOR_ACTIVE
	sensor_registered = owner_slot != -17
	var tpl: String = resolve_bomb_template(deco_man)
	bind_template(tpl, -1, _template_states)


# @orig_method: 0x005903C2 CGOBomb::StartKickSlide
func start_kick_slide(dir: int) -> void:
	kick_flag = 1
	kick_dir = s32(dir)
	slide_state = SLIDE_KICK
	slide_blocked = false
	sensor_trigger.suppress_flag = GameplayEnums.ESensorSuppressFlag.SENSOR_SUPPRESSED_2


# @orig_method: 0x00590450 CGOBomb::StartThrow
func start_throw(dir: int, far: bool = false, p_col: int = -1, p_row: int = -1) -> void:
	if p_col >= 0:
		grid_col = s32(p_col)
	if p_row >= 0:
		grid_row = s32(p_row)
	throw_dir = s32(dir)
	slide_state = SLIDE_THROW_FAR if far else SLIDE_THROW_NORMAL
	throw_phase = 0
	throw_ticks = 0
	throw_x = pos_x
	throw_y = pos_y
	throw_z_offset = 0
	last_z_bias = draw_z_bias
	sensor_trigger.suppress_flag = GameplayEnums.ESensorSuppressFlag.SENSOR_SUPPRESSED_1


# @orig_method: 0x00590533 CGOBomb::SnapToGrid
func snap_to_grid(col: int, row: int) -> void:
	grid_col = s32(col)
	grid_row = s32(row)
	set_pos(s32(TILE_SIZE * grid_col), s32(TILE_SIZE * grid_row + TILE_BOTTOM_OFFSET))
	slide_state = SLIDE_LANDED
	throw_phase = 0
	throw_ticks = 0
	throw_z_offset = 0
	set_draw_z_bias(0)
	sensor_trigger.suppress_flag = GameplayEnums.ESensorSuppressFlag.SENSOR_ACTIVE
	sensor_registered = owner_slot != -17


func _apply_throw_wrap_and_grid() -> void:
	if map_grid != null:
		var map_w: int = TILE_SIZE * map_grid.cols
		var map_h: int = TILE_SIZE * map_grid.rows
		if map_w > 0:
			if throw_x < 0:
				throw_x = s32(throw_x + map_w)
				if _wrap_x_cb.is_valid():
					_wrap_x_cb.call(throw_x)
			elif throw_x >= map_w:
				throw_x = s32(throw_x - map_w)
				if _wrap_x_cb.is_valid():
					_wrap_x_cb.call(throw_x)
		if map_h > 0:
			if throw_y < 0:
				throw_y = s32(throw_y + map_h)
				if _wrap_y_cb.is_valid():
					_wrap_y_cb.call(throw_y)
			elif throw_y >= map_h:
				throw_y = s32(throw_y - map_h)
				if _wrap_y_cb.is_valid():
					_wrap_y_cb.call(throw_y)
	grid_col = s32(int((throw_x + 20) / TILE_SIZE))
	grid_row = s32(int((throw_y - 19) / TILE_SIZE))


# @orig_method: 0x0059164B CGOBomb::CheckLandingCollision
func check_landing_collision() -> bool:
	if map_grid == null:
		return false
	if not map_grid.is_in_bounds(grid_col, grid_row):
		return true
	if map_grid.is_static_blocked(grid_col, grid_row) or map_grid.is_box_blocked(grid_col, grid_row):
		return true
	if _bomb_at_cell_cb.is_valid() and bool(_bomb_at_cell_cb.call(grid_col, grid_row, self)):
		return true
	return false


func _step_throw_arc(is_far: bool) -> void:
	var dir_idx: int = clampi(throw_dir, 0, 3)
	var delta: Vector2i = BOMB_DIR_DELTAS[dir_idx]

	if throw_phase == 0:
		throw_ticks = s32(throw_ticks + 1)
		if throw_ticks >= 3:
			throw_phase = 1
			throw_ticks = 0
		return

	if throw_phase == 1:
		var spd_tbl: Array[int] = THROW_P1_SPD_FAR if is_far else THROW_P1_SPD_NORMAL
		var z_tbl: Array[int] = THROW_P1_Z_FAR if is_far else THROW_P1_Z_NORMAL
		var idx: int = mini(throw_ticks, spd_tbl.size() - 1)
		var spd: int = spd_tbl[idx]
		throw_z_offset = z_tbl[idx]
		throw_x = s32(throw_x + delta.x * spd)
		throw_y = s32(throw_y + delta.y * spd)
		_apply_throw_wrap_and_grid()
		set_pos(throw_x, throw_y)
		var on_passable: bool = (_passable_cell_cb.is_valid() and bool(_passable_cell_cb.call(grid_col, grid_row))) or (map_grid != null and map_grid.is_passable_tile(grid_col, grid_row))
		if on_passable:
			set_pos(s32(TILE_SIZE * grid_col), s32(TILE_SIZE * grid_row + TILE_BOTTOM_OFFSET))
			last_update_y = s32(throw_y - 30)
			throw_phase = 2
			throw_ticks = 0
			return
		throw_ticks = s32(throw_ticks + 1)
		var limit: int = 9 if is_far else 14
		if throw_ticks > limit:
			if check_landing_collision():
				throw_phase = 3
			else:
				snap_to_grid(grid_col, grid_row)
			throw_ticks = 0
		return

	if throw_phase == 2:
		var idx2: int = mini(throw_ticks, THROW_P2_SPD.size() - 1)
		throw_z_offset = THROW_P2_Z[idx2]
		throw_x = s32(throw_x + delta.x * THROW_P2_SPD[idx2])
		throw_y = s32(throw_y + delta.y * THROW_P2_SPD[idx2])
		_apply_throw_wrap_and_grid()
		set_pos(throw_x, throw_y)
		throw_ticks = s32(throw_ticks + 1)
		if throw_ticks > 11:
			throw_phase = 3
			throw_ticks = 0
		return

	if throw_phase == 3:
		var idx3: int = mini(throw_ticks, THROW_P3_SPD.size() - 1)
		throw_z_offset = THROW_P3_Z[idx3]
		throw_x = s32(throw_x + delta.x * THROW_P3_SPD[idx3])
		throw_y = s32(throw_y + delta.y * THROW_P3_SPD[idx3])
		_apply_throw_wrap_and_grid()
		set_pos(throw_x, throw_y)
		throw_ticks = s32(throw_ticks + 1)
		if throw_ticks > 11:
			throw_phase = 4
			throw_ticks = 0
		return

	if throw_phase == 4:
		var idx4: int = mini(throw_ticks, THROW_P4_SPD.size() - 1)
		throw_z_offset = THROW_P4_Z[idx4]
		throw_x = s32(throw_x + delta.x * THROW_P4_SPD[idx4])
		throw_y = s32(throw_y + delta.y * THROW_P4_SPD[idx4])
		_apply_throw_wrap_and_grid()
		set_pos(throw_x, throw_y)
		throw_ticks = s32(throw_ticks + 1)
		if throw_ticks > 3:
			snap_to_grid(grid_col, grid_row)


# @orig_method: 0x005905C1 CGOBomb::UpdateThrowArcNormal
func update_throw_arc_normal() -> void:
	_step_throw_arc(false)


# @orig_method: 0x00590A6C CGOBomb::UpdateThrowArcFar
func update_throw_arc_far() -> void:
	_step_throw_arc(true)


# @orig_method: 0x005913AF CGOBomb::UpdateSlide
func update_slide() -> void:
	if slide_state != SLIDE_KICK:
		return
	var target_x: int = TILE_SIZE * grid_col
	var target_y: int = TILE_SIZE * grid_row + TILE_BOTTOM_OFFSET
	var step_px: int = 8
	var nx: int = pos_x
	var ny: int = pos_y
	if nx < target_x:
		nx = mini(target_x, nx + step_px)
	elif nx > target_x:
		nx = maxi(target_x, nx - step_px)
	if ny < target_y:
		ny = mini(target_y, ny + step_px)
	elif ny > target_y:
		ny = maxi(target_y, ny - step_px)
	set_pos(nx, ny)
	if nx == target_x and ny == target_y:
		var dir_idx: int = clampi(kick_dir, 0, 3)
		var delta: Vector2i = BOMB_DIR_DELTAS[dir_idx]
		var next_col: int = grid_col + delta.x
		var next_row: int = grid_row + delta.y
		var blocked: bool = false
		if map_grid != null:
			blocked = map_grid.is_blocked(next_col, next_row, true)
		if not blocked and _bomb_at_cell_cb.is_valid():
			blocked = bool(_bomb_at_cell_cb.call(next_col, next_row, self))
		if blocked:
			slide_blocked = true
			snap_to_grid(grid_col, grid_row)
		else:
			slide_blocked = false
			grid_col = s32(next_col)
			grid_row = s32(next_row)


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
