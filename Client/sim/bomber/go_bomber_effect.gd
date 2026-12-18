# @orig_class: CGOBomberEffect
# @status: done
class_name GOBomberEffect
extends GameObject

var effect_template: String = ""
var _owner_ref: WeakRef = null
var owner: GameObject:
	get:
		if _owner_ref == null:
			return null
		return _owner_ref.get_ref() as GameObject
	set(v):
		_owner_ref = weakref(v) if v != null else null
var persist_on_end: bool = false


# @orig_method: 0x00576189 CGOBomberEffect::CGOBomberEffect
func _init(
	p_owner: GameObject = null,
	p_template: String = "",
	p_persist_on_end: bool = false
) -> void:
	owner = p_owner
	effect_template = p_template
	persist_on_end = p_persist_on_end


# @orig_method: 0x0057565C CGOBomberEffect::Init
func init_bomber_effect(
	p_owner: GameObject = null,
	p_template: String = "",
	states: Array = []
) -> bool:
	if p_owner != null:
		owner = p_owner
	if not p_template.is_empty():
		effect_template = p_template
	bind_template(effect_template, -1, states)
	if not has_template() or owner == null or not owner.is_valid:
		set_valid(false)
		return false
	set_pos(owner.pos_x, owner.pos_y)
	set_valid(true)
	sync_last_update_pos()
	return true


# @orig_method: 0x0057494E CGOBomberEffect::StepAnim
func step_anim() -> int:
	var res: int = super.step_anim()
	if not persist_on_end and res == 2:
		set_valid(false)
		return 2
	if owner != null and owner.is_valid:
		set_pos(owner.pos_x, owner.pos_y)
	return res


# @orig_method: 0x00575295 CGOBomberEffect::Draw
func get_screen_draw_pos(cam_x: int = 0, cam_y: int = 0) -> Vector2i:
	return Vector2i(s32(pos_x + cam_x), s32(pos_y + cam_y))
