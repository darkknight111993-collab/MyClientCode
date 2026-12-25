# @orig_class: CGOMonGameBomber
# @c_ref: ca_part1.c:sub_7B5887, sub_7B5910, sub_7B5994, sub_7B59B7, sub_7B5A3E, sub_7B5A75
# @status: done
class_name GOMonGameBomber
extends GOGameBomber

## CGOMonGameBomber extends CGOGameBomber with an embedded revive/protection helper at this+3150
## (ctor sub_7EE6D3, dtor sub_7EE6B2, step sub_7EE84D, reset sub_7EE672, query sub_7EE653).

var game_mode: int = GameplayEnums.EGameMode.MODE_MONSTER
var mon_helper_active: bool = false  # this+3150 state (sub_7EE653 / sub_7EE672)
var mon_helper_ticks: int = 0        # this+3150 timer (stepped by sub_7EE84D in sub_7B5994)


# @orig_method: 0x007B5887 CGOMonGameBomber::CGOMonGameBomber
func _init(p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init(p_stage, p_ctx)
	mon_helper_active = false
	mon_helper_ticks = 0


# @orig_method: 0x007B5910 CGOMonGameBomber::~CGOMonGameBomber
func dispose() -> void:
	mon_helper_active = false
	mon_helper_ticks = 0


# @orig_method: 0x007B5994 CGOMonGameBomber::StepAnim
func step_anim() -> int:
	if mon_helper_ticks > 0:
		mon_helper_ticks -= 1
		if mon_helper_ticks <= 0:
			mon_helper_active = false
	return super.step_anim()


# @orig_method: 0x007B5A3E CGOMonGameBomber::ResetMonsterState
func reset_monster_state() -> void:
	mon_helper_active = false
	mon_helper_ticks = 0


# @orig_method: 0x007B5A75 CGOMonGameBomber::CanBeTargeted
## Returns is_valid && is_normal_alive && !mon_helper_active (mirrors sub_7B5A75 guard).
func can_be_targeted(is_invuln: bool = false, is_shield: bool = false) -> bool:
	return is_valid and is_normal_alive() and not is_invuln and not is_shield and not mon_helper_active
