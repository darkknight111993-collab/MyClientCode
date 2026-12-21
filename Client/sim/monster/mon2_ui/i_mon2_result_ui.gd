# @orig_class: IMon2ResultUI
# @c_ref: game_screen_matrix.md (IMon2ResultUI interface for 13 Mon2*ComponentUI)
# @status: done
class_name IMon2ResultUI
extends RefCounted

var component_key: String = ""
var visible: bool = true
var numeric_value: int = 0


func _init(p_key: String = "") -> void:
	component_key = p_key
	visible = true
	numeric_value = 0


func update_from_result(result_data: Dictionary) -> void:
	numeric_value = int(result_data.get(component_key, 0))
