# @orig_class: CStartReadyImage
# @c_ref: ca_unpacked.exe:sub_589AA1 (ctor), sub_588D19 (init pos+sfx), sub_582EBF (update, >133 invalid), sub_582EEA (draw: <33 fade-in, <100 hold, <133 fade-out)
# @status: done
class_name StartReadyImage
extends GameObject

const FADE_IN_TICKS: int = 33
const HOLD_END_TICKS: int = 100
const FADE_OUT_END_TICKS: int = 133

var sprite_key: String = ""
var draw_x: int = 0
var draw_y: int = 0
var sound_id: int = -1
var elapsed_ticks: int = 0 # this[36] in C++
var sound_played: bool = false


# @orig_method: 0x00589AA1 CStartReadyImage::CStartReadyImage
func _init(p_sprite_key: String = "", p_x: int = 0, p_y: int = 0, p_sound_id: int = -1) -> void:
	sprite_key = p_sprite_key
	draw_x = p_x
	draw_y = p_y
	sound_id = p_sound_id
	elapsed_ticks = 0
	sound_played = false
	do_not_repeat_flag = 1
	set_draw_z_bias(1220)
	if not sprite_key.is_empty():
		bind_template(sprite_key, -1, [])
	set_valid(true)


# @orig_method: 0x00588D19 CStartReadyImage::Init
func init_ready(p_x: int, p_y: int, p_sound_id: int = -1) -> void:
	draw_x = p_x
	draw_y = p_y
	sound_id = p_sound_id
	elapsed_ticks = 0
	sound_played = (p_sound_id != -1)
	set_valid(true)


# @orig_method: 0x00582EBF CStartReadyImage::Update
func step_ready() -> bool:
	if not is_valid:
		return false
	elapsed_ticks += 1
	if elapsed_ticks > FADE_OUT_END_TICKS:
		set_valid(false)
	return is_valid


# @orig_method: 0x00582EEA CStartReadyImage::Draw
func compute_alpha() -> float:
	if not is_valid or elapsed_ticks >= FADE_OUT_END_TICKS:
		return 0.0
	if elapsed_ticks < FADE_IN_TICKS:
		return clampf(float(elapsed_ticks) / float(FADE_IN_TICKS), 0.0, 1.0)
	if elapsed_ticks < HOLD_END_TICKS:
		return 1.0
	return clampf(float(FADE_OUT_END_TICKS - elapsed_ticks) / float(FADE_OUT_END_TICKS - HOLD_END_TICKS), 0.0, 1.0)
