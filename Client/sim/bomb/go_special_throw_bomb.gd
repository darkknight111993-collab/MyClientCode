# @orig_class: CGOSpecialThrowBomb
# @status: done
class_name GOSpecialThrowBomb
extends GOGameBomb

const LINEAR_STEP_PX: int = 15

var spline_points: Array[Vector2] = []
var spline_built: bool = false
var spline_count: int = 15
var spline_dir: int = -1
var spline_span: int = 0
var spline_ref_x: int = 0
var spline_ref_y: int = 0
var origin_x: int = 0
var origin_y: int = 0
var render_hide_ticks: int = 0
var target_px_x: int = 0
var target_px_y: int = 0
var special_throw_dir: int = -1
var throw_mode: int = 0

# @c_ref: sub_57E51F / sub_57DDF1 .rdata doubles decoded from IDA (0xC300B0, 0xC14050, 0xC121B0, 0xC300A8)
const SPLINE_SPAN_T: float = 0.125
const SPLINE_SPAN_SCALE: float = 3.0
const SPLINE_MIDPOINT_LIFT: float = 10.0
const SPLINE_REMAP_BIAS: float = 20.0
var spline_builder_cb: Callable = Callable()
var spline_remap_cb: Callable = Callable()


# @orig_method: 0x005BE66C CGOSpecialThrowBomb::CGOSpecialThrowBomb
func _init() -> void:
	super._init()
	spline_points.clear()
	spline_built = false
	spline_count = 15
	spline_dir = -1
	spline_span = 0
	spline_ref_x = 0
	spline_ref_y = 0
	origin_x = 0
	origin_y = 0
	render_hide_ticks = 0
	target_px_x = 0
	target_px_y = 0
	special_throw_dir = -1
	throw_mode = 0


# @orig_method: 0x005BE721 CGOSpecialThrowBomb::SpawnInit
func spawn_init(desc: Dictionary, p_map: TileGrid = null, deco_man: BombDecoMan = null, is_rpg_mode: bool = false) -> void:
	super.spawn_init(desc, p_map, deco_man, is_rpg_mode)
	spline_points.clear()
	spline_built = false
	spline_dir = -1
	spline_span = 0
	spline_ref_x = 0
	spline_ref_y = 0
	special_throw_dir = -1
	if bomb_type == 15:
		throw_mode = 0
		render_hide_ticks = 10
	else:
		throw_mode = 1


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
func start_kick_slide(dir: int, dest_col: int = -1, dest_row: int = -1, _slide_flag: int = 1, _chain_eligible: bool = false) -> void:
	var tc: int = dest_col if dest_col >= 0 else grid_col
	var tr: int = dest_row if dest_row >= 0 else grid_row
	start_throw(dir, false, tc, tr, false)


# @orig_method: 0x005BE87E CGOSpecialThrowBomb::StartThrow
func start_throw(dir: int, far: bool = false, p_col: int = -1, p_row: int = -1, has_dest: bool = false) -> void:
	var dest_col: int = p_col if p_col >= 0 else grid_col
	var dest_row: int = p_row if p_row >= 0 else grid_row
	special_throw_dir = compute_throw_dir(grid_row, grid_col, dest_row, dest_col)
	# @c_ref: ca_part1.c:370147..370158 (sub_5BE87E) — initialize marching cursor this[163..164] from ORIGIN cell (grid_col, grid_row) before super.start_throw updates grid_col/grid_row to dest.
	var origin_cell_px: Vector2i = grid_to_pixel(grid_col, grid_row)
	target_px_x = origin_cell_px.x
	target_px_y = origin_cell_px.y
	if special_throw_dir == -1:
		target_px_y = s32(target_px_y - TILE_SIZE)
		special_throw_dir = DIR_DOWN

	# @c_ref: ca_part1.c:370159..370174 (sub_5BE87E -> sub_5BE775 / sub_5BE703 / sub_5BE545)
	if throw_mode == 1:
		if bomb_type == 16:
			origin_x = origin_cell_px.x
			origin_y = s32(origin_cell_px.y - TILE_SIZE)
		else:
			origin_x = pos_x
			origin_y = s32(pos_y - TILE_SIZE)
	elif bomb_type == 15:
		origin_x = origin_cell_px.x
		origin_y = origin_cell_px.y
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
	if not is_thrown():
		return false
	var dest_px: Vector2i = grid_to_pixel(grid_col, grid_row)
	match special_throw_dir:
		DIR_LEFT:
			return target_px_x <= dest_px.x
		DIR_UP:
			return target_px_y <= dest_px.y
		DIR_RIGHT:
			return target_px_x >= dest_px.x
		DIR_DOWN, -1:
			return target_px_y >= dest_px.y
		_:
			return false


# @orig_method: 0x0057D833 (piecewise polyline sample on spline_points)
func _sample_spline_points(sample_pt: Vector2i) -> Vector2i:
	if spline_dir == -1 or spline_points.is_empty():
		return sample_pt
	var n: int = spline_points.size()
	var idx: int = -1
	for i: int in range(n):
		var v10: float = 0.0
		var v11: float = 0.0
		if spline_dir == DIR_RIGHT:
			v10 = float(sample_pt.x)
			v11 = spline_points[i].x
		elif spline_dir == DIR_LEFT:
			v10 = spline_points[i].x
			v11 = float(sample_pt.x)
		elif spline_dir == DIR_UP:
			v10 = spline_points[i].y
			v11 = float(sample_pt.y)
		elif spline_dir == DIR_DOWN:
			v10 = float(sample_pt.y)
			v11 = spline_points[i].y
		else:
			continue
		if v11 >= v10:
			idx = i
			break
	if idx == 0:
		return Vector2i(int(spline_points[0].x), int(spline_points[0].y))
	if idx == -1 or idx == n - 1:
		var last_idx: int = n - 1
		return Vector2i(int(spline_points[last_idx].x), int(spline_points[last_idx].y))
	var prev_pt: Vector2 = spline_points[idx - 1]
	var cur_pt: Vector2 = spline_points[idx]
	var denom: float = 0.0
	var numer: float = 0.0
	if spline_dir == DIR_LEFT or spline_dir == DIR_RIGHT:
		denom = cur_pt.x - prev_pt.x
		numer = float(sample_pt.x) - prev_pt.x
	elif spline_dir == DIR_UP or spline_dir == DIR_DOWN:
		denom = cur_pt.y - prev_pt.y
		numer = float(sample_pt.y) - prev_pt.y
	var t: float = (numer / denom) if denom != 0.0 else 0.0
	return Vector2i(
		int((cur_pt.x - prev_pt.x) * t + prev_pt.x),
		int((cur_pt.y - prev_pt.y) * t + prev_pt.y)
	)


# @orig_method: 0x005BE96F CGOSpecialThrowBomb::EvalSplineOrOrigin
func eval_spline_or_origin() -> Dictionary:
	if special_throw_dir < 0 or special_throw_dir > 3:
		return {"ok": false, "x": -1, "y": -1}
	var goal_px: Vector2i = grid_to_pixel(grid_col, grid_row)
	if spline_built:
		var sample_pt := Vector2i(target_px_x, target_px_y)
		if spline_remap_cb.is_valid():
			sample_pt = spline_remap_cb.call(sample_pt, spline_dir, spline_span, Vector2i(spline_ref_x, spline_ref_y))
		elif spline_span != 0 and not spline_points.is_empty():
			# @c_ref: sub_57DDF1 with dbl_C300A8 = 20.0
			var p0: Vector2 = spline_points[0]
			var p1: Vector2 = spline_points[spline_points.size() - 1]
			if spline_dir == DIR_RIGHT:
				var u: float = float(sample_pt.x - spline_ref_x) / float(spline_span)
				var rx: int = int(round(u * ((p1.x - p0.x) + SPLINE_REMAP_BIAS) + p0.x))
				sample_pt = Vector2i(mini(rx, int(round(p1.x))), 0)
			elif spline_dir == DIR_LEFT:
				var u: float = float(spline_ref_x - sample_pt.x) / float(spline_span)
				var rx: int = int(round(p0.x - ((p0.x - p1.x) + SPLINE_REMAP_BIAS) * u))
				sample_pt = Vector2i(maxi(rx, int(round(p1.x))), 0)
			elif spline_dir == DIR_DOWN:
				var u: float = float(sample_pt.y - spline_ref_y) / float(spline_span)
				var ry: int = int(round(u * ((p1.y - p0.y) + SPLINE_REMAP_BIAS) + p0.y))
				sample_pt = Vector2i(0, mini(ry, int(round(p1.y))))
			elif spline_dir == DIR_UP:
				var u: float = float(spline_ref_y - sample_pt.y) / float(spline_span)
				var ry: int = int(round(p0.y - u * ((p0.y - p1.y) + SPLINE_REMAP_BIAS)))
				sample_pt = Vector2i(0, maxi(ry, int(round(p1.y))))
		var sampled: Vector2i = _sample_spline_points(sample_pt)
		return {"ok": true, "x": sampled.x, "y": sampled.y}
	# @c_ref: ca_part1.c:370216..370233 (sub_5BE96F -> sub_57E51F)
	spline_dir = special_throw_dir
	spline_span = absi(target_px_x - goal_px.x) if (special_throw_dir == DIR_LEFT or special_throw_dir == DIR_RIGHT) else absi(target_px_y - goal_px.y)
	spline_ref_x = target_px_x
	spline_ref_y = target_px_y
	if spline_builder_cb.is_valid():
		var built: Variant = spline_builder_cb.call(Vector2i(origin_x, origin_y), goal_px, special_throw_dir, spline_span, spline_count)
		if built is Array:
			spline_points.clear()
			for pt: Variant in (built as Array):
				if pt is Vector2:
					spline_points.append(pt as Vector2)
	else:
		# @c_ref: sub_57E51F + sub_A0929E (D3DXVec2CatmullRom)
		var p_start := Vector2(origin_x, origin_y)
		var p_end := Vector2(goal_px.x, goal_px.y)
		var delta: Vector2 = p_end - p_start
		var mid := Vector2(
			p_start.x + (delta.x * SPLINE_SPAN_T) * SPLINE_SPAN_SCALE,
			p_start.y + (delta.y * SPLINE_SPAN_T) * SPLINE_SPAN_SCALE - SPLINE_MIDPOINT_LIFT
		)
		spline_points.resize(spline_count)
		var half: int = int(spline_count / 2)
		if half > 0:
			var inv_half: float = float(half)
			for i in range(half):
				var s: float = float(i) / inv_half
				spline_points[i] = GOSnowBomb._catmull_rom_vec2(p_start, p_start, mid, p_end, s)
				spline_points[half + i] = GOSnowBomb._catmull_rom_vec2(p_start, mid, p_end, p_end, s)
		if spline_count > 0:
			spline_points[spline_count - 1] = p_end
	spline_built = true
	return {"ok": true, "x": origin_x, "y": origin_y}


# @orig_method: 0x005BEB00 CGOSpecialThrowBomb::UpdateThrowArcFar
func update_throw_arc_far() -> void:
	throw_ticks = s32(throw_ticks + 1)
	throw_phase = 1
	if throw_ticks > 4:
		step_target_15px()
	var ok: bool = true
	var next_x: int = target_px_x
	var next_y: int = origin_y
	if throw_mode == 1:
		var eval_res: Dictionary = eval_spline_or_origin()
		ok = bool(eval_res.get("ok", false))
		next_x = int(eval_res.get("x", next_x))
		next_y = int(eval_res.get("y", next_y))
	if ok:
		set_pos(next_x, next_y)
	if has_reached_target():
		snap_to_grid(grid_col, grid_row)


# @orig_method: 0x005BE5CA CGOSpecialThrowBomb::Render
func can_draw(tile_allows_bomb: bool = true) -> bool:
	if not is_thrown() or render_hide_ticks > 0:
		return false
	return super.can_draw(tile_allows_bomb)


# @orig_method: 0x005BE5F1 CGOSpecialThrowBomb::RenderShadow
func can_draw_shadow(tile_has_shadow_suppression: bool = false) -> bool:
	if not is_thrown() or render_hide_ticks > 0:
		return false
	return super.can_draw_shadow(tile_has_shadow_suppression)


# @orig_method: 0x005BE59C CGOSpecialThrowBomb::Tick
func step_anim() -> int:
	var res: int = super.step_anim()
	if render_hide_ticks > 0:
		render_hide_ticks = s32(render_hide_ticks - 1)
	return res
