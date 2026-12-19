# @orig_class: CGOSpecialThrowBomb
# @status: done
class_name GOSpecialThrowBomb
extends GOGameBomb

const LINEAR_STEP_PX: int = 15

var spline_points: Array[Vector2] = []
var spline_dir: int = -1
var origin_x: int = 0
var origin_y: int = 0
var render_hide_ticks: int = 0
var target_px_x: int = 0
var target_px_y: int = 0
var special_throw_dir: int = -1
var throw_mode: int = 0


# @orig_method: 0x005BE66C CGOSpecialThrowBomb::CGOSpecialThrowBomb
func _init() -> void:
	super._init()
	spline_points.clear()
	spline_dir = -1
	origin_x = 0
	origin_y = 0
	render_hide_ticks = 0
	target_px_x = 0
	target_px_y = 0
	special_throw_dir = -1
	throw_mode = 0


# @orig_method: 0x005BE721 CGOSpecialThrowBomb::SpawnInit
func spawn_init(desc: Dictionary, p_map: TileGrid = null, deco_man: BombDecoMan = null) -> void:
	super.spawn_init(desc, p_map, deco_man)
	spline_points.clear()
	spline_dir = -1
	special_throw_dir = -1
	if bomb_type == 15:
		throw_mode = 0
		render_hide_ticks = 10
	else:
		throw_mode = 1
		render_hide_ticks = 0


# @orig_method: 0x005BE81A CGOSpecialThrowBomb::ComputeThrowDir
static func compute_throw_dir(from_row: int, from_col: int, to_row: int, to_col: int) -> int:
	if from_row != to_row:
		return (2 if from_row < to_row else 0) + 1
	if from_col != to_col:
		return DIR_LEFT if from_col >= to_col else DIR_RIGHT
	return -1


# @orig_method: 0x005BE703 CGOSpecialThrowBomb::GridToPixel
static func grid_to_pixel(col: int, row: int) -> Vector2i:
	return Vector2i(TILE_SIZE * col, TILE_SIZE * row + TILE_BOTTOM_OFFSET)


# @orig_method: 0x005BE52B CGOSpecialThrowBomb::StartKickSlide
func start_kick_slide(dir: int, dest_col: int = -1, dest_row: int = -1, _slide_flag: int = 1) -> void:
	var tc: int = dest_col if dest_col >= 0 else grid_col
	var tr: int = dest_row if dest_row >= 0 else grid_row
	start_throw(dir, false, tc, tr, dest_col >= 0 and dest_row >= 0)


# @orig_method: 0x005BE87E CGOSpecialThrowBomb::StartThrow
func start_throw(dir: int, far: bool = false, p_col: int = -1, p_row: int = -1, has_dest: bool = false) -> void:
	var dest_col: int = p_col if p_col >= 0 else grid_col
	var dest_row: int = p_row if p_row >= 0 else grid_row
	special_throw_dir = compute_throw_dir(grid_row, grid_col, dest_row, dest_col)
	var dest_px: Vector2i = grid_to_pixel(dest_col, dest_row)
	target_px_x = dest_px.x
	target_px_y = dest_px.y
	if special_throw_dir == -1:
		target_px_y = s32(target_px_y - TILE_SIZE)
		special_throw_dir = DIR_DOWN

	if throw_mode == 1:
		origin_x = pos_x
		origin_y = s32(pos_y - TILE_SIZE)
	elif bomb_type == 15:
		origin_x = dest_px.x
		origin_y = dest_px.y
	else:
		origin_x = pos_x
		origin_y = s32(pos_y - 5)

	var effective_dir: int = special_throw_dir if dir < 0 else dir
	super.start_throw(effective_dir, far, dest_col, dest_row, has_dest or (p_col >= 0 and p_row >= 0))


# @orig_method: 0x005BE618 CGOSpecialThrowBomb::StepTarget15Px
func step_target_15px() -> void:
	match special_throw_dir:
		DIR_LEFT:
			target_px_x = s32(target_px_x - LINEAR_STEP_PX)
		DIR_UP:
			target_px_y = s32(target_px_y - LINEAR_STEP_PX)
		DIR_RIGHT:
			target_px_x = s32(target_px_x + LINEAR_STEP_PX)
		_:
			target_px_y = s32(target_px_y + LINEAR_STEP_PX)


# @orig_method: 0x005BEA72 CGOSpecialThrowBomb::HasReachedTarget
func has_reached_target() -> bool:
	var dest_px: Vector2i = grid_to_pixel(grid_col, grid_row)
	match special_throw_dir:
		DIR_LEFT:
			return target_px_x <= dest_px.x
		DIR_UP:
			return target_px_y <= dest_px.y
		DIR_RIGHT:
			return target_px_x >= dest_px.x
		_:
			return target_px_y >= dest_px.y


# @orig_method: 0x005BE96F CGOSpecialThrowBomb::EvalSplineOrOrigin
func eval_spline_or_origin() -> Vector2i:
	if throw_mode == 1 and not spline_points.is_empty():
		var idx: int = clampi(throw_ticks, 0, spline_points.size() - 1)
		var pt: Vector2 = spline_points[idx]
		return Vector2i(int(pt.x), int(pt.y))
	return Vector2i(target_px_x, origin_y)


# @orig_method: 0x005BEB00 CGOSpecialThrowBomb::UpdateThrowArcFar
func update_throw_arc_far() -> void:
	throw_ticks = s32(throw_ticks + 1)
	throw_phase = 1
	if throw_ticks > 4:
		step_target_15px()
	var pt: Vector2i = eval_spline_or_origin()
	set_pos(pt.x, pt.y)
	if has_reached_target():
		snap_to_grid(grid_col, grid_row)


# @orig_method: 0x005BE5CA CGOSpecialThrowBomb::Render
func can_draw(tile_allows_bomb: bool = true) -> bool:
	if not super.can_draw(tile_allows_bomb):
		return false
	if is_sliding_or_thrown() and render_hide_ticks > 0:
		return false
	return true


# @orig_method: 0x005BE5F1 CGOSpecialThrowBomb::RenderShadow
func can_draw_shadow(tile_has_shadow_suppression: bool = false) -> bool:
	if not super.can_draw_shadow(tile_has_shadow_suppression):
		return false
	if is_sliding_or_thrown() and render_hide_ticks > 0:
		return false
	return true


# @orig_method: 0x005BE59C CGOSpecialThrowBomb::Tick
func step_anim() -> int:
	if render_hide_ticks > 0:
		render_hide_ticks = s32(render_hide_ticks - 1)
	return super.step_anim()
