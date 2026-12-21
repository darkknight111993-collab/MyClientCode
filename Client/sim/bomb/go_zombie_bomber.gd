# @orig_class: CGOZombieBomber
# @status: done
class_name GOZombieBomber
extends GOGameBomber

var cur_state: ZombieBomberState = null
var states: Array[ZombieBomberState] = []
var role_flag_a: int = 1
var role_flag_b: int = 0

var eff_liquid_medicine: GameObject = null
var eff_directional: GameObject = null
var eff_infection: GameObject = null
var eff_seed_zombie: GameObject = null

var counter_a: int = 0
var counter_b: int = 1
var step_counter: int = 0
var timer_primary_ms: int = 0
var timer_aux_a_ms: int = 0
var timer_aux_b_ms: int = 0


# @orig_method: 0x007AB992 CGOZombieBomber::CGOZombieBomber
func _init(p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init(p_stage, p_ctx)
	states = [
		ZombieBomberState.new(self, ZombieBomberState.ROLE_HUMAN),
		ZombieBomberState.new(self, ZombieBomberState.ROLE_INFECTEE),
		ZombieBomberState.new(self, ZombieBomberState.ROLE_ZOMBIE),
		ZombieBomberState.new(self, ZombieBomberState.ROLE_SEED_ZOMBIE),
	]
	cur_state = states[0]
	role_flag_a = 1
	role_flag_b = 0
	eff_liquid_medicine = GameObject.new()
	eff_liquid_medicine.set_valid(false)
	eff_directional = GameObject.new()
	eff_directional.set_valid(false)
	eff_infection = GameObject.new()
	eff_infection.set_valid(false)
	eff_seed_zombie = GameObject.new()
	eff_seed_zombie.set_valid(false)
	counter_a = 0
	counter_b = 1
	step_counter = 0


# @c_ref: ca_part1.c:773407 (sub_597432(41) -> Z01_A, hide/reset human costumes sub_58E9B5/sub_593F9F)
const ZOMBIE_CHAR_ID: int = 41
var _human_char_id_backup: int = -1


func set_role_state(role_idx: int) -> bool:
	if role_idx < 0 or role_idx >= states.size():
		return false
	cur_state = states[role_idx]
	role_flag_a = 1 if role_idx == ZombieBomberState.ROLE_HUMAN else 0
	role_flag_b = 1 if role_idx != ZombieBomberState.ROLE_HUMAN else 0
	if role_idx == ZombieBomberState.ROLE_SEED_ZOMBIE and eff_seed_zombie != null:
		eff_seed_zombie.bind_template("Game/ZombieSeedEffect")
		eff_seed_zombie.set_pos(pos_x, pos_y)
		eff_seed_zombie.set_valid(true)
	elif role_idx == ZombieBomberState.ROLE_ZOMBIE and eff_infection != null:
		eff_infection.bind_template("Game/ZombieInfectionEffect_Transform")
		eff_infection.set_pos(pos_x, pos_y)
		eff_infection.set_valid(true)
	elif role_idx == ZombieBomberState.ROLE_HUMAN:
		if eff_seed_zombie != null:
			eff_seed_zombie.set_valid(false)
		if eff_infection != null:
			eff_infection.set_valid(false)
	if role_idx != ZombieBomberState.ROLE_HUMAN:
		if _human_char_id_backup < 0:
			_human_char_id_backup = char_id
		stop_emotion()
		clear_avatar_deco_slots()
		if char_decorator_set != null:
			char_decorator_set.enabled = false
		avatar_char_id = ZOMBIE_CHAR_ID
	else:
		if char_decorator_set != null:
			char_decorator_set.enabled = true
		if _human_char_id_backup >= 0:
			avatar_char_id = _human_char_id_backup
	return true


func should_hide_costumes() -> bool:
	var role_idx: int = cur_state.role_index if cur_state != null else ZombieBomberState.ROLE_HUMAN
	return role_idx != ZombieBomberState.ROLE_HUMAN


func get_mode_render_extras() -> Dictionary:
	var role_idx: int = cur_state.role_index if cur_state != null else ZombieBomberState.ROLE_HUMAN
	var is_zom: bool = role_idx != ZombieBomberState.ROLE_HUMAN or int(buff_timers.get("zombie_role", 0)) > 0
	return {
		"mode_kind": "zombie",
		"is_zombie": is_zom,
		"zombie_role": role_idx,
		"hide_costumes": should_hide_costumes(),
	}


# @orig_method: 0x007ABBF9 CGOZombieBomber::StepAnim
func step_anim() -> int:
	step_counter = s32(step_counter + 1)
	if cur_state != null:
		cur_state.update()
	if eff_liquid_medicine != null and eff_liquid_medicine.is_valid:
		eff_liquid_medicine.step_anim()
	if eff_directional != null and eff_directional.is_valid:
		eff_directional.step_anim()
	if eff_infection != null and eff_infection.is_valid:
		eff_infection.step_anim()
	if eff_seed_zombie != null and eff_seed_zombie.is_valid:
		eff_seed_zombie.step_anim()
	if timer_primary_ms > 0:
		timer_primary_ms = maxi(0, timer_primary_ms - GameObject.TICK_MS)
	if timer_aux_a_ms > 0:
		timer_aux_a_ms = maxi(0, timer_aux_a_ms - GameObject.TICK_MS)
	if timer_aux_b_ms > 0:
		timer_aux_b_ms = maxi(0, timer_aux_b_ms - GameObject.TICK_MS)
	return super.step_anim()


# @orig_method: 0x007AB305 CGOZombieBomber::Render
func get_render_state(elapsed_ms: int = 0) -> Dictionary:
	var rs: Dictionary = super.get_render_state(elapsed_ms)
	var active_effect: String = ""
	var effect_template: String = ""
	var effect_pos: Vector2i = Vector2i(pos_x, pos_y)
	if eff_liquid_medicine != null and eff_liquid_medicine.is_valid:
		active_effect = "liquid_medicine"
		effect_template = "Game/ZombieImg"
	elif eff_directional != null and eff_directional.is_valid:
		if state != 2:
			active_effect = "directional"
			effect_template = "Game/ZombieInfectionEffect_Ing"
			if state == 12 or state == 20:
				effect_pos.x = s32(pos_x - 10)
			elif state == 14 or state == 22:
				effect_pos.x = s32(pos_x + 10)
	elif eff_infection != null and eff_infection.is_valid:
		active_effect = "infection"
		effect_template = "Game/ZombieInfectionEffect_Transform"
	elif eff_seed_zombie != null and eff_seed_zombie.is_valid:
		effect_template = "Game/ZombieSeedEffect"
	rs["active_zombie_effect"] = active_effect
	rs["zombie_effect_template"] = effect_template
	rs["zombie_effect_pos"] = effect_pos
	rs["seed_zombie_effect_visible"] = eff_seed_zombie != null and eff_seed_zombie.is_valid
	return rs
