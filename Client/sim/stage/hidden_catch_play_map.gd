# @orig_class: CHiddenCatchPlayMap
# @c_ref: game_screen_matrix.md (CHiddenCatchPlayMap)
# @status: done
class_name HiddenCatchPlayMap
extends PlayMap

var hidden_spots: Array[Vector2i] = []


# @c_ref: CHiddenCatchPlayMap::CHiddenCatchPlayMap
func _init(p_cols: int = 15, p_rows: int = 13) -> void:
	super._init(p_cols, p_rows)
	hidden_spots = []


func register_hidden_spot(tile: Vector2i) -> void:
	if not hidden_spots.has(tile):
		hidden_spots.append(tile)
