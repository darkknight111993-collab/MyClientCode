# @orig_class: CGOSnowBomb
# @status: done
class_name GOSnowBomb
extends GOGameBomb

const SPLINE_POINT_COUNT: int = 15
const SPLINE_MIDPOINT_LIFT: float = 10.0  # dbl_C121B0
const SPLINE_SPAN_T: float = 0.125        # dbl_C300B0
const SPLINE_SPAN_SCALE: float = 3.0      # dbl_C14050
const SPLINE_SPAN_FACTOR: float = 0.375   # 0.125 * 3.0

static var _f32_buf: PackedFloat32Array = PackedFloat32Array([0.0])

var spline_points: Array[Vector2] = []
var spline_dir: int = -1
var spline_count: int = SPLINE_POINT_COUNT
var snow_cur_x: int = 0
var snow_cur_y: int = 0
var snow_draw_x: int = 0
var snow_draw_y: int = 0
var snow_shadow_x: float = 0.0
var snow_shadow_y: float = 0.0
var snow_last_x: int = 0
var snow_last_y: int = 0
var tex_ex1: String = "Bomb/SnowBallEx1"
var tex_ex2: String = "Bomb/SnowBallEx2"
var is_friendly_team: bool = false
var snow_origin_x: int = 0
var snow_origin_y: int = 0


static func f32(v: float) -> float:
	_f32_buf[0] = v
	return _f32_buf[0]


# @orig_method: 0x005BD6AF CGOSnowBomb::CGOSnowBomb
func _init() -> void:
	super._init()
	spline_points.clear()
	spline_dir = -1
	spline_count = SPLINE_POINT_COUNT
	snow_cur_x = 0
	snow_cur_y = 0
	snow_draw_x = 0
	snow_draw_y = 0
	snow_shadow_x = 0.0
	snow_shadow_y = 0.0
	snow_last_x = 0
	snow_last_y = 0
	tex_ex1 = "Bomb/SnowBallEx1"
	tex_ex2 = "Bomb/SnowBallEx2"
	is_friendly_team = false
	snow_origin_x = 0
	snow_origin_y = 0


# @orig_method: 0x005BD91C CGOSnowBomb::Render
func get_active_snow_texture() -> String:
	return tex_ex2 if bomb_type == 10 else tex_ex1


# @orig_method: 0x005BD828 CGOSnowBomb::UpdateFriendlyTeam
func update_friendly_team(owner_team: int, local_team: int) -> bool:
	is_friendly_team = (owner_team != 0 and owner_team == local_team)
	return is_friendly_team


# @orig_method: 0x005BD3C7 CGOSnowBomb::InterpolateSnowPos
func interpolate_snow_pos(elapsed_ms: int) -> Vector2i:
	return Vector2i(
		_interp_axis(snow_cur_x, snow_last_x, elapsed_ms),
		_interp_axis(snow_cur_y, snow_last_y, elapsed_ms)
	)


# @orig_method: 0x0057E51F CGOSnowBomb::BuildSnowSpline (with D3DXVec2CatmullRom thunk sub_A0929E)
static func _catmull_rom_vec2(p0: Vector2, p1: Vector2, p2: Vector2, p3: Vector2, s: float) -> Vector2:
	var s2: float = s * s
	var s3: float = s2 * s
	return 0.5 * (
		(2.0 * p1)
		+ (-p0 + p2) * s
		+ (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * s2
		+ (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * s3
	)


func build_snow_spline(p_start: Vector2, p_end: Vector2, p_dir: int = -1) -> void:
	spline_dir = p_dir
	spline_points.resize(spline_count)
	var delta: Vector2 = p_end - p_start
	var mid := Vector2(
		f32(p_start.x + (delta.x * SPLINE_SPAN_T) * SPLINE_SPAN_SCALE),
		f32(p_start.y + (delta.y * SPLINE_SPAN_T) * SPLINE_SPAN_SCALE - SPLINE_MIDPOINT_LIFT)
	)
	var half: int = int(spline_count / 2)
	if half > 0:
		var inv_half: float = float(half)
		for i in range(half):
			var s: float = float(i) / inv_half
			var first: Vector2 = _catmull_rom_vec2(p_start, p_start, mid, p_end, s)
			var second: Vector2 = _catmull_rom_vec2(p_start, mid, p_end, p_end, s)
			spline_points[i] = Vector2(f32(first.x), f32(first.y))
			spline_points[half + i] = Vector2(f32(second.x), f32(second.y))
	if spline_count > 0:
		spline_points[spline_count - 1] = Vector2(f32(p_end.x), f32(p_end.y))
	snow_shadow_x = f32(p_start.x)
	snow_shadow_y = f32(p_start.y)
	snow_origin_x = int(p_start.x)
	snow_origin_y = int(p_start.y)


# @orig_method: 0x005BDA2A CGOSnowBomb::StepSnowSpline
func step_snow_spline(step_idx: int) -> void:
	if spline_points.is_empty():
		return
	var idx: int = clampi(step_idx, 0, spline_points.size() - 1)
	snow_last_x = snow_cur_x
	snow_last_y = snow_cur_y
	var pt: Vector2 = spline_points[idx]
	snow_cur_x = int(pt.x)
	snow_cur_y = int(pt.y)
	snow_draw_x = snow_cur_x
	snow_draw_y = snow_cur_y


# @orig_method: 0x005BDBA3 CGOSnowBomb::SnapToGrid
func snap_to_grid(col: int, row: int) -> void:
	grid_col = s32(col)
	grid_row = s32(row)
	set_pos(s32(TILE_SIZE * grid_col), s32(TILE_SIZE * grid_row))
	slide_state = SLIDE_LANDED
	slide_blocked = true
	throw_phase = 0
	throw_ticks = 0
	throw_z_offset = 0
	set_draw_z_bias(0)
	sensor_trigger.suppress_flag = GameplayEnums.ESensorSuppressFlag.SENSOR_ACTIVE
	sensor_registered = owner_slot != -17


# @orig_method: 0x005BDC1D CGOSnowBomb::DrawSnowballOverlay
func get_snow_overlay_offset() -> Vector2i:
	if spline_dir == 1:
		return Vector2i(s32(snow_origin_x - 5), s32(snow_origin_y + 5))
	return Vector2i(s32(snow_draw_x - 5), pos_y)
