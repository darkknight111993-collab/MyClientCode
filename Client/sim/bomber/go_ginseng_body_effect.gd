# @orig_class: CGinsengBodyEffect
# @c_ref: code_0110.c sub_51A4D8 (ctor), sub_51A673 (dtor), sub_51A779 (init), sub_51A512 (step), sub_51A530 (draw)
# @status: done
class_name GinsengBodyEffect
extends RefCounted

const SFX_GINSENG_START: int = 224      # sub_51A779 -> sub_6734D5(224, 1, 0)
const GINSENG_INIT_DURATION: int = 180000 # sub_51A779 -> sub_5745C3(a2, 180000)
const MOUNTED_DRAW_Y_OFFSET: int = -25  # sub_51A530: if ship valid, v6 -= 25

var remaining_ticks: int = 0            # this[1] = 1000 * duration_sec / 30
var effect_type: int = 0                # this[2]
var owner_bomber: GOBomber = null       # this[4]
var ginseng_go: GOGinsengEffect = null  # this+7 (embedded CGOGinsengEffect)
var active: bool = false


# @orig_method: 0x0051A4D8 CGinsengBodyEffect::CGinsengBodyEffect
func _init() -> void:
	ginseng_go = GOGinsengEffect.new()
	remaining_ticks = 0
	effect_type = 0
	owner_bomber = null
	active = false


# @orig_method: 0x0051A779 CGinsengBodyEffect::Init
func init_body_effect(p_bomber: GOBomber, p_type: int, p_duration_sec: int, sfx_cb: Callable = Callable()) -> int:
	owner_bomber = p_bomber
	effect_type = p_type
	remaining_ticks = 0
	if ginseng_go != null:
		ginseng_go.init_ginseng(p_bomber, GINSENG_INIT_DURATION)
	if p_bomber != null and not p_bomber.is_dead:
		if sfx_cb.is_valid():
			sfx_cb.call(SFX_GINSENG_START)
	remaining_ticks = int(1000 * maxi(p_duration_sec, 0) / 30)
	active = remaining_ticks > 0
	return remaining_ticks


# @orig_method: 0x0051A512 CGinsengBodyEffect::Step
func step() -> bool:
	if remaining_ticks > 0:
		remaining_ticks -= 1
		if remaining_ticks == 0:
			stop()
	if ginseng_go != null and ginseng_go.active:
		ginseng_go.update(GameObject.TICK_MS)
	return active


# @orig_method: 0x0051A530 CGinsengBodyEffect::Draw
func can_draw() -> bool:
	if not active or owner_bomber == null:
		return false
	if owner_bomber.is_trapped or owner_bomber.emotion_block_flag or owner_bomber.is_hedgehog_form_active():
		return false
	return true


func get_draw_state() -> Dictionary:
	if not can_draw() or ginseng_go == null:
		return {"visible": false}
	var mounted: bool = owner_bomber.is_mounted_ship and owner_bomber.ship != null and owner_bomber.ship.is_valid
	return ginseng_go.get_draw_state(mounted)


# @orig_method: 0x0051A673 CGinsengBodyEffect::~CGinsengBodyEffect / stop
func stop() -> void:
	active = false
	remaining_ticks = 0
	if ginseng_go != null:
		ginseng_go.deactivate()
