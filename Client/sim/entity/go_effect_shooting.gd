# @orig_class: CGOEffectShooting
# @status: done
class_name GOEffectShooting
extends GOEffect

const TPL_SHOOT_RIGHT: String = "Monster2nd/Effect_Shooting_R"
const TPL_SHOOT_LEFT: String = "Monster2nd/Effect_Shooting_L"

var facing_right: bool = false


# @orig_method: 0x007DC4B7 CGOEffectShooting::CGOEffectShooting
func _init(p_owner: GameObject = null, p_facing_right: bool = false) -> void:
	super._init(p_owner, "", false)
	facing_right = p_facing_right


# @orig_method: 0x007DC529 CGOEffectShooting::Init
func init_shooting(
	p_owner: GameObject = null,
	p_facing_right: Variant = null,
	states: Array = []
) -> bool:
	if p_owner != null:
		owner = p_owner
	if p_facing_right != null:
		facing_right = bool(p_facing_right)
	effect_template = TPL_SHOOT_RIGHT if facing_right else TPL_SHOOT_LEFT
	bind_template(effect_template, -1, states)
	set_valid(true)
	return true


# @orig_method: 0x007DC553 CGOEffectShooting::StepAnim
func step_anim() -> int:
	var res: int = _step_base_anim()
	if res == 2:
		set_valid(false)
	return res


# @orig_method: 0x007DC8CA CGOEffectShooting::Draw
func get_draw_position(elapsed_ms: int = 0) -> Vector2i:
	if owner != null and owner.is_valid:
		var opos: Vector2i = owner.get_interpolated_pos(elapsed_ms)
		var dx: int = (opos.x + 60) if facing_right else (opos.x - 23)
		var dy: int = opos.y - 31
		return Vector2i(s32(dx), s32(dy))
	return get_pos()
