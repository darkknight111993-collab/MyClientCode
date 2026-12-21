# @orig_class: CSuperFighterComponent2
# @c_ref: game_screen_matrix.md (CSuperFighterComponent2)
# @status: done
class_name SuperFighterComponent2
extends GameComponent

var resource_loader: SuperFighter2ResourceLoader = null


func _init() -> void:
	super._init(3, "CSuperFighterComponent2")
	resource_loader = SuperFighter2ResourceLoader.new()
