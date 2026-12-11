# @orig_class: CGOObstacleLaser1
# @status: done
class_name GOObstacleLaser1
extends GOObstacleLaser


# @orig_method: 0x005BFD47 CGOObstacleLaser1::CGOObstacleLaser1
func _init() -> void:
	super._init()
	beam_dir = GOBomberBase.DIR_RIGHT
	bind_template("Obstacle/Laser1", -1, [])
