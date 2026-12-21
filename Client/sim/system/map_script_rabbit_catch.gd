# @orig_class: CMapScriptRabbitCatch
# @c_ref: game_screen_matrix.md (CMapScriptRabbitCatch)
# @status: done
class_name MapScriptRabbitCatch
extends MapScript

var rabbit_spawn_interval_ms: int = 4000


func _init() -> void:
	super._init("rabbitcatchscript")
	rabbit_spawn_interval_ms = 4000
