# @orig_class: CMapScriptSprinkler
# @c_ref: game_screen_matrix.md (CMapScriptSprinkler — PangLand15: 53 bombs from (284,178) at ms=2000)
# @status: done
class_name MapScriptSprinkler
extends MapScript

var sprinkler_origin: Vector2i = Vector2i(284, 178)
var trigger_ms: int = 2000
var bomb_count: int = 53
var triggered: bool = false


# @c_ref: CMapScriptSprinkler::CMapScriptSprinkler
func _init() -> void:
	super._init("sprinklerscript")
	sprinkler_origin = Vector2i(284, 178)
	trigger_ms = 2000
	bomb_count = 53
	triggered = false


func step(delta_ms: int) -> void:
	super.step(delta_ms)
	if not triggered and elapsed_ms >= trigger_ms:
		triggered = true
