# @orig_class: CRPGComponent
# @c_ref: game_screen_matrix.md (CRPGComponent with ComponentAddOnRevival)
# @status: done
class_name RPGComponent
extends GameComponent

var revival_addon: ComponentAddOnRevival = null
var dungeon_level: int = 1


func _init() -> void:
	super._init(8, "CRPGComponent")
	revival_addon = ComponentAddOnRevival.configure_for_mode("rpg")
	add_addon(revival_addon)
	dungeon_level = 1
