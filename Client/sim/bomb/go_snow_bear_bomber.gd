# @orig_class: CGOSnowBearBomber
# @status: done
class_name GOSnowBearBomber
extends GOGameBomber

var game_mode: int = GameplayEnums.EGameMode.MODE_SNOWBALL_FIGHT

const SNOWBEAR_MOTION_A: int = 335

var bear_charge_state: int = 0
var bear_hp: int = 150
var bear_max_hp: int = 150
var bear_rage_gauge: int = 0
var bear_fast_cast_active: bool = false
var primary_motion_id: int = SNOWBEAR_MOTION_A
var skill_timers_ms: Array[int] = [-1, -1, -1]
var hp_effect: GOSnowBomberHpEffect = null


# @orig_method: 0x00447D36 CGOSnowBearBomber::CGOSnowBearBomber
func _init(p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init(p_stage, p_ctx)
	bear_charge_state = 0
	bear_hp = 150
	bear_max_hp = 150
	bear_rage_gauge = 0
	bear_fast_cast_active = false
	primary_motion_id = SNOWBEAR_MOTION_A
	skill_timers_ms = [-1, -1, -1]
	hp_effect = GOSnowBomberHpEffect.new()
	hp_effect.set_hp(bear_hp, bear_max_hp)


# @orig_method: 0x00447ACE CGOSnowBearBomber::~CGOSnowBearBomber
func dispose() -> void:
	bear_fast_cast_active = false
	bear_charge_state = 0
	bear_rage_gauge = 0
	skill_timers_ms = [-1, -1, -1]


func apply_bear_damage(damage: int) -> bool:
	if damage <= 0:
		return false
	bear_hp = maxi(bear_hp - damage, 0)
	bear_rage_gauge = clampi(bear_rage_gauge + damage, 0, 100)
	if hp_effect != null:
		hp_effect.set_hp(bear_hp, bear_max_hp)
	return bear_hp == 0


func update_bear_timers(delta_ms: int) -> void:
	if delta_ms <= 0:
		return
	for i: int in range(skill_timers_ms.size()):
		if skill_timers_ms[i] > 0:
			skill_timers_ms[i] = maxi(skill_timers_ms[i] - delta_ms, 0)


func step_anim() -> int:
	update_bear_timers(GameObject.TICK_MS)
	if hp_effect != null:
		hp_effect.set_hp(bear_hp, bear_max_hp)
		hp_effect.update(GameObject.TICK_MS)
	return super.step_anim()


func get_mode_render_extras() -> Dictionary:
	return {
		"mode_kind": "snowbear",
		"snow_hp": bear_hp,
		"snow_max_hp": bear_max_hp,
		"bear_rage": bear_rage_gauge,
	}
