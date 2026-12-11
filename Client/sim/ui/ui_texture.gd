# @orig_class: CUITexture
# @status: done
class_name UITexture
extends UIDialog

var control_type: int = StageEnums.EUIControlType.UI_TEXTURE
var asset_key: String = ""
var width: int = 0
var height: int = 0
var loaded: bool = false


# @orig_method: 0x00A28C50 CUITexture::Load
func load_texture(p_asset_key: String, p_width: int = 0, p_height: int = 0) -> bool:
	if p_asset_key.is_empty():
		return false
	asset_key = p_asset_key
	width = maxi(p_width, 0)
	height = maxi(p_height, 0)
	loaded = true
	return true


func unload() -> void:
	asset_key = ""
	width = 0
	height = 0
	loaded = false
