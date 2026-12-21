# @orig_class: CRPGStageMap
# @c_ref: game_screen_matrix.md (CRPGStageMap)
# @status: done
class_name RPGStageMap
extends PlayMap

var portal_tiles: Array[Dictionary] = []
var dungeon_stage_index: int = 0


# @c_ref: CRPGStageMap::CRPGStageMap
func _init(p_cols: int = 15, p_rows: int = 13) -> void:
	super._init(p_cols, p_rows)
	portal_tiles = []
	dungeon_stage_index = 0


func add_portal(tile: Vector2i, target_stage: int) -> void:
	portal_tiles.append({"tile": tile, "target_stage": target_stage})
