# @orig_class: CStageClearGolemGuide
# @c_ref: game_screen_matrix.md (CStageClearGolemGuide)
# @status: done
class_name StageClearGolemGuide
extends RefCounted

var target_tile: Vector2i = Vector2i.ZERO
var visible: bool = false


func show_guide(p_tile: Vector2i) -> void:
	target_tile = p_tile
	visible = true


func hide_guide() -> void:
	visible = false
