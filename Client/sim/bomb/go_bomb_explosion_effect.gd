# @orig_class: CGOBombExplosionEffect
# @status: done
class_name GOBombExplosionEffect
extends GameObject


const DEFAULT_DURATION_TICKS: int = 16

var exp_deco_id: int = 0
var _fallback_ticks: int = 0


# @orig_method: 0x005921EF CGOBombExplosionEffect::FormatTemplate
static func format_template(p_exp_deco_id: int) -> String:
	return "BombExplosion/BombExplosion%03d" % p_exp_deco_id


static func format_sound_path(p_exp_deco_id: int) -> String:
	return "Wave/BombExplosion%03d" % p_exp_deco_id


# @orig_method: 0x0058AE54 CGOBombExplosionEffect::CGOBombExplosionEffect
func _init(p_exp_deco_id: int = 0, states: Array = []) -> void:
	super._init()
	exp_deco_id = p_exp_deco_id
	_fallback_ticks = 0
	if exp_deco_id > 0:
		bind_template(format_template(exp_deco_id), -1, states)


# @orig_method: 0x00583A63 CGOBombExplosionEffect::ActivateAt
func activate_at(x: int, y: int) -> bool:
	if not has_template():
		set_valid(false)
		return false
	set_valid(true)
	set_pos(x, y)
	sync_last_update_pos()
	set_state_and_reset(0)
	_fallback_ticks = 0
	do_not_repeat_flag = 1
	return true


# @orig_method: virtual CGameObject::StepAnim (fallback duration 16 ticks)
func step_anim() -> int:
	if not is_valid:
		return 0
	var r: int = super.step_anim()
	if r == 3:
		set_valid(false)
		return 3
	if _template_states.is_empty() or r == 0 or r == 1:
		_fallback_ticks += 1
		if _fallback_ticks >= DEFAULT_DURATION_TICKS:
			set_valid(false)
			return 3
		return 4
	return r

