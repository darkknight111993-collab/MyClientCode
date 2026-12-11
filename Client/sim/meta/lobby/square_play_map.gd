# @orig_class: CSquarePlayMap
# @status: done
class_name SquarePlayMap
extends RefCounted

var map_title: String = "Crazy Square"
var grid: TileGrid = null
var script_def: MapScriptSquare = null
var objects: Array[GOSquareObject] = []


# @orig_method: 0x0087B966 CSquarePlayMap::CSquarePlayMap
func _init(cols: int = 20, rows: int = 15) -> void:
	map_title = "Crazy Square"
	grid = TileGrid.new(cols, rows)
	script_def = MapScriptSquare.new("SquareDefault")
	objects = []


func add_object(obj: GOSquareObject, col: int, row: int) -> void:
	if obj == null:
		return
	var anchor: Vector2i = TileGrid.grid_to_pixel_anchor(col, row)
	obj.set_pos(anchor.x, anchor.y)
	objects.append(obj)


func find_interactable_near(px: int, py: int) -> GOSquareObject:
	for obj: GOSquareObject in objects:
		if obj.is_valid and obj.is_in_interact_range(px, py):
			return obj
	return null
