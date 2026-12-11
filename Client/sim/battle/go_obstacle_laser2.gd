# @orig_class: CGOObstacleLaser2
# @status: done
class_name GOObstacleLaser2
extends GOObstacleLaser


# @orig_method: 0x005BFD7A CGOObstacleLaser2::CGOObstacleLaser2
func _init() -> void:
	super._init()
	beam_dir = GOBomberBase.DIR_DOWN
	bind_template("Obstacle/Laser2", -1, [])
