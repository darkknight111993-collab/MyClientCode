# @orig_class: CGOEmotionActor
class_name GOEmotionActor
extends GameObject

var char_id: int = 0
var team_color: int = 0
var category: int = 0
var anim_id: int = 0
var repeat_count: int = 0
var sound_handle: int = -1
var sound_path: String = ""
var loop_flag: bool = false
var play_count: int = 0


# @orig_method: 0x005AB9A5 CGOEmotionActor::CGOEmotionActor
func _init() -> void:
	super._init()
	char_id = 0
	team_color = 0
	category = 0
	anim_id = 0
	repeat_count = 0
	sound_handle = -1
	sound_path = ""
	loop_flag = false
	play_count = 0


static func _s8(v: int) -> int:
	var x: int = v & 0xFF
	return x - 0x100 if x >= 0x80 else x


# @orig_method: 0x00970B60 sub_970B60
static func remap_char_id(p_char_id: int) -> int:
	var v: int = s32(p_char_id)
	match v:
		8, 15:
			return 8
		9:
			return 9
		10:
			return 4
		11:
			return 7
		12:
			return 6
		13:
			return 0
		14:
			return 5
		_:
			return -1


# @orig_method: 0x009718F2 sub_9718F2
static func is_cat2_char_id(p_char_id: int, cat2_start: int = 10, cat2_count: int = 6) -> bool:
	var v: int = s32(p_char_id)
	var start_v: int = s32(cat2_start)
	var end_v: int = s32(start_v + s32(cat2_count))
	return v >= start_v and v < end_v


# @orig_method: 0x00971E0B sub_971E0B
static func format_template_name(emotion_path: String, cat: int, p_anim_id: int) -> String:
	var letter_code: int = (s32(cat) + 65) & 0xFF
	return "%s%s%03d" % [emotion_path, String.chr(letter_code), s32(p_anim_id)]


# @orig_method: 0x005ABF0D sub_5ABF0D
static func format_sound_path(tpl_name: String) -> String:
	var us_idx: int = tpl_name.find("_")
	var suffix: String = tpl_name.substr(us_idx + 1) if us_idx >= 0 else tpl_name
	return "Wave/%s" % suffix


# @orig_method: 0x005ABA45 sub_5ABA45
func set_char_id(p_char_id: int) -> void:
	char_id = s32(p_char_id)


# @orig_method: 0x005ABA54 sub_5ABA54
func set_team_color(p_team_color: int) -> void:
	team_color = _s8(p_team_color)


# @orig_method: 0x005ABA84 sub_5ABA84
func is_active() -> bool:
	return is_valid and not template_name.is_empty()


# @orig_method: 0x005AB892 sub_5AB892
func stop_emotion() -> void:
	set_valid(false)
	anim_index = 0
	anim_counter = 0
	loop_flag = false
	sound_path = ""


# @orig_method: 0x005ABF0D sub_5ABF0D
# @orig_method: 0x005AC2BB sub_5AC2BB
func play_emotion(
	p_char_id: int,
	p_team_color: int,
	p_cat: int,
	p_anim_id: int,
	p_loop: bool = false,
	template_validator: Callable = Callable()
) -> bool:
	var in_char_id: int = s32(p_char_id)
	var in_team: int = s32(p_team_color)
	var in_cat: int = s32(p_cat)
	var in_anim_id: int = s32(p_anim_id)

	# Early-out check compares input p_char_id before remap (sub_5ABF0D @ 0x005ABF79).
	if (
		is_active()
		and char_id == in_char_id
		and team_color == in_team
		and category == in_cat
		and anim_id == in_anim_id
	):
		loop_flag = p_loop
		return true

	# Remap guard (sub_5ABF0D @ 0x005ABF8C..0x005ABFB4): only char_id 12 and 13 inside cat2.
	var eff_char_id: int = in_char_id
	if is_cat2_char_id(in_char_id):
		if in_char_id == 12 or in_char_id == 13:
			var remapped: int = remap_char_id(in_char_id)
			if remapped != -1:
				eff_char_id = remapped

	var emotion_path: String = "Character/%s_Emotion" % CharacterCatalog.get_char_code(eff_char_id)
	var tpl_name: String = format_template_name(emotion_path, in_cat, in_anim_id)

	if template_validator.is_valid():
		if not bool(template_validator.call(tpl_name)):
			stop_emotion()
			return false

	char_id = eff_char_id
	team_color = _s8(in_team)
	category = in_cat
	anim_id = in_anim_id

	# Secondary early-out when resolved template matches currently bound active template (sub_5ABF0D L344..L368).
	if is_active() and template_name == tpl_name:
		loop_flag = p_loop
		return true

	set_valid(true)
	bind_template(tpl_name, -1, [])
	set_state_and_reset(0)
	sound_path = format_sound_path(tpl_name)
	loop_flag = p_loop
	play_count = s32(play_count + 1)
	return true


# @orig_method: 0x005ABBA5 CGOEmotionActor::StepAnim
func step_anim() -> int:
	if not is_active():
		return 0
	var v: int = super.step_anim()
	if v >= 0:
		if v <= 1:
			set_valid(false)
		elif v == 2:
			if repeat_count > 0:
				repeat_count = s32(repeat_count - 1)
				return v
			set_valid(false)
	return v
