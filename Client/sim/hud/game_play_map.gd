# @orig_class: CGamePlayMap
# @c_ref: ca_part1.c:614159-614175 (code_0305.c: sub_6F55A5 ctor, sub_6F55E4 dtor), 614515-614533 (sub_6F5D0F tick +48)
# @status: partial
class_name GamePlayMap
extends PlayMap

# Local-server snapshot helpers (TODO_VERIFY: not members of native CGamePlayMap::sub_6F55A5).
var bgm_path: String = ""
var total_boxes_initial: int = 0
var remaining_boxes: int = 0
var spawns: Array[Vector2i] = []


# @orig_method: 0x006F55A5 CGamePlayMap::CGamePlayMap
# @c_ref: ca_part1.c:614159-614166 (sub_6F55A5 -> CPlayMap::sub_734272)
func _init(p_cols: int = 15, p_rows: int = 13) -> void:
	super._init(p_cols, p_rows)
	map_name = ""
	tile_size = TileGrid.TILE_SIZE
	bgm_path = ""
	total_boxes_initial = 0
	remaining_boxes = 0
	spawns = []


# @orig_method: 0x006F55E4 CGamePlayMap::~CGamePlayMap
# @c_ref: ca_part1.c:614169-614175 (sub_6F55E4 -> CPlayMap::~CPlayMap sub_734A9E)
func dispose() -> void:
	spawns.clear()
	map_scripts.clear()
	for layer: Dictionary in grids:
		layer.clear()


# @orig_method: 0x006F5D0F CGamePlayMap::Step
# @c_ref: ca_part1.c:614515-614533 (sub_6F5D0F -> sub_7330C3, sub_6E15A6/sub_6E1802/sub_6F5CD1, sub_8864DB)
# TODO_VERIFY: full native render-queue flush (sub_7330C3) and context callback dispatch (sub_722071 / sub_8864DB).
func step_map(render_cb: Callable = Callable()) -> void:
	step_tiles(GameObject.TICK_MS)
	if render_cb.is_valid():
		render_cb.call(self)


# TODO_VERIFY: local TileGrid snapshot helper (NOT native dtor 0x006F55E4).
func bind_tile_grid(p_name: String, grid: TileGrid, p_bgm: String = "") -> void:
	map_name = p_name
	bgm_path = p_bgm
	if grid == null:
		return
	cols = grid.cols
	rows = grid.rows
	spawns = grid.spawns.duplicate()
	total_boxes_initial = _count_boxes(grid)
	remaining_boxes = total_boxes_initial


func refresh_box_count(grid: TileGrid) -> int:
	if grid == null:
		return remaining_boxes
	remaining_boxes = _count_boxes(grid)
	return remaining_boxes


func get_pixel_size() -> Vector2i:
	return Vector2i(get_pixel_width(), get_pixel_height())


static func _count_boxes(grid: TileGrid) -> int:
	var count: int = 0
	for r in range(grid.rows):
		for c in range(grid.cols):
			if grid.is_box_blocked(c, r):
				count += 1
	return count
