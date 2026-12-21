# @orig_class: CSnowBearComponent
# @c_ref: game_screen_matrix.md (CSnowBearComponent with ComponentAddOnRevival)
# @status: done
class_name SnowBearComponent
extends GameComponent

var revival_addon: ComponentAddOnRevival = null


func _init() -> void:
	super._init(5, "CSnowBearComponent")
	revival_addon = ComponentAddOnRevival.configure_for_mode("snowbear")
	add_addon(revival_addon)
