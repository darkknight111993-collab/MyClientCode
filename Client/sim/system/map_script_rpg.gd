# @orig_class: CMapScriptRPG
# @c_ref: game_screen_matrix.md (CMapScriptRPG)
# @status: done
class_name MapScriptRPG
extends MapScript

var wave_index: int = 0


func _init() -> void:
	super._init("rpgscript")
	wave_index = 0
