# @orig_class: CMotionBlurFloorEffect
# @c_ref: ca_part1.c:sub_594545, sub_5A6244 (no .?AVCGOMotionBlur@@ in ca.exe RTTI; real class is CMotionBlurFloorEffect)
# @status: done
class_name GOMotionBlur
extends GameObject

const BLUR_OFF: int = 0
const BLUR_RAINBOW: int = 2
const BLUR_STRIPE: int = 3
const BLUR_FLOOR_FOOTPRINT: int = 101
const BLUR_FLOOR_SHINING_STAR: int = 102
const BLUR_NONE: int = 255

# Exact RGB tables from ca_unpacked.exe sub_5A2136 (dword_E62624 / dword_E6260C).
const RAINBOW_COLORS: Array[Color] = [
	Color8(255, 32, 32),
	Color8(255, 210, 0),
	Color8(255, 116, 0),
	Color8(0, 210, 20),
	Color8(0, 229, 255),
	Color8(0, 145, 255),
	Color8(185, 0, 255),
	Color8(156, 154, 156),
]

const STRIPE_COLORS: Array[Color] = [
	Color8(0, 0, 0),
	Color8(87, 87, 87),
	Color8(126, 126, 126),
	Color8(173, 173, 173),
	Color8(203, 203, 203),
	Color8(255, 255, 255),
]

# Exact alpha tables from ca_unpacked.exe (0xE2E74C, 0xE2E768, 0xE2E7B0, 0xE2E7C8).
const RAINBOW_ALPHA_NORMAL: Array[int] = [0, 128, 80, 60, 40, 20]
const RAINBOW_ALPHA_ADV: Array[int] = [160, 128, 96, 64, 48, 32, 24, 16, 12, 8, 4, 1]
const STRIPE_ALPHA_NORMAL: Array[int] = [255, 205, 170, 140, 30, 10]
const STRIPE_ALPHA_ADV: Array[int] = [255, 255, 255, 245, 215, 180]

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

const MOTION_BLUR_PALETTES: Dictionary = {
	2: {"shape": "silhouette", "c1": Color(1.0, 0.38, 0.62), "c2": Color(0.24, 0.88, 1.0)},
	3: {"shape": "stripe", "c1": Color(0.86, 0.92, 1.0), "c2": Color(0.45, 0.60, 0.82)},
	4: {"shape": "spark", "c1": Color(1.0, 0.94, 0.48), "c2": Color(1.0, 1.0, 0.92)},
	5: {"shape": "heart", "c1": Color(1.0, 0.30, 0.58), "c2": Color(1.0, 0.76, 0.88)},
	6: {"shape": "clover", "c1": Color(0.24, 0.86, 0.36), "c2": Color(0.76, 1.0, 0.68)},
	7: {"shape": "star", "c1": Color(1.0, 0.84, 0.16), "c2": Color(1.0, 0.98, 0.74)},
	8: {"shape": "bigstar", "c1": Color(1.0, 0.76, 0.14), "c2": Color(0.56, 0.94, 1.0)},
	9: {"shape": "flower", "c1": Color(0.94, 0.18, 0.36), "c2": Color(1.0, 0.72, 0.78)},
	10: {"shape": "flame", "c1": Color(1.0, 0.38, 0.10), "c2": Color(1.0, 0.88, 0.22)},
	11: {"shape": "snow", "c1": Color(0.68, 0.92, 1.0), "c2": Color(0.96, 1.0, 1.0)},
	12: {"shape": "star", "c1": Color(0.98, 0.72, 0.16), "c2": Color(0.98, 0.34, 0.62)},
	13: {"shape": "flame", "c1": Color(1.0, 0.20, 0.10), "c2": Color(1.0, 0.92, 0.32)},
	14: {"shape": "bubble", "c1": Color(0.22, 0.78, 1.0), "c2": Color(1.0, 0.82, 0.28)},
	15: {"shape": "bigstar", "c1": Color(0.74, 0.34, 1.0), "c2": Color(1.0, 0.90, 0.30)},
	16: {"shape": "dust", "c1": Color(0.26, 0.18, 0.42), "c2": Color(0.68, 0.34, 0.96)},
	17: {"shape": "bubble", "c1": Color(0.32, 0.78, 1.0), "c2": Color(0.88, 0.98, 1.0)},
	18: {"shape": "ring", "c1": Color(0.30, 0.92, 0.78), "c2": Color(1.0, 0.88, 0.28)},
	19: {"shape": "bubble", "c1": Color(0.98, 0.42, 0.78), "c2": Color(1.0, 0.88, 0.96)},
	20: {"shape": "bubble", "c1": Color(0.96, 0.26, 0.22), "c2": Color(1.0, 0.86, 0.56)},
	21: {"shape": "bubble", "c1": Color(0.38, 0.90, 0.44), "c2": Color(0.92, 1.0, 0.76)},
	22: {"shape": "pixel", "c1": Color(0.20, 0.96, 0.96), "c2": Color(1.0, 0.28, 0.76)},
	101: {"shape": "footprint", "c1": Color(0.32, 0.76, 0.98), "c2": Color(0.86, 0.96, 1.0)},
	102: {"shape": "floorstar", "c1": Color(1.0, 0.86, 0.22), "c2": Color(1.0, 0.98, 0.78)},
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


const DIR_SUFFIXES: Array[String] = ["Left", "Up", "Right", "Down"]

const MANIFEST_BLUR_PREFIXES: Dictionary = {
	4: "MotionBlur/Speed_Twinkle",
	5: "MotionBlur/Speed_Heart",
	6: "MotionBlur/Blur_Clover",
	7: "MotionBlur/Blur_Star",
	8: "MotionBlur/Blur_BigStar",
	9: "MotionBlur/Blur_Rose",
	10: "MotionBlur/Blur_Fire",
	11: "MotionBlur/Blur_Snow",
	12: "MotionBlur/Blur_FortuneStar",
	13: "MotionBlur/Blur_FireKing",
	14: "MotionBlur/Blur_Bublefish",
	15: "MotionBlur/Blur_Sfighter",
	16: "MotionBlur/Blur_dust",
	17: "MotionBlur/Blur_Buble",
	18: "MotionBlur/Blur_Binggle",
	19: "MotionBlur/Blur_MaridBubble",
	20: "MotionBlur/Blur_BazziBubble",
	21: "MotionBlur/Blur_UniBubble",
	22: "MotionBlur/Blur_Galaga",
}

const _BLUR_CODE_MATCH_ORDER: Array = [
	["rainbowblur", BLUR_RAINBOW],
	["stripeblur", BLUR_STRIPE],
	["flooreffect101", BLUR_FLOOR_FOOTPRINT],
	["blur_footprint", BLUR_FLOOR_FOOTPRINT],
	["footprint", BLUR_FLOOR_FOOTPRINT],
	["flooreffect102", BLUR_FLOOR_SHINING_STAR],
	["blur_shiningstar", BLUR_FLOOR_SHINING_STAR],
	["shiningstar", BLUR_FLOOR_SHINING_STAR],
	["blur_maridbubble", 19],
	["maridbubble", 19],
	["blur_bazzibubble", 20],
	["bazzibubble", 20],
	["blur_unibubble", 21],
	["unibubble", 21],
	["blur_fortunestar", 12],
	["fortunestar", 12],
	["blur_bublefish", 14],
	["bublefish", 14],
	["blur_fireking", 13],
	["fireking", 13],
	["blur_sfighter", 15],
	["legendaryblur", 15],
	["sfighter", 15],
	["blur_bigstar", 8],
	["bigstar", 8],
	["blur_binggle", 18],
	["binggle", 18],
	["speed_twinkle", 4],
	["shinyblur", 4],
	["twinkle", 4],
	["speed_heart", 5],
	["heartblur", 5],
	["blur_clover", 6],
	["clover", 6],
	["blur_galaga", 22],
	["galaga", 22],
	["blur_buble", 17],
	["bubbleblur", 17],
	["blur_dust", 16],
	["darkdust", 16],
	["blur_rose", 9],
	["blur_fire", 10],
	["blur_snow", 11],
	["blur_star", 7],
]


# @orig_method: 0x004C6A25 CMotionBlurFloorEffect::FormatName
static func format_floor_effect_name(style_id: int, variant_idx: int) -> String:
	return "MotionBlur/FloorEffect%d_%d" % [style_id, variant_idx]


# @orig_method: 0x005A7C19 CGOBomber::InitMotionBlurTrails
static func get_motion_blur_pattern(blur_id: int) -> String:
	return str(MOTION_BLUR_PATTERNS.get(blur_id, ""))


static func is_floor_effect_type(blur_id: int) -> bool:
	return blur_id == BLUR_FLOOR_FOOTPRINT or blur_id == BLUR_FLOOR_SHINING_STAR


static func get_blur_id_from_code(code_or_tpl: String) -> int:
	var low: String = code_or_tpl.strip_edges().to_lower()
	if low.is_empty():
		return BLUR_NONE
	for pair in _BLUR_CODE_MATCH_ORDER:
		if str(pair[0]) in low:
			return int(pair[1])
	for bid in MOTION_BLUR_PATTERNS.keys():
		var pat: String = str(MOTION_BLUR_PATTERNS[bid]).replace("%02d", "").to_lower()
		if pat in low:
			return int(bid)
	return BLUR_NONE


static func get_manifest_template(
	blur_id: int,
	facing_dir: int,
	adv_flag: bool,
	eff_speed: int,
	floor_variant: int = 1
) -> String:
	var dir_name: String = DIR_SUFFIXES[clampi(facing_dir, 0, DIR_SUFFIXES.size() - 1)]
	if blur_id == BLUR_RAINBOW:
		return "MotionBlur/RainbowBlur"
	if blur_id == BLUR_STRIPE:
		return "MotionBlur/StripeBlur"
	if blur_id == BLUR_FLOOR_FOOTPRINT:
		return "MotionBlur/Blur_FootPrint%d_%s" % [clampi(floor_variant, 1, 2), dir_name]
	if blur_id == BLUR_FLOOR_SHINING_STAR:
		return "MotionBlur/Blur_ShiningStar_%s" % dir_name
	var prefix: String = str(MANIFEST_BLUR_PREFIXES.get(blur_id, ""))
	if prefix.is_empty():
		return ""
	var tier_num: int = 3 if (adv_flag and eff_speed >= 8) else (2 if (adv_flag or eff_speed >= 8) else 1)
	return "%s%02d_%s" % [prefix, tier_num, dir_name]


static func get_particle_template(blur_id: int, facing_dir: int, adv_flag: bool, eff_speed: int) -> String:
	return get_manifest_template(blur_id, facing_dir, adv_flag, eff_speed, 1)


static func get_blur_style_info(blur_id: int) -> Dictionary:
	return (MOTION_BLUR_PALETTES.get(blur_id, {"shape": "spark", "c1": Color(0.42, 0.86, 1.0), "c2": Color(0.95, 0.98, 1.0)}) as Dictionary).duplicate()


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

