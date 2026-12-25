# @orig_class: CGOSnowBallBomber
# @c_ref: ca_part1.c:sub_7CFAF0, sub_7CF8C3
# @status: done
class_name GOSnowBallBomber
extends GOGameBomber

## Verified constants from CGOSnowBallBomber::CGOSnowBallBomber (sub_7CFAF0):
## - sub_413F32(this + 3152, 3) -> initial charge/life count = 3
## - sub_57864A(this + 322, 5)  -> snowball action mode = 5
## - this+3233 -> CGameObject("Game/SnowBallArrow", valid=true) (0x00C15E90)
## - this+3269 -> CGameObject("Game/SnowBallArrowSensor", valid=false) (0x00C15E74)
## - this[2592] = 335, this[2593] = 337 -> snowball motion IDs

const SNOWBALL_INITIAL_CHARGES: int = 3
const SNOWBALL_ACTION_MODE: int = 5
const SNOWBALL_MOTION_A: int = 335
const SNOWBALL_MOTION_B: int = 337
const SNOWBALL_ARROW_TEMPLATE: String = "Game/SnowBallArrow"
const SNOWBALL_ARROW_SENSOR_TEMPLATE: String = "Game/SnowBallArrowSensor"

var game_mode: int = GameplayEnums.EGameMode.MODE_SNOWBALL_FIGHT
var snow_charges: int = SNOWBALL_INITIAL_CHARGES  # this+3152 (protected int = 3)
var snow_action_mode: int = SNOWBALL_ACTION_MODE  # sub_57864A(this + 322, 5)
var primary_motion_id: int = SNOWBALL_MOTION_A    # this[2592] = 335
var secondary_motion_id: int = SNOWBALL_MOTION_B  # this[2593] = 337
var snow_arrow_obj: GameObject = null             # this+3233
var snow_arrow_sensor_obj: GameObject = null      # this+3269
var hp_effect: GOSnowBomberHpEffect = null        # Runtime HP gauge companion
var snow_hp: int = 100                            # Runtime adapter for match_controller.gd:2944
var snow_max_hp: int = 100


# @orig_method: 0x007CFAF0 CGOSnowBallBomber::CGOSnowBallBomber
func _init(p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init(p_stage, p_ctx)
	snow_charges = SNOWBALL_INITIAL_CHARGES
	snow_action_mode = SNOWBALL_ACTION_MODE
	primary_motion_id = SNOWBALL_MOTION_A
	secondary_motion_id = SNOWBALL_MOTION_B
	snow_arrow_obj = GameObject.new()
	snow_arrow_obj.bind_template(SNOWBALL_ARROW_TEMPLATE, -1, [])
	snow_arrow_obj.set_valid(true)
	snow_arrow_sensor_obj = GameObject.new()
	snow_arrow_sensor_obj.bind_template(SNOWBALL_ARROW_SENSOR_TEMPLATE, -1, [])
	snow_arrow_sensor_obj.set_valid(false)
	snow_hp = 100
	snow_max_hp = 100
	hp_effect = GOSnowBomberHpEffect.new()
	hp_effect.set_hp(snow_hp, snow_max_hp)


# @orig_method: 0x007CF8C3 CGOSnowBallBomber::~CGOSnowBallBomber
func dispose() -> void:
	if snow_arrow_obj != null:
		snow_arrow_obj.set_valid(false)
	if snow_arrow_sensor_obj != null:
		snow_arrow_sensor_obj.set_valid(false)
	if hp_effect != null:
		hp_effect.dispose()


# Runtime adapter for Client/sim/runtime/match_controller.gd:2944
func on_snowball_hit(damage: int) -> bool:
	snow_hp = maxi(snow_hp - maxi(damage, 0), 0)
	if hp_effect != null:
		hp_effect.set_hp(snow_hp, snow_max_hp)
	return snow_hp <= 0


func get_mode_render_extras() -> Dictionary:
	return {
		"mode_kind": "snowball",
		"snow_charges": snow_charges,
		"primary_motion_id": primary_motion_id,
		"secondary_motion_id": secondary_motion_id,
		"snow_arrow_visible": snow_arrow_obj != null and snow_arrow_obj.is_valid,
		"snow_arrow_sensor_visible": snow_arrow_sensor_obj != null and snow_arrow_sensor_obj.is_valid,
	}
