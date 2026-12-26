# @orig_class: CGOHedgehogBomber
# @c_ref: ca_part1.c:sub_74A690, sub_74A7A1, sub_749AF5, sub_749DD1, sub_749E45, sub_749EA1, sub_749F3F
# @status: done
class_name GOHedgehogBomber
extends GOGameBomber

const HEDGEHOG_DEFAULT_DURATION_SEC: int = 15  # sub_749E45: sub_749DD1(this - 384, 15)
const HEDGEHOG_TRANSFORM_STATE: int = 59       # sub_749DD1: vtable+424(this, 59, 576)
const HEDGEHOG_TRANSFORM_FLAG: int = 576       # sub_749DD1
const HEDGEHOG_TRANSFORM_SFX: int = 61         # sub_749DD1: sub_6734D5(..., 61, 1, 0)
const HEDGEHOG_BOOST_TICKS: int = 33           # sub_749EA1: this[2769] = 33
const HEDGEHOG_BOOST_STATE: int = 67           # sub_749EA1: vtable+424(this, 67, 621)
const HEDGEHOG_BOOST_FLAG: int = 621           # sub_749EA1
const HEDGEHOG_BOOST_SFX: int = 171            # sub_749EA1: sub_6734D5(..., 171, 1, 0)
const HEDGEHOG_BOOST_STEP: int = 2             # sub_749EA1: sub_74962D(this, 2)
const HEDGEHOG_BOOST_MAX_LEVEL: int = 7        # sub_749EA1: (int)this[2770] + 2 > 7
const HEDGEHOG_REVERT_STATE_BASE: int = 27     # sub_749F3F: vtable+424(this, dir + 27, 690)
const HEDGEHOG_REVERT_FLAG: int = 690          # sub_749F3F

var game_mode: int = GameplayEnums.EGameMode.MODE_HEDGEHOG
# @c_ref: CGOHedgehogBomber::vtable+392 (slot 98, sub_749AF5, this[3150])
var is_hedgehog_form: bool = false
var transform_ticks: int = 0       # this[3151] = 1000 * duration_sec / 30 (sub_749DD1)
var transform_active: bool = false # this[3152] = 1 in sub_749DD1, 0 in sub_749F3F
var boost_anim_ticks: int = 0      # this[3153] (this[2769] from +384 offset) = 33 in sub_749EA1
var hedgehog_level: int = 0        # this[3154] (this[2770] from +384 offset), max 7 in sub_749EA1
var last_sfx_id: int = -1


# @orig_method: 0x0074A690 CGOHedgehogBomber::CGOHedgehogBomber
func _init(p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init(p_stage, p_ctx)
	is_hedgehog_form = false
	transform_ticks = 0
	transform_active = false
	boost_anim_ticks = 0
	hedgehog_level = 0
	last_sfx_id = -1


# @orig_method: 0x0074A7A1 CGOHedgehogBomber::~CGOHedgehogBomber
func dispose() -> void:
	is_hedgehog_form = false
	transform_ticks = 0
	transform_active = false
	boost_anim_ticks = 0
	hedgehog_level = 0


# @orig_method: 0x00749DD1 CGOHedgehogBomber::StartTransform
## Stops active emotion, sets transform_active=1, state=59 (flag 576),
## transform_ticks = 1000 * duration_sec / 30, plays SFX 61, disables char decorators.
func start_hedgehog_transform(duration_sec: int = HEDGEHOG_DEFAULT_DURATION_SEC) -> void:
	stop_emotion()
	transform_active = true
	is_hedgehog_form = true
	transform_ticks = int((1000 * maxi(duration_sec, 0)) / 30)
	set_state(HEDGEHOG_TRANSFORM_STATE)
	if char_decorator_set != null:
		char_decorator_set.enabled = false
	last_sfx_id = HEDGEHOG_TRANSFORM_SFX
	if external_ctx != null and external_ctx.has_method("play_sfx"):
		external_ctx.call("play_sfx", HEDGEHOG_TRANSFORM_SFX, 1, 0)


# @orig_method: 0x00749E45 CGOHedgehogBomber::TryActivateHedgehog
func try_activate_hedgehog() -> bool:
	if is_hedgehog_form or transform_active or not is_normal_alive():
		return false
	start_hedgehog_transform(HEDGEHOG_DEFAULT_DURATION_SEC)
	return true


# @orig_method: 0x00749EA1 CGOHedgehogBomber::TryBoostHedgehog
## While in hedgehog form and level + 2 <= 7: stops emotion, sets 33-tick boost state 67/621,
## plays SFX 171, and adds +2 to hedgehog_level.
func try_boost_hedgehog() -> bool:
	if not is_hedgehog_form or not is_normal_alive():
		return false
	if hedgehog_level + HEDGEHOG_BOOST_STEP > HEDGEHOG_BOOST_MAX_LEVEL:
		return false
	stop_emotion()
	boost_anim_ticks = HEDGEHOG_BOOST_TICKS
	hedgehog_level += HEDGEHOG_BOOST_STEP
	set_state(HEDGEHOG_BOOST_STATE)
	last_sfx_id = HEDGEHOG_BOOST_SFX
	if external_ctx != null and external_ctx.has_method("play_sfx"):
		external_ctx.call("play_sfx", HEDGEHOG_BOOST_SFX, 1, 0)
	return true


# @orig_method: 0x00749F3F CGOHedgehogBomber::EndTransform
func end_hedgehog_transform() -> void:
	stop_emotion()
	if transform_active:
		set_state(get_facing_dir() + HEDGEHOG_REVERT_STATE_BASE)
	transform_active = false
	is_hedgehog_form = false
	transform_ticks = 0
	if char_decorator_set != null:
		char_decorator_set.enabled = true


# @c_ref: ca_part1.c:sub_749DD1, sub_749F3F (hide AvatarDeco & CharDeco, stop emotion in Hedgehog form)
func set_hedgehog_transformed(active: bool) -> void:
	if active:
		is_hedgehog_form = true
		stop_emotion()
		if char_decorator_set != null:
			char_decorator_set.enabled = false
	else:
		end_hedgehog_transform()


# @c_ref: CGOHedgehogBomber::vtable+392 (slot 98, sub_749AF5, this[3150])
func is_hedgehog_form_active() -> bool:
	return is_hedgehog_form


func should_hide_costumes() -> bool:
	return is_hedgehog_form


func step_anim() -> int:
	if boost_anim_ticks > 0:
		boost_anim_ticks -= 1
	if transform_active and transform_ticks > 0:
		transform_ticks -= 1
		if transform_ticks <= 0:
			end_hedgehog_transform()
	return super.step_anim()


func get_mode_render_extras() -> Dictionary:
	return {
		"mode_kind": "hedgehog",
		"is_hedgehog_form": is_hedgehog_form,
		"transform_active": transform_active,
		"transform_ticks": transform_ticks,
		"boost_anim_ticks": boost_anim_ticks,
		"hedgehog_level": hedgehog_level,
		"hide_costumes": should_hide_costumes(),
	}
