# @orig_class: CGOBomberIconEffect
# @status: done
class_name GOBomberIconEffect
extends GameObject

var icon_loaded: bool = false
var owner: GameObject = null
var icon_path: String = ""


# @orig_method: 0x0058BAEB CGOBomberIconEffect::CGOBomberIconEffect
func _init(p_owner: GameObject = null, p_icon_path: String = "") -> void:
	icon_loaded = false
	owner = p_owner
	icon_path = p_icon_path


# @orig_method: 0x00589A27 CGOBomberIconEffect::Init
func init_icon(p_resolved: bool = true) -> bool:
	if p_resolved and not icon_path.is_empty():
		icon_loaded = true
		set_valid(true)
	else:
		icon_loaded = false
		set_valid(false)
	return icon_loaded


# @orig_method: 0x0058832B CGOBomberIconEffect::Draw
func get_icon_draw_pos(elapsed_ms: int = 0, cam_x: int = 0, cam_y: int = 0) -> Dictionary:
	if owner != null and owner.is_valid and icon_loaded:
		var ipos: Vector2i = owner.get_interpolated_pos(elapsed_ms)
		return {
			"visible": true,
			"x": s32(ipos.x + cam_x),
			"y": s32(ipos.y + cam_y),
			"icon_path": icon_path,
		}
	return {
		"visible": false,
		"x": 0,
		"y": 0,
		"icon_path": icon_path,
	}
