# @orig_class: CMiniMapUI
# @status: done
class_name MiniMapUI
extends RefCounted

# @c_ref: game_screen_matrix.md (real minimap sprite paths)
const SPRITE_BG_DEFAULT: String = "fx/Game/Minimap_backGround"
const SPRITE_POINT: String = "fx/Game/Minimap_Point"
const SPRITE_BG_ANTARCTIC: String = "fx/Antarctic/MiniMap_Antarctic_BG"

var grid_cols: int = 15
var grid_rows: int = 13
var view_width: int = 150
var view_height: int = 130
var origin_x: int = 630
var origin_y: int = 16
var bg_sprite_path: String = SPRITE_BG_DEFAULT
var point_sprite_path: String = SPRITE_POINT


# @orig_method: 0x007DD1F6 CMiniMapUI::CMiniMapUI
func _init() -> void:
	grid_cols = 15
	grid_rows = 13
	view_width = 150
	view_height = 130
	origin_x = 630
	origin_y = 16


# @orig_method: 0x007DD309 CMiniMapUI::Setup
func setup(p_cols: int, p_rows: int, p_w: int = 150, p_h: int = 130) -> void:
	grid_cols = maxi(p_cols, 1)
	grid_rows = maxi(p_rows, 1)
	view_width = maxi(p_w, 16)
	view_height = maxi(p_h, 16)


func cell_to_minimap(cell: Vector2i) -> Vector2i:
	var px: int = origin_x + int((float(cell.x) + 0.5) / float(grid_cols) * float(view_width))
	var py: int = origin_y + int((float(cell.y) + 0.5) / float(grid_rows) * float(view_height))
	return Vector2i(px, py)
