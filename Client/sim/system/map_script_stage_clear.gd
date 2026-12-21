# @orig_class: CMapScriptStageClear
# @c_ref: game_screen_matrix.md (CMapScriptStageClear)
# @status: done
class_name MapScriptStageClear
extends MapScript

var stage_index: int = 0


func _init() -> void:
	super._init("stageclearscript")
	stage_index = 0
