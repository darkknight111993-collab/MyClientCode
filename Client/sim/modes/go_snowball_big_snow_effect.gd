# @orig_class: CGOSnowBallBigSnowEffect
# @c_ref: code_0146.c:sub_5763D7 (L221-257 ctor -> CGOBomberEffect::sub_576189), code_0145.c:sub_5757E8 (L1665 dtor -> sub_488B8E), sub_575813 (thunk), sub_575E44 (scalar dtor)
# @status: done
class_name GOSnowBallBigSnowEffect
extends GOBomberEffect

const SPRITE_TEMPLATE: String = "Game/SnowBallBigSnow" # ObjectTable id=466 (0=Get, 1=Use, 2=UseBig), strings.txt 0xC2F6E0 (Drive OT=True)
const SFX_STATE_0: int = 339 # code_0146.c:252 / ca_part1.c:309065
const SFX_STATE_1: int = 340 # code_0146.c:239 / ca_part1.c:309052
const SFX_STATE_2: int = 517 # code_0146.c:243 / ca_part1.c:309056

var effect_state: int = 0
var pending_sfx_id: int = SFX_STATE_0
var remaining_ticks: int = 24
var power_scale: int = 2


# @orig_method: 0x005763D7 CGOSnowBallBigSnowEffect::CGOSnowBallBigSnowEffect
func _init(p_owner: GameObject = null, p_state: int = 0, p_sound_man: SoundManRenew = null) -> void:
	super._init(p_owner, SPRITE_TEMPLATE, false)
	remaining_ticks = 24
	power_scale = 2
	do_not_repeat_flag = 1
	bind_template(SPRITE_TEMPLATE, -1, [])
	effect_state = p_state
	set_state_and_reset(p_state) # sub_58D3E9(this, a3) at code_0146.c:234 / ca_part1.c:309047
	if effect_state == 0:
		pending_sfx_id = SFX_STATE_0
	elif effect_state == 1:
		pending_sfx_id = SFX_STATE_1
	elif effect_state == 2:
		pending_sfx_id = SFX_STATE_2
	else:
		pending_sfx_id = -1
	if p_sound_man != null:
		p_sound_man.play_wave_id(pending_sfx_id, false, 0) # sub_6734D5(dword_E6083C, v4, 0, 0) at code_0146.c:254


# Helper for mode/test playback (not a standalone C method; previously mis-anchored to ctor 0x005763D7).
func play_at(x: int, y: int, ttl_ticks: int = 24) -> void:
	set_pos(x, y)
	remaining_ticks = maxi(ttl_ticks, 1)
	set_valid(true)
	sync_last_update_pos()
	set_state_and_reset(1)


func step_effect() -> bool:
	if not is_valid:
		return false
	step_anim()
	remaining_ticks -= 1
	if remaining_ticks <= 0:
		set_valid(false)
	return is_valid
