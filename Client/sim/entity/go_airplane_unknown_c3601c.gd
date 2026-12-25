# @orig_class: CGOItemBird
# @c_ref: off_C3601C resolved to CGOItemBird (TD 0x00E2FFC4); kept as compatibility subclass
# @status: done
class_name GOAirplaneUnknownC3601C
extends GOItemBird

const RESOLVED_ORIG_CLASS_NAME: String = "CGOItemBird"


func _init(p_start_x: int = 0, p_start_y: int = 120, p_dir_x: int = -1, p_santa: bool = false) -> void:
	super._init(p_start_x, p_start_y, p_dir_x, p_santa)
