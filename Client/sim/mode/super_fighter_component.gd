# @orig_class: CSuperFighterComponent
# @c_ref: game_screen_matrix.md (CSuperFighterComponent)
# @status: done
class_name SuperFighterComponent
extends GameComponent

var resource_loader: SuperFighterResourceLoader = null


func _init() -> void:
	super._init(2, "CSuperFighterComponent")
	resource_loader = SuperFighterResourceLoader.new()
