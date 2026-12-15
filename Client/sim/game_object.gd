# @orig_class: CGameObject
# @status: done
class_name GameObject
extends RefCounted

const INTERP_SNAP_SENTINEL: int = -2147483648 # 0x80000000
const TICK_MS: int = 30
const ANIM_FINISHED: int = 3 # step_anim() return value when do_not_repeat_flag != 0 reaches end of state

var do_not_repeat_flag: int = 0
var is_valid: bool = false
var state: int = 0
var anim_index: int = 0
var anim_counter: int = 0
var pos_x: int = -1
var pos_y: int = -1
var last_update_x: int = 0
var last_update_y: int = 0
var draw_z_bias: int = 0

var template_name: String = ""
var template_id: int = -1
var _template_states: Array = []


func _init() -> void:
	pass


static func s32(v: int) -> int:
	var x: int = v & 0xFFFFFFFF
	return x - 0x100000000 if x >= 0x80000000 else x


static func _interp_axis(cur: int, last: int, elapsed_ms: int) -> int:
	if last == INTERP_SNAP_SENTINEL:
		return cur
	return s32(last + int(s32(elapsed_ms * s32(cur - last)) / TICK_MS))


# @orig_method: 0x0058D3BA CGameObject::SetValid
func set_valid(valid: bool) -> void:
	is_valid = valid
	last_update_x = 0
	last_update_y = 0


# @orig_method: 0x0058D9BA CGameObject::SetTemplate
func bind_template(t_name: String, t_id: int = -1, states: Array = []) -> bool:
	template_name = t_name
	template_id = t_id
	_template_states = states
	return has_template()


# @orig_method: 0x0058D76E CGameObject::HasTemplate
func has_template() -> bool:
	return not template_name.is_empty() or not _template_states.is_empty()


# @orig_method: 0x0058D53C CGameObject::GetState
func get_state() -> int:
	return state


# @orig_method: 0x0058D3E9 CGameObject::SetStateAndReset
func set_state_and_reset(new_state: int) -> int:
	state = s32(new_state)
	anim_index = 0
	anim_counter = 0
	return state


# @orig_method: 0x0058D416 CGameObject::SetState
func set_state(new_state: int) -> int:
	state = s32(new_state)
	return state


# @orig_method: 0x0058D42B CGameObject::SetPos
func set_pos(x: int, y: int) -> void:
	pos_x = s32(x)
	pos_y = s32(y)


# @orig_method: 0x0058D544 CGameObject::GetPos
func get_pos() -> Vector2i:
	return Vector2i(pos_x, pos_y)


# @orig_method: 0x0058D56D CGameObject::GetX
func get_x() -> int:
	return pos_x


# @orig_method: 0x0058D575 CGameObject::GetY
func get_y() -> int:
	return pos_y


# @orig_method: 0x0058D464 CGameObject::SetDrawZBias
func set_draw_z_bias(bias: int) -> void:
	draw_z_bias = s32(bias)


# @orig_method: 0x0058D57D CGameObject::GetDrawZBias
func get_draw_z_bias() -> int:
	return draw_z_bias


func get_y_sort_key() -> int:
	return s32(pos_y + draw_z_bias)


func get_draw_z() -> int:
	return get_y_sort_key()


# @orig_method: 0x0058D5EC CGameObject::SyncLastUpdatePos
func sync_last_update_pos() -> void:
	last_update_x = pos_x
	last_update_y = pos_y


# @orig_method: 0x0058D60F CGameObject::ResetLastUpdatePos
func reset_last_update_pos() -> void:
	last_update_y = 0
	last_update_x = last_update_y


# @orig_method: 0x0058D470 CGameObject::ResetLastUpdateX
func reset_last_update_x() -> void:
	last_update_x = 0


# @orig_method: 0x0058D47E CGameObject::ResetLastUpdateY
func reset_last_update_y() -> void:
	last_update_y = 0


# @orig_method: 0x0058D66D CGameObject::GetInterpolatedPos
func get_interpolated_pos(elapsed_ms: int) -> Vector2i:
	return Vector2i(
		_interp_axis(pos_x, last_update_x, elapsed_ms),
		_interp_axis(pos_y, last_update_y, elapsed_ms)
	)


# @orig_method: 0x0058DF45 CGameObject::StepAnim
func step_anim() -> int:
	if not has_template():
		return -1
	if state < 0 or state >= _template_states.size():
		return 0
	var state_entry: Variant = _template_states[state]
	if not (state_entry is Dictionary):
		return 0
	var frames: Array = (state_entry as Dictionary).get("frames", [])
	var frame_count: int = frames.size()
	if anim_index < 0 or anim_index >= frame_count:
		return 0
	var frame_entry: Variant = frames[anim_index]
	var delay: int = -1
	if frame_entry is Dictionary:
		delay = int((frame_entry as Dictionary).get("delay", -1))
	if delay == -1:
		anim_counter = s32(anim_counter + 1)
		return 1
	anim_counter = s32(anim_counter + 1)
	if anim_counter < delay:
		return 5
	anim_counter = 0
	anim_index = s32(anim_index + 1)
	if anim_index < frame_count:
		return 4
	if do_not_repeat_flag != 0:
		anim_index = frame_count - 1
		return 3
	anim_index = 0
	return 2


# @orig_method: 0x0058DF92 CGameObject::DebugDump
func debug_dump() -> String:
	var tpl_str: String = template_name if has_template() else "NULL"
	return (
		"m_nDoNotRepeatFlag = %d m_fValid = %d m_nState = %d m_nIndex = %d "
		+ "m_nCounter = %d m_nX = %d m_nY = %d m_nLastUpdateX = %d m_nLastUpdateY = %d Template = %s"
	) % [
		do_not_repeat_flag,
		1 if is_valid else 0,
		state,
		anim_index,
		anim_counter,
		pos_x,
		pos_y,
		last_update_x,
		last_update_y,
		tpl_str,
	]
