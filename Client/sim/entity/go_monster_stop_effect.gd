# @orig_class: CGOMonsterStopEffect
# @status: done
class_name GOMonsterStopEffect
extends GOMonster

var target_object: GameObject = null


# @orig_method: 0x00580C4C CGOMonsterStopEffect::CGOMonsterStopEffect
func _init(p_target: GameObject = null) -> void:
	target_object = p_target


# @orig_method: 0x00580CB5 CGOMonsterStopEffect::Init
func init_stop_effect(p_target: GameObject = null, states: Array = []) -> bool:
	if p_target != null:
		target_object = p_target
	bind_template("Item/MonsterStopEffect", -1, states)
	if not has_template() or target_object == null:
		set_valid(false)
		return false
	set_pos(target_object.pos_x + 20, target_object.pos_y + 40)
	set_state_and_reset(0)
	set_valid(true)
	sync_last_update_pos()
	return true


# @orig_method: 0x00580D28 CGOMonsterStopEffect::StepAnim
func step_anim() -> int:
	var res: int = super.step_anim()
	if res == 2:
		set_valid(false)
	if target_object != null and target_object.is_valid:
		set_pos(target_object.pos_x, target_object.pos_y)
	return res


# @orig_method: 0x00587EBC CGOMonsterStopEffect::Draw
func get_screen_draw_pos(cam_x: int = 0, cam_y: int = 0) -> Vector2i:
	return Vector2i(s32(pos_x + cam_x), s32(pos_y + cam_y))
