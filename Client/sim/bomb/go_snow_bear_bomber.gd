# @orig_class: CGOSnowBearBomber
# @c_ref: ca_part1.c:sub_447D36, sub_447ACE
# @status: done
class_name GOSnowBearBomber
extends GOGameBomber

## Verified constants from CGOSnowBearBomber::CGOSnowBearBomber (sub_447D36):
## - sub_413F32(this + 3152, 3) -> initial charge/life count = 3
## - sub_57864A(3)              -> snowbear action mode = 3
## - this+3233 -> CGameObject("Game/SnowBallArrow", valid=true) (0x00C15E90)
## - this+3269 -> CGameObject("Game/SnowBallArrowSensor", valid=false) (0x00C15E74)
## - this[2592] = 335, this[2593] = 337 -> snowbear motion IDs
## - embeds sub_7EE6D3 monster revive/protection helper at tail (destroyed by sub_7EE6B2)

const SNOWBEAR_INITIAL_CHARGES: int = 3
const SNOWBEAR_ACTION_MODE: int = 3
const SNOWBEAR_MOTION_A: int = 335
const SNOWBEAR_MOTION_B: int = 337
const SNOWBALL_ARROW_TEMPLATE: String = "Game/SnowBallArrow"
const SNOWBALL_ARROW_SENSOR_TEMPLATE: String = "Game/SnowBallArrowSensor"

var game_mode: int = GameplayEnums.EGameMode.MODE_SNOWBALL_FIGHT
var snow_charges: int = SNOWBEAR_INITIAL_CHARGES  # this+3152 (protected int = 3)
var snow_action_mode: int = SNOWBEAR_ACTION_MODE  # sub_57864A(3)
var primary_motion_id: int = SNOWBEAR_MOTION_A    # this[2592] = 335
var secondary_motion_id: int = SNOWBEAR_MOTION_B  # this[2593] = 337
var snow_arrow_obj: GameObject = null             # this+3233
var snow_arrow_sensor_obj: GameObject = null      # this+3269
var mon_helper_active: bool = false               # sub_7EE6D3 / sub_7EE6B2 helper
var hp_effect: GOSnowBomberHpEffect = null
var bear_hp: int = 150                            # Runtime adapter for match_controller.gd:2942
var bear_max_hp: int = 150


# @orig_method: 0x00447D36 CGOSnowBearBomber::CGOSnowBearBomber
func _init(p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init(p_stage, p_ctx)
	snow_charges = SNOWBEAR_INITIAL_CHARGES
	snow_action_mode = SNOWBEAR_ACTION_MODE
	primary_motion_id = SNOWBEAR_MOTION_A
	secondary_motion_id = SNOWBEAR_MOTION_B
	snow_arrow_obj = GameObject.new()
	snow_arrow_obj.bind_template(SNOWBALL_ARROW_TEMPLATE, -1, [])
	snow_arrow_obj.set_valid(true)
	snow_arrow_sensor_obj = GameObject.new()
	snow_arrow_sensor_obj.bind_template(SNOWBALL_ARROW_SENSOR_TEMPLATE, -1, [])
	snow_arrow_sensor_obj.set_valid(false)
	mon_helper_active = false
	bear_hp = 150
	bear_max_hp = 150
	hp_effect = GOSnowBomberHpEffect.new()
	hp_effect.set_hp(bear_hp, bear_max_hp)


# @orig_method: 0x00447ACE CGOSnowBearBomber::~CGOSnowBearBomber
func dispose() -> void:
	mon_helper_active = false
	if snow_arrow_obj != null:
		snow_arrow_obj.set_valid(false)
	if snow_arrow_sensor_obj != null:
		snow_arrow_sensor_obj.set_valid(false)
	if hp_effect != null:
		hp_effect.dispose()


# Runtime adapter for Client/sim/runtime/match_controller.gd:2942
func apply_bear_damage(damage: int) -> bool:
	bear_hp = maxi(bear_hp - maxi(damage, 0), 0)
	if hp_effect != null:
		hp_effect.set_hp(bear_hp, bear_max_hp)
	return bear_hp <= 0


func get_mode_render_extras() -> Dictionary:
	return {
		"mode_kind": "snowbear",
		"snow_charges": snow_charges,
		"primary_motion_id": primary_motion_id,
		"secondary_motion_id": secondary_motion_id,
		"snow_arrow_visible": snow_arrow_obj != null and snow_arrow_obj.is_valid,
		"snow_arrow_sensor_visible": snow_arrow_sensor_obj != null and snow_arrow_sensor_obj.is_valid,
	}
