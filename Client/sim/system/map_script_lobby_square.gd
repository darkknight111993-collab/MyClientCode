# @orig_class: CMapScriptLobbySquare
# @c_ref: game_screen_matrix.md (CMapScriptLobbySquare)
# @status: done
class_name MapScriptLobbySquare
extends MapScript

var active_zone_id: int = 0


func _init() -> void:
	super._init("lobbysquarescript")
	active_zone_id = 0
