# @orig_class: CPlayMap
# @c_ref: game_screen_matrix.md (CPlayMap: 13 grids 101x101, Y-sorted alpha/2, camera 200px margin + 2P clamp, XML StartingPoint)
# @status: done
class_name PlayMap
extends StageMap

const MAX_GRID_DIM: int = 101
const GRID_LAYER_COUNT: int = 13
const VIEWPORT_WIDTH: int = 600
const VIEWPORT_HEIGHT: int = 520
const CAMERA_SCROLL_MARGIN_PX: int = 200
const UNKNOWN_CALLER_SUB_72BD92: String = "game_unknown_01"
const UNKNOWN_VTABLE_620: String = "game_unknown_06"
const UNKNOWN_SUB_7298E9: String = "game_unknown_09"

# 13 logical 101x101 tile/entity grid layers (sparse keyed by y*101+x for memory efficiency)
var grids: Array[Dictionary] = []
var starting_points: Array[Vector2i] = []
var camera_pos: Vector2i = Vector2i.ZERO


# @c_ref: CPlayMap::CPlayMap
func _init(p_cols: int = 15, p_rows: int = 13) -> void:
	super._init(p_cols, p_rows)
	grids = []
	for _i in range(GRID_LAYER_COUNT):
		grids.append({})
	starting_points = []
	camera_pos = Vector2i.ZERO


# @c_ref: CPlayMap::SetGridCell (13 grids of 101x101)
func set_grid_cell(layer_idx: int, tx: int, ty: int, value: Variant) -> bool:
	if layer_idx < 0 or layer_idx >= GRID_LAYER_COUNT:
		return false
	if tx < 0 or tx >= MAX_GRID_DIM or ty < 0 or ty >= MAX_GRID_DIM:
		return false
	grids[layer_idx][ty * MAX_GRID_DIM + tx] = value
	return true


func get_grid_cell(layer_idx: int, tx: int, ty: int, default_val: Variant = null) -> Variant:
	if layer_idx < 0 or layer_idx >= GRID_LAYER_COUNT:
		return default_val
	if tx < 0 or tx >= MAX_GRID_DIM or ty < 0 or ty >= MAX_GRID_DIM:
		return default_val
	return grids[layer_idx].get(ty * MAX_GRID_DIM + tx, default_val)


# @c_ref: CPlayMap::LoadStartingPoints (XML StartingPoint parser)
func set_starting_points(points: Array[Vector2i]) -> void:
	starting_points = points.duplicate()


# @c_ref: CPlayMap::UpdateCamera (large map camera scroll margin 200px + 2P clamp)
func update_camera_for_players(p1_pos: Vector2i, p2_pos: Vector2i = Vector2i(-1, -1)) -> Vector2i:
	var max_cam_x: int = maxi(0, get_pixel_width() - VIEWPORT_WIDTH)
	var max_cam_y: int = maxi(0, get_pixel_height() - VIEWPORT_HEIGHT)
	var focus: Vector2i = p1_pos
	if p2_pos.x >= 0 and p2_pos.y >= 0:
		focus = Vector2i((p1_pos.x + p2_pos.x) / 2, (p1_pos.y + p2_pos.y) / 2)
	var cam_x: int = camera_pos.x
	var cam_y: int = camera_pos.y
	if focus.x < cam_x + CAMERA_SCROLL_MARGIN_PX:
		cam_x = focus.x - CAMERA_SCROLL_MARGIN_PX
	elif focus.x > cam_x + VIEWPORT_WIDTH - CAMERA_SCROLL_MARGIN_PX:
		cam_x = focus.x - (VIEWPORT_WIDTH - CAMERA_SCROLL_MARGIN_PX)
	if focus.y < cam_y + CAMERA_SCROLL_MARGIN_PX:
		cam_y = focus.y - CAMERA_SCROLL_MARGIN_PX
	elif focus.y > cam_y + VIEWPORT_HEIGHT - CAMERA_SCROLL_MARGIN_PX:
		cam_y = focus.y - (VIEWPORT_HEIGHT - CAMERA_SCROLL_MARGIN_PX)
	camera_pos = Vector2i(clampi(cam_x, 0, max_cam_x), clampi(cam_y, 0, max_cam_y))
	return camera_pos


# @c_ref: CPlayMap::ComputeOccludedAlpha (Y-sorted tall tile translucency alpha/2)
static func compute_occluded_alpha(base_alpha: int, is_occluding_player: bool) -> int:
	return int(base_alpha / 2) if is_occluding_player else base_alpha
