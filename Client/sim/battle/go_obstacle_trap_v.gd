# @orig_class: CGOObstacleTrapV
# @status: done
class_name GOObstacleTrapV
extends GOObstacleTrap


# @orig_method: 0x005BFCD8 CGOObstacleTrapV::CGOObstacleTrapV
func _init() -> void:
	super._init()
	orientation_vertical = true
	bind_template("Obstacle/TrapV", -1, [])
