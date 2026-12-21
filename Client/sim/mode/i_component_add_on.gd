# @orig_class: IComponentAddOn
# @c_ref: game_screen_matrix.md (IComponentAddOn)
# @status: done
class_name IComponentAddOn
extends RefCounted

var addon_name: String = "IComponentAddOn"
var enabled: bool = true


func _init(p_name: String = "IComponentAddOn") -> void:
	addon_name = p_name
	enabled = true


func step_addon(_delta_ms: int) -> void:
	pass
