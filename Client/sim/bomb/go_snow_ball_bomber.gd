# @orig_class: CGOSnowBallBomber
# @status: done
class_name GOSnowBallBomber
extends GOGameBomber

var game_mode: int = GameplayEnums.EGameMode.MODE_SNOWBALL_FIGHT

const SNOWBALL_MOTION_A: int = 335
const SNOWBALL_MOTION_B: int = 337

var snowball_charge_state: int = 0
var snowball_hp: int = 100
var snowball_max_hp: int = 100
var fast_cast_active: bool = false
var primary_motion_id: int = SNOWBALL_MOTION_A
var secondary_motion_id: int = SNOWBALL_MOTION_B
var skill_timers_ms: Array[int] = [-1, -1, -1]
var snowball_kills: int = 0
var hp_effect: GOSnowBomberHpEffect = null


# @orig_method: 0x007CFAF0 CGOSnowBallBomber::CGOSnowBallBomber
func _init(p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init(p_stage, p_ctx)
	snowball_charge_state = 0
	snowball_hp = 100
	snowball_max_hp = 100
	fast_cast_active = false
	primary_motion_id = SNOWBALL_MOTION_A
	secondary_motion_id = SNOWBALL_MOTION_B
	skill_timers_ms = [-1, -1, -1]
	hp_effect = GOSnowBomberHpEffect.new()
	hp_effect.set_hp(snowball_hp, snowball_max_hp)


# @orig_method: 0x007CF8C3 CGOSnowBallBomber::~CGOSnowBallBomber
func dispose() -> void:
	fast_cast_active = false
	snowball_charge_state = 0
	skill_timers_ms = [-1, -1, -1]


func on_snowball_hit(damage: int) -> bool:
	if damage <= 0:
		return false
	snowball_hp = maxi(snowball_hp - damage, 0)
	if hp_effect != null:
		hp_effect.set_hp(snowball_hp, snowball_max_hp)
	return snowball_hp == 0


func set_fast_cast(enabled: bool) -> void:
	fast_cast_active = enabled


func update_snowball_timers(delta_ms: int) -> void:
	if delta_ms <= 0:
		return
	for i: int in range(skill_timers_ms.size()):
		if skill_timers_ms[i] > 0:
			skill_timers_ms[i] = maxi(skill_timers_ms[i] - delta_ms, 0)


func step_anim() -> int:
	update_snowball_timers(GameObject.TICK_MS)
	if hp_effect != null:
		hp_effect.set_hp(snowball_hp, snowball_max_hp)
		hp_effect.update(GameObject.TICK_MS)
	return super.step_anim()


func get_mode_render_extras() -> Dictionary:
	return {
		"mode_kind": "snowball",
		"snow_hp": snowball_hp,
		"snow_max_hp": snowball_max_hp,
		"snow_kills": snowball_kills,
	}
