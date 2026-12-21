# @orig_class: CStageClearComponent
# @c_ref: game_screen_matrix.md (CStageClearComponent with ComponentAddOnRevival)
# @status: done
class_name StageClearComponent
extends GameComponent

var revival_addon: ComponentAddOnRevival = null
var stage_no: int = 1


func _init() -> void:
	super._init(9, "CStageClearComponent")
	revival_addon = ComponentAddOnRevival.configure_for_mode("stageclear")
	add_addon(revival_addon)
	stage_no = 1
