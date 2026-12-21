# @orig_class: CMon2ResultComponentUI
# @c_ref: game_screen_matrix.md (CMon2ResultComponentUI)
# @status: done
class_name Mon2ResultComponentUI
extends IMon2ResultUI

var cleared: bool = false


func _init() -> void:
	super._init("result")
	cleared = false


func update_from_result(result_data: Dictionary) -> void:
	super.update_from_result(result_data)
	cleared = bool(result_data.get("cleared", false))
