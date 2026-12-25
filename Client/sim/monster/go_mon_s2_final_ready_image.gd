# @orig_class: CGOMonS2FinalReadyImage
# @c_ref: ca_part1.c:sub_7DC72E (L817449 ctor), sub_7DC7BB (L817479 dtor), sub_7DC7E7 (L817493 tick), sub_7DC803 (L817501 alpha render)
# @status: done
class_name GOMonS2FinalReadyImage
extends GameObject

const STAGE_TYPE_113: int = 113
const STAGE_TYPE_115: int = 115
const DRAW_POS: Vector2i = Vector2i(179, 89) # sub_7DC803 L817517/817522
const DURATION_TICKS: int = 233              # sub_7DC7E7 L817495: ++this[36] > 233
const FADE_IN_START_TICK: int = 133
const FADE_IN_END_TICK: int = 166
const HOLD_END_TICK: int = 200
const FADE_OUT_END_TICK: int = 233
const SPRITE_STAGE_113: String = "Dialog/DlgMonS2FinalStart"        # strings.txt 0xC6A4A0 (aDialogDlgmons2, Drive fx/)
const SPRITE_STAGE_115: String = "MonsterSeason2/UI_StartBoss_Sand" # strings.txt 0xC6A4BC (aMonsterseason2_10, Drive fx/)

var stage_type: int = STAGE_TYPE_113 # this[38]
var elapsed_ticks: int = 0           # this[36]
var draw_pos: Vector2i = DRAW_POS
var sprite_key: String = ""


# @orig_method: 0x007DC72E CGOMonS2FinalReadyImage::CGOMonS2FinalReadyImage
# @c_ref: ca_part1.c:sub_7DC72E (L817449-817476); dtor is sub_7DC7BB (L817479).
func _init(p_stage_type: int = STAGE_TYPE_113) -> void:
	stage_type = p_stage_type
	elapsed_ticks = 0
	draw_pos = DRAW_POS
	do_not_repeat_flag = 1
	if stage_type == STAGE_TYPE_113:
		sprite_key = SPRITE_STAGE_113
		set_valid(true)
	elif stage_type == STAGE_TYPE_115:
		sprite_key = SPRITE_STAGE_115
		set_valid(true)
	else:
		sprite_key = ""
		set_valid(false)
	set_pos(draw_pos.x, draw_pos.y)


# @orig_method: 0x007DC7E7 CGOMonS2FinalReadyImage::Update
# @c_ref: ca_part1.c:sub_7DC7E7 (L817493-817498)
func step_banner() -> bool:
	if not is_valid:
		return false
	elapsed_ticks += 1
	if elapsed_ticks > DURATION_TICKS:
		set_valid(false)
	return is_valid


# @orig_method: 0x007DC803 CGOMonS2FinalReadyImage::ComputeAlpha
# @c_ref: ca_part1.c:sub_7DC803 (L817501-817532)
func get_render_alpha() -> int:
	if not is_valid or elapsed_ticks < FADE_IN_START_TICK:
		return 0
	if elapsed_ticks < FADE_IN_END_TICK:
		return int(255 * (elapsed_ticks - 166) / 166) + 255
	if elapsed_ticks < HOLD_END_TICK:
		return 255
	if elapsed_ticks < FADE_OUT_END_TICK:
		return int(255 * (233 - elapsed_ticks) / 33)
	return 0
