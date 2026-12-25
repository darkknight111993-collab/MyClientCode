# @orig_class: CGOIamBossBigBombEffect
# @c_ref: code_0146.c:sub_576470 (L261-289 ctor -> CGOBomberEffect::sub_576189), code_0145.c:sub_57581B (L1681 dtor -> sub_488B8E), sub_575846 (thunk), sub_575E63 (scalar dtor)
# @status: done
class_name GOIamBossBigBombEffect
extends GOBomberEffect

# Verified 1-to-1 RTTI/vftable/dtor/ctor alignment across 14 consecutive classes (0xE2D1AC..0xE2D3B0):
#   0xE2D1AC CGOSnowBallBigSnowEffect        -> dtor sub_5757E8, this[2]=off_C2E678,    ctor sub_5763D7
#   0xE2D1D4 CGOIamBossBigBombEffect         -> dtor sub_57581B, this[2]=loc_C2E707+5,  ctor sub_576470 (*this=off_C2E714)
#   0xE2D1FC CGOMonS2SkillThrowNuclearEffect -> dtor sub_57584E, this[2]=off_C2E79C,    ctor sub_5764FF
# Note: sub_576470 has 0 direct callers in ca_part1.c, ca_part2.c, and Drive calls.txt (unreferenced subclass).
const SPRITE_TEMPLATE: String = "Game/SnowBallBigSnow" # ObjectTable id=466 (0=Get, 1=Use, 2=UseBig), strings.txt 0xC2F6E0 (Drive OT=True)
const SFX_STATE_0: int = 339 # code_0146.c:284 / ca_part1.c:309098
const SFX_STATE_1: int = 340 # code_0146.c:278 / ca_part1.c:309092

var effect_state: int = 0
var pending_sfx_id: int = SFX_STATE_0


# @orig_method: 0x00576470 CGOIamBossBigBombEffect::CGOIamBossBigBombEffect
func _init(p_owner: GameObject = null, p_state: int = 0, p_sound_man: SoundManRenew = null) -> void:
	super._init(p_owner, SPRITE_TEMPLATE, false)
	effect_state = p_state
	set_state_and_reset(p_state) # sub_58D3E9(this, a3) at code_0146.c:274 / ca_part1.c:309088
	if effect_state == 0:
		pending_sfx_id = SFX_STATE_0
	elif effect_state == 1:
		pending_sfx_id = SFX_STATE_1
	else:
		pending_sfx_id = -1
	if p_sound_man != null:
		p_sound_man.play_wave_id(pending_sfx_id, false, 0) # sub_6734D5(dword_E6083C, v4, 0, 0) at code_0146.c:286
