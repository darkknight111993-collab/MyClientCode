# @orig_class: CGOMonS2BossIn
# @c_ref: ca_part1.c:sub_7DC571 (L817339 ctor), sub_7DC5B6 (L817350 dtor), sub_7DC98A (L817611 start), sub_7DC5E1 (L817358 tick)
# @status: done
class_name GOMonS2BossIn
extends GameObject

const STAGE_TYPE_113: int = 113
const STAGE_TYPE_115: int = 115
const START_POS_113: Vector2i = Vector2i(900, 350)
const START_POS_115: Vector2i = Vector2i(900, 370)
const HOLD_POS_113: Vector2i = Vector2i(1127, 196)
const HOLD_POS_115: Vector2i = Vector2i(1122, 189)
const SFX_BOSS_IN_113: int = 344
const SFX_BOSS_IN_115: int = 405
const HOLD_DURATION_TICKS: int = 100 # sub_7DC5E1 L817367: ++this[37] > 100
const SPRITE_STAGE_113: String = "Monster2nd/Effect_MonBossIn"          # strings.txt 0xC6A570 (aMonster2ndEffe_12, Drive OT)
const SPRITE_STAGE_115: String = "Monster2nd/Effect_MonBossIn_SandKing" # strings.txt 0xC6A58C (aMonster2ndEffe_11, Drive OT)

var stage_type: int = STAGE_TYPE_113 # this[38]
var hold_ticks: int = 0              # this[37] (+148)
var last_sfx_id: int = -1


# @orig_method: 0x007DC571 CGOMonS2BossIn::CGOMonS2BossIn
# @c_ref: ca_part1.c:sub_7DC571 (L817339); dtor is sub_7DC5B6 (L817350).
func _init(p_stage_type: int = STAGE_TYPE_113) -> void:
	stage_type = p_stage_type
	hold_ticks = 0
	last_sfx_id = -1
	do_not_repeat_flag = 1
	set_valid(false)


# @orig_method: 0x007DC98A CGOMonS2BossIn::PlayBossIn
# @c_ref: ca_part1.c:sub_7DC98A (L817611-817628)
func play_boss_in() -> void:
	hold_ticks = 0
	if stage_type == STAGE_TYPE_113:
		bind_template(SPRITE_STAGE_113, -1, [])
		set_pos(START_POS_113.x, START_POS_113.y)
		last_sfx_id = SFX_BOSS_IN_113
	elif stage_type == STAGE_TYPE_115:
		bind_template(SPRITE_STAGE_115, -1, [])
		set_pos(START_POS_115.x, START_POS_115.y)
		last_sfx_id = SFX_BOSS_IN_115
	set_state_and_reset(0)
	set_valid(true)


# @orig_method: 0x007DC5E1 CGOMonS2BossIn::Update
# @c_ref: ca_part1.c:sub_7DC5E1 (L817358-817384)
func step_banner(anim_finished_override: bool = false) -> bool:
	if not is_valid:
		return false
	var anim_res: int = step_anim()
	if state == 0:
		# ca_part1.c:sub_7DC5E1 checks v2 = sub_58DF45(this); ... else if ( v2 == 2 )
		var anim_done: bool = anim_finished_override or anim_res == 2 or anim_res == GameObject.ANIM_FINISHED
		if anim_done:
			if stage_type == STAGE_TYPE_113:
				set_pos(HOLD_POS_113.x, HOLD_POS_113.y)
			elif stage_type == STAGE_TYPE_115:
				set_pos(HOLD_POS_115.x, HOLD_POS_115.y)
			set_state_and_reset(1)
	elif state == 1:
		hold_ticks += 1
		if hold_ticks > HOLD_DURATION_TICKS:
			set_valid(false)
	return is_valid
