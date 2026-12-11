# @orig_class: CGOBombExplosionEffect
# @status: done
class_name GOBombExplosionEffect
extends GameObject


# @orig_method: 0x005921EF CGOBombExplosionEffect::FormatTemplate
static func format_template(exp_deco_id: int) -> String:
	return "BombExplosion/BombExplosion%03d" % exp_deco_id


static func format_sound_path(exp_deco_id: int) -> String:
	return "Wave/BombExplosion%03d" % exp_deco_id


# @orig_method: 0x0058AE54 CGOBombExplosionEffect::CGOBombExplosionEffect
func _init(exp_deco_id: int = 0, states: Array = []) -> void:
	if exp_deco_id > 0:
		bind_template(format_template(exp_deco_id), -1, states)


# @orig_method: 0x00583A63 CGOBombExplosionEffect::ActivateAt
func activate_at(x: int, y: int) -> bool:
	if not has_template():
		set_valid(false)
		return false
	set_valid(true)
	set_pos(x, y)
	do_not_repeat_flag = 1
	return true


# @orig_method: 0x00583A9D CGOBombExplosionEffect::StepAnim
func step_anim() -> int:
	var r: int = super.step_anim()
	if r == 3:
		set_valid(false)
	return r
