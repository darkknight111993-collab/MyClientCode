# @orig_class: CGOEffectBombExplosion
# @status: done
class_name GOEffectBombExplosion
extends GameObject

var effect_template: String = ""


# @orig_method: 0x007DCD93 CGOEffectBombExplosion::CGOEffectBombExplosion
func _init(p_template: String = "") -> void:
	effect_template = p_template


# @orig_method: 0x007DCB7E CGOEffectBombExplosion::Init
func init_at(x: int, y: int, cam_offset: Vector2i = Vector2i.ZERO, states: Array = []) -> bool:
	bind_template(effect_template, -1, states)
	set_pos(s32(cam_offset.x + x), s32(cam_offset.y + y))
	set_valid(true)
	sync_last_update_pos()
	return has_template()


# @orig_method: 0x007DC499 CGOEffectBombExplosion::StepAnim
func step_anim() -> int:
	var r: int = super.step_anim()
	if r == 2:
		set_valid(false)
	return r
