# @orig_class: CMapScriptWriggle
# @c_ref: game_screen_matrix.md (CMapScriptWriggle)
# @status: done
class_name MapScriptWriggle
extends MapScript

var wriggle_spawn_count: int = 0


func _init() -> void:
	super._init("wrigglescript")
	wriggle_spawn_count = 0
