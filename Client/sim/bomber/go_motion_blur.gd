# @orig_class: CGOMotionBlur
# @status: done
class_name GOMotionBlur
extends GameObject

const MOTION_BLUR_PATTERNS: Dictionary = {
	4: "MotionBlur/ShinyBlur%02d",
	5: "MotionBlur/HeartBlur%02d",
	6: "MotionBlur/CloverBlur%02d",
	7: "MotionBlur/StarBlur%02d",
	8: "MotionBlur/BigStarBlur%02d",
	9: "MotionBlur/RoseBlur%02d",
	10: "MotionBlur/FireBlur%02d",
	11: "MotionBlur/SnowBlur%02d",
	12: "MotionBlur/FortuneStarBlur%02d",
	13: "MotionBlur/FireKingBlur%02d",
	14: "MotionBlur/BublefishBlur%02d",
	15: "MotionBlur/LegendaryBlur%02d",
	16: "MotionBlur/DarkDustBlur%02d",
	17: "MotionBlur/BubbleBlur%02d",
	18: "MotionBlur/BinggleBlur%02d",
	19: "MotionBlur/MaridBubbleBlur%02d",
	20: "MotionBlur/BazziBubbleBlur%02d",
	21: "MotionBlur/UniBubbleBlur%02d",
	22: "MotionBlur/GalagaBlur%02d",
}

var fade_finished: bool = true
var alpha: int = 255
var fade_speed: int = 15
var loop_anim: bool = false
var floor_frame_idx: int = 0


# @orig_method: 0x004C6890 CMotionBlurFloorEffect::CMotionBlurFloorEffect
func _init() -> void:
	fade_finished = true
	alpha = 255
	fade_speed = 15
	loop_anim = false
	floor_frame_idx = 0


# @orig_method: 0x004C6942 CMotionBlurFloorEffect::SetFadeFinished
func set_fade_finished(v: bool) -> void:
	fade_finished = v


# @orig_method: 0x004C6963 CMotionBlurFloorEffect::IsAlphaDepleted
func is_alpha_depleted() -> bool:
	return alpha <= 0


# @orig_method: 0x004C696E CMotionBlurFloorEffect::Reset
func reset_blur() -> void:
	alpha = 255
	fade_finished = true
	state = 0
	anim_index = 0
	anim_counter = 0
	set_valid(false)
	loop_anim = false


# @orig_method: 0x004C6A25 CMotionBlurFloorEffect::FormatName
static func format_floor_effect_name(style_id: int, variant_idx: int) -> String:
	return "MotionBlur/FloorEffect%d_%d" % [style_id, variant_idx]


# @orig_method: 0x005A7C19 CGOBomber::InitMotionBlurTrails
static func get_motion_blur_pattern(blur_id: int) -> String:
	return str(MOTION_BLUR_PATTERNS.get(blur_id, ""))


# @orig_method: 0x004C6AD1 CMotionBlurFloorEffect::Trigger
func trigger(
	p_x: int,
	p_y: int,
	tpl_name: String = "",
	states: Array = [],
	p_loop: bool = false
) -> void:
	if not tpl_name.is_empty() or not states.is_empty():
		bind_template(tpl_name, -1, states)
	var state_count: int = maxi(_template_states.size(), 1)
	set_state_and_reset(floor_frame_idx % state_count)
	floor_frame_idx = (floor_frame_idx + 1) % state_count
	set_pos(p_x, p_y)
	loop_anim = p_loop
	fade_finished = false
	alpha = 255
	set_valid(true)


# @orig_method: 0x004C69D4 CMotionBlurFloorEffect::StepAnim
func step_anim() -> int:
	if is_valid:
		alpha = s32(alpha - fade_speed)
		var res: int = super.step_anim()
		if (res == 2 and not loop_anim) or is_alpha_depleted():
			set_fade_finished(true)
			set_valid(false)
			return 0
	return 1


# @orig_method: 0x004C6913 CMotionBlurFloorEffect::Draw
func get_alpha_normalized() -> float:
	return clampf(float(alpha) / 255.0, 0.0, 1.0)
