# @orig_class: CGOSnowBomb
# @status: done
class_name GOSnowBomb
extends GOGameBomb

const SPLINE_POINT_COUNT: int = 15
const SPLINE_MIDPOINT_LIFT: float = 10.0
const SPLINE_SPAN_FACTOR: float = 0.375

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


# @orig_method: 0x0057E51F CGOSnowBomb::BuildSnowSpline
func build_snow_spline(p_start: Vector2, p_end: Vector2, p_dir: int = -1) -> void:
	spline_dir = p_dir
	spline_points.clear()
	var mid := Vector2(
		(p_start.x + p_end.x) * 0.5,
		(p_start.y + p_end.y) * 0.5 - SPLINE_MIDPOINT_LIFT
	)
	for i in range(spline_count):
		var t: float = float(i) / float(maxi(1, spline_count - 1))
		var pt: Vector2
		if t < 0.5:
			var u: float = t * 2.0
			pt = p_start.lerp(mid, u)
		else:
			var u: float = (t - 0.5) * 2.0
			pt = mid.lerp(p_end, u)
		var arc_lift: float = sin(t * PI) * SPLINE_MIDPOINT_LIFT
		spline_points.append(Vector2(f32(pt.x), f32(pt.y - arc_lift)))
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
	return Vector2i(-5, 5 if spline_dir == -1 else pos_y)
