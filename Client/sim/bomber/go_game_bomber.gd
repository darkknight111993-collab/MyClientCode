# @orig_class: CGOGameBomber
# @status: done
class_name GOGameBomber
extends GOBomber

var overhead_indicator: GameObject = null
var overhead_ttl_ticks: int = 0
var game_state_flags: int = 0
var render_ready: bool = false
var hide_bomber: bool = false
var guide_ctrl: RefCounted = null


# @orig_method: 0x005B231F CGOGameBomber::CGOGameBomber
func _init(p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init(p_stage, p_ctx)
	overhead_indicator = GameObject.new()
	overhead_indicator.bind_template("Game/SelfIndicator", -1, [])
	overhead_indicator.set_valid(false)
	overhead_ttl_ticks = 0
	game_state_flags = 0
	render_ready = false
	hide_bomber = false
	guide_ctrl = null


# @orig_method: 0x005AEE4F CGOGameBomber::SetOverheadIndicatorState
func set_overhead_indicator_state(variant_flag: int, is_headless: bool = false) -> void:
	if is_headless or overhead_indicator == null:
		return
	if variant_flag != 0:
		overhead_indicator.set_pos(-55, -170)
		overhead_indicator.set_state_and_reset(0)
	else:
		overhead_indicator.set_pos(-55, -160)
		overhead_indicator.set_state_and_reset(1)
	overhead_ttl_ticks = 90
	overhead_indicator.set_valid(true)


# @orig_method: 0x005B1472 CGOGameBomber::StepAnim
func step_anim() -> int:
	if hide_bomber:
		overlay_hidden = true
	if is_snapping and not is_normal_alive():
		is_snapping = false
	if overhead_indicator != null and overhead_indicator.is_valid:
		var oi_res: int = overhead_indicator.step_anim()
		if oi_res == 2 or oi_res == GameObject.ANIM_FINISHED:
			overhead_indicator.set_valid(false)
			overhead_ttl_ticks = 0
		elif overhead_indicator._template_states.is_empty():
			overhead_ttl_ticks -= 1
			if overhead_ttl_ticks <= 0:
				overhead_indicator.set_valid(false)
	if guide_ctrl != null:
		if guide_ctrl.has_method("get_guide_pos"):
			var pt: Variant = guide_ctrl.call("get_guide_pos", pos_x + 20, pos_y - 15)
			if pt is Vector2i:
				var v: Vector2i = pt as Vector2i
				set_pos(v.x - 20, v.y + 15)
			elif pt is Dictionary:
				var d: Dictionary = pt as Dictionary
				set_pos(int(d.get("x", pos_x + 20)) - 20, int(d.get("y", pos_y - 15)) + 15)
			elif pt is Array and (pt as Array).size() >= 2:
				var arr: Array = pt as Array
				set_pos(int(arr[0]) - 20, int(arr[1]) + 15)
		if guide_ctrl.has_method("step"):
			guide_ctrl.call("step", self)
	return super.step_anim()


# @orig_method: 0x005AFA39 CGOGameBomber::Draw
func get_render_state(elapsed_ms: int = 0) -> Dictionary:
	if hide_bomber:
		return {
			"visible": false,
			"pos": get_interpolated_pos(elapsed_ms),
			"overhead_indicator_visible": false,
			"overhead_indicator": {},
		}
	var rs: Dictionary = super.get_render_state(elapsed_ms)
	var oi_vis: bool = overhead_indicator != null and overhead_indicator.is_valid
	rs["overhead_indicator_visible"] = oi_vis
	rs["overhead_indicator"] = {
		"visible": oi_vis,
		"template": overhead_indicator.template_name if oi_vis else "",
		"state": overhead_indicator.state if oi_vis else 0,
		"anim_index": overhead_indicator.anim_index if oi_vis else 0,
		"offset_x": overhead_indicator.pos_x if oi_vis else 0,
		"offset_y": overhead_indicator.pos_y if oi_vis else 0,
	}
	return rs
