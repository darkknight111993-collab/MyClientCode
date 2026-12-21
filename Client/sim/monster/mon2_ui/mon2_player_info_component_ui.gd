# @orig_class: CMon2PlayerInfoComponentUI
# @c_ref: game_screen_matrix.md (CMon2PlayerInfoComponentUI)
# @status: done
class_name Mon2PlayerInfoComponentUI
extends IMon2ResultUI

var player_name: String = ""


func _init() -> void:
	super._init("player_info")
	player_name = ""


func update_from_result(result_data: Dictionary) -> void:
	super.update_from_result(result_data)
	player_name = str(result_data.get("player_name", ""))
