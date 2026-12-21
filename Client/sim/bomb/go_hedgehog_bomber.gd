# @orig_class: CGOHedgehogBomber
# @status: done
class_name GOHedgehogBomber
extends GOGameBomber

var game_mode: int = GameplayEnums.EGameMode.MODE_HEDGEHOG

var hedgehog_state: int = 0
var spike_count: int = 0
var spike_charge_ms: int = 0
var spike_cooldown_ms: int = 0
var target_tile_x: int = 0
var target_tile_y: int = 0


# @orig_method: 0x0074A690 CGOHedgehogBomber::CGOHedgehogBomber
func _init(p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init(p_stage, p_ctx)
	hedgehog_state = 0
	spike_count = 0
	spike_charge_ms = 0
	spike_cooldown_ms = 0
	target_tile_x = 0
	target_tile_y = 0


# @orig_method: 0x0074A7A1 CGOHedgehogBomber::~CGOHedgehogBomber
func dispose() -> void:
	hedgehog_state = 0
	spike_count = 0
	spike_charge_ms = 0
	spike_cooldown_ms = 0


func trigger_spike_burst(cost: int = 1, cooldown_ms: int = 1000) -> bool:
	if spike_cooldown_ms > 0 or spike_count < cost:
		return false
	spike_count -= cost
	spike_cooldown_ms = maxi(cooldown_ms, 0)
	hedgehog_state = 1
	return true


func update_hedgehog(delta_ms: int) -> void:
	if delta_ms <= 0:
		return
	if spike_cooldown_ms > 0:
		spike_cooldown_ms = maxi(spike_cooldown_ms - delta_ms, 0)
		if spike_cooldown_ms == 0:
			hedgehog_state = 0


func step_anim() -> int:
	update_hedgehog(GameObject.TICK_MS)
	return super.step_anim()


# @c_ref: ca_part1.c:685990, 686362 (hide AvatarDeco & CharDeco, stop emotion in Hedgehog form)
var is_hedgehog_form: bool = false


func set_hedgehog_transformed(active: bool) -> void:
	is_hedgehog_form = active
	if active:
		stop_emotion()
		if char_decorator_set != null:
			char_decorator_set.enabled = false
	else:
		if char_decorator_set != null:
			char_decorator_set.enabled = true


# @c_ref: CGOHedgehogBomber::vtable+392 (slot 98, sub_749AF5, this[3150], game_unknown_09)
func is_hedgehog_form_active() -> bool:
	return is_hedgehog_form


func should_hide_costumes() -> bool:
	return is_hedgehog_form


func get_mode_render_extras() -> Dictionary:
	return {
		"mode_kind": "hedgehog",
		"hedgehog_state": hedgehog_state,
		"spike_count": spike_count,
		"is_hedgehog_form": is_hedgehog_form,
		"hide_costumes": should_hide_costumes(),
	}
