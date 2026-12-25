# @orig_class: CGOMonS2ReadyImage
# @c_ref: ca_part1.c:sub_7DCA10 (L817631 ctor), sub_7DC664 (L817393 dtor), sub_7DC690 (L817407 tick), sub_7DC6A9 (L817415 alpha render)
# @status: done
class_name GOMonS2ReadyImage
extends GameObject

const STAGE_TYPE_113: int = 113
const STAGE_TYPE_115: int = 115
const POS_STAGE_113: Vector2i = Vector2i(229, 89) # sub_7DCA10 L817649-817650
const DURATION_TICKS: int = 100                   # sub_7DC690 L817409: ++this[36] > 100
const FADE_IN_END_TICK: int = 33
const HOLD_END_TICK: int = 66
const FADE_OUT_END_TICK: int = 100
const SPRITE_STAGE_113: String = "Dialog/DlgMonS2Start"               # strings.txt 0xC6A5B4 (aDialogDlgmons2_0, Drive fx/)
const SPRITE_STAGE_115: String = "MonsterSeason2/UI_StartNormal_Sand" # strings.txt 0xC6A5CC (aMonsterseason2_11, Drive fx/)

var stage_type: int = STAGE_TYPE_113 # this[38]
var elapsed_ticks: int = 0           # this[36]
var draw_pos: Vector2i = POS_STAGE_113 # this[39..40]
var sprite_key: String = ""


# @orig_method: 0x007DCA10 CGOMonS2ReadyImage::CGOMonS2ReadyImage
# @c_ref: ca_part1.c:sub_7DCA10 (L817631-817669); dtor is sub_7DC664 (L817393).
func _init(p_stage_type: int = STAGE_TYPE_113, sprite_width: int = 0, sprite_height: int = 0) -> void:
	stage_type = p_stage_type
	elapsed_ticks = 0
	do_not_repeat_flag = 1
	if stage_type == STAGE_TYPE_113:
		sprite_key = SPRITE_STAGE_113
		draw_pos = POS_STAGE_113
		set_valid(true)
	elif stage_type == STAGE_TYPE_115:
		sprite_key = SPRITE_STAGE_115
		draw_pos = Vector2i(int((800 - sprite_width) / 2), int((600 - sprite_height) / 2))
		set_valid(true)
	else:
		sprite_key = ""
		draw_pos = Vector2i.ZERO
		set_valid(false)
	set_pos(draw_pos.x, draw_pos.y)


# @orig_method: 0x007DC690 CGOMonS2ReadyImage::Update
# @c_ref: ca_part1.c:sub_7DC690 (L817407-817412)
func step_banner() -> bool:
	if not is_valid:
		return false
	elapsed_ticks += 1
	if elapsed_ticks > DURATION_TICKS:
		set_valid(false)
	return is_valid


# @orig_method: 0x007DC6A9 CGOMonS2ReadyImage::ComputeAlpha
# @c_ref: ca_part1.c:sub_7DC6A9 (L817415-817446)
func get_render_alpha() -> int:
	if not is_valid or elapsed_ticks < 0:
		return 0
	if elapsed_ticks < FADE_IN_END_TICK:
		return int(255 * (elapsed_ticks - 33) / 33) + 255
	if elapsed_ticks < HOLD_END_TICK:
		return 255
	if elapsed_ticks < FADE_OUT_END_TICK:
		return int(255 * (100 - elapsed_ticks) / 34)
	return 0
