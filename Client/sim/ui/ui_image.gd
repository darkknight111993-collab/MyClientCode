# @orig_class: CUIImage
# @status: done
class_name UIImage
extends UIDialog

var control_type: int = StageEnums.EUIControlType.UI_IMAGE
var texture_path: String = ""
var frame_index: int = 0
var frame_count: int = 1
var flip_h: bool = false
var flip_v: bool = false


# @orig_method: 0x00425E00 CUIImage::CUIImage
func _init(p_texture_path: String = "") -> void:
	super._init()
	control_type = StageEnums.EUIControlType.UI_IMAGE
	texture_path = p_texture_path
	frame_index = 0
	frame_count = 1


func set_frame(index: int) -> void:
	if frame_count <= 0:
		frame_index = 0
		return
	frame_index = clampi(index, 0, frame_count - 1)
