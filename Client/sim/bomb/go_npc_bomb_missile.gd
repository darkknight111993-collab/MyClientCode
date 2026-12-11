# @orig_class: CGONpcBombMissile
# @status: done
class_name GONpcBombMissile
extends GameObject

const DEFAULT_FUSE_MS: int = 200
const DEFAULT_WARN_WINDOW_MS: int = 66
const MISSILE_BOMB_TYPE: int = 11

var collider: BombMissileCollider = null
var cur_dir: int = 0
var missile_flag_150: int = 0
var expire_ms: int = DEFAULT_FUSE_MS
var warn_triggered: bool = false
var has_detonated: bool = false
var warn_window_ms: int = DEFAULT_WARN_WINDOW_MS
var suppressed_detonation: bool = false

var emitted_impacts: Array[Dictionary] = []
var _on_explosion_cb: Callable = Callable()


static func u32(v: int) -> int:
	return v & 0xFFFFFFFF


# @orig_method: 0x0076056E CGONpcBombMissile::CGONpcBombMissile
func _init(now_ms: int = 0, p_collider: BombMissileCollider = null) -> void:
	collider = p_collider if p_collider != null else BombMissileCollider.new(self)
	cur_dir = 0
	missile_flag_150 = 0
	expire_ms = u32(now_ms + DEFAULT_FUSE_MS)
	warn_triggered = false
	has_detonated = false
	warn_window_ms = DEFAULT_WARN_WINDOW_MS
	suppressed_detonation = false


func set_explosion_callback(cb: Callable) -> void:
	_on_explosion_cb = cb


# @orig_method: 0x0076001C CGONpcBombMissile::CanDetonate
func can_detonate() -> bool:
	if not has_detonated:
		has_detonated = true
		return true
	return false


# @orig_method: 0x0075C793 CGONpcBombMissile::OnImpact
func on_impact() -> void:
	var payload: Dictionary = {
		"bomb_type": MISSILE_BOMB_TYPE,
		"param_a": -1,
		"param_b": 0,
		"pos_x": pos_x,
		"pos_y": pos_y,
	}
	emitted_impacts.append(payload)
	if _on_explosion_cb.is_valid():
		_on_explosion_cb.call(payload)


# @orig_method: 0x0075C6EF CGONpcBombMissile::IsActiveState
func is_active_state() -> bool:
	return is_valid and state != 1


# @orig_method: 0x007604DE CGONpcBombMissile::Tick
func tick(now_ms: int) -> int:
	var remaining: int = s32(expire_ms - u32(now_ms))
	if remaining < warn_window_ms and not warn_triggered:
		set_state_and_reset(s32(cur_dir + 11))
		warn_triggered = true
	if state != 1 and u32(now_ms) > expire_ms and not suppressed_detonation:
		if can_detonate():
			on_impact()
			collider = null
	return super.step_anim()


# @orig_method: 0x0075D0AF CGONpcBombMissile::Render
func get_render_state(elapsed_ms: int = 0) -> Dictionary:
	return {
		"visible": is_valid,
		"pos": get_interpolated_pos(elapsed_ms),
		"state": state,
		"warn_triggered": warn_triggered,
		"has_detonated": has_detonated,
	}
