# @orig_class: CGOTimebombBomber
# @status: done
class_name GOTimebombBomber
extends GOGameBomber

const PHASE_NONE: int = 0
const PHASE_ACQUIRED: int = 1
const PHASE_PASSABLE: int = 2
const PHASE_WARNING: int = 3
const PHASE_DETONATING: int = 4

const PHASE_1_DURATION_MS: int = 1000
const PHASE_3_REMAINING_THRESHOLD_MS: int = 1000
const PHASE_DETONATE_LIMIT_MS: int = 5000
const PHASE_EXPLODE_LIMIT_MS: int = 5500

const SFX_TIMEBOMB_LOOP: int = 161
const SFX_TIMEBOMB_EXPLODE: int = 162
const PACKET_OP_TIMEBOMB: int = 156

const PASS_RECT_OFFSET_X: int = -32
const PASS_RECT_OFFSET_Y: int = -14
const PASS_RECT_W: int = 64
const PASS_RECT_H: int = 28
const MOUNTED_ROULETTE_Y_SHIFT: int = -25

const INDICATOR_TEMPLATE: String = "Game/TimebombIndicator"
const ROULETTE_TEMPLATE: String = "Game/TimebombRoulette"

var sensor_trigger: SensorTrigger = SensorTrigger.new(2)
var tb_phase: int = PHASE_NONE
var prev_tb_phase: int = PHASE_NONE
var last_sensor_x: int = 0
var last_sensor_y: int = 0
var acquire_remaining_ms: int = 0

var saved_speed: int = 5
var saved_bomb_max: int = 1
var saved_bomb_power: int = 1
var bomb_loop_sfx_id: int = -1
var roulette_active: bool = false
var roulette_highlighted: bool = false
var indicator_warning: bool = false
var modified_costume_key: String = ""
var is_local_player: bool = true

var roulette_obj: GameObject = null
var timebomb_display: GOTimebombDisplay = null
var emitted_tb_packets: Array[Dictionary] = []


static func u32(v: int) -> int:
	return v & 0xFFFFFFFF


# @orig_method: 0x0074E3BD CGOTimebombBomber::CGOTimebombBomber
func _init(p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init(p_stage, p_ctx)
	sensor_trigger = SensorTrigger.new(2)
	tb_phase = PHASE_NONE
	prev_tb_phase = PHASE_NONE
	last_sensor_x = 0
	last_sensor_y = 0
	acquire_remaining_ms = 0
	saved_speed = base_speed
	saved_bomb_max = 1
	saved_bomb_power = 1
	bomb_loop_sfx_id = -1
	roulette_active = false
	roulette_highlighted = false
	indicator_warning = false
	modified_costume_key = ""
	roulette_obj = GameObject.new()
	roulette_obj.bind_template(ROULETTE_TEMPLATE)
	timebomb_display = GOTimebombDisplay.new()


# @orig_method: 0x0074DD4E CGOTimebombBomber::GetSensorPower
func get_sensor_power() -> int:
	return 2


func get_trigger_type() -> int:
	return sensor_trigger.get_trigger_type()


func set_roulette_active(p_active: bool) -> void:
	roulette_active = p_active


func set_roulette_highlighted(p_highlighted: bool) -> void:
	roulette_highlighted = p_highlighted


# @orig_method: 0x0074DD52 CGOTimebombBomber::IsAlive
func is_timebomb_alive() -> bool:
	return get_state() != 1 and not is_trapped


# @orig_method: 0x0074EBDA CGOTimebombBomber::ApplyModifiedCostume
func apply_modified_costume(base_key: String) -> String:
	modified_costume_key = "%s_modified" % base_key if not base_key.is_empty() else ""
	return modified_costume_key


# @orig_method: 0x0074E899 CGOTimebombBomber::AcquireTimebomb
func acquire_timebomb(remaining_ms: int, costume_base: String = "") -> void:
	saved_speed = base_speed
	base_speed = 1
	tb_phase = PHASE_ACQUIRED
	indicator_warning = false
	acquire_remaining_ms = u32(remaining_ms)
	bomb_loop_sfx_id = SFX_TIMEBOMB_LOOP
	emitted_sounds.append(SFX_TIMEBOMB_LOOP)
	if not costume_base.is_empty():
		apply_modified_costume(costume_base)


# @orig_method: 0x0074E943 CGOTimebombBomber::ClearTimebomb
func clear_timebomb() -> void:
	if tb_phase != PHASE_NONE:
		base_speed = saved_speed
	tb_phase = PHASE_NONE
	indicator_warning = false
	bomb_loop_sfx_id = -1
	modified_costume_key = ""


# @orig_method: 0x0074E76F CGOTimebombBomber::Detonate
func detonate() -> void:
	emitted_sounds.append(SFX_TIMEBOMB_EXPLODE)
	emitted_events.append({
		"type": "timebomb_detonate",
		"slot": player_slot,
		"pos": Vector2i(pos_x, pos_y),
	})
	if is_local_player:
		emitted_tb_packets.append({
			"opcode": PACKET_OP_TIMEBOMB,
			"sub_op": 4,
			"slot": player_slot,
		})


# @orig_method: 0x0074E9B9 CGOTimebombBomber::UpdateTimebombPhase
func update_timebomb_phase(remaining_ms: int) -> int:
	if tb_phase == PHASE_NONE:
		return tb_phase
	var elapsed_ms: int = (acquire_remaining_ms - u32(remaining_ms)) & 0xFFFFFFFF
	match tb_phase:
		PHASE_ACQUIRED:
			if elapsed_ms > PHASE_1_DURATION_MS:
				tb_phase = PHASE_PASSABLE
				base_speed = saved_speed
		PHASE_PASSABLE:
			if (PHASE_DETONATE_LIMIT_MS - elapsed_ms) < PHASE_3_REMAINING_THRESHOLD_MS:
				tb_phase = PHASE_WARNING
				indicator_warning = true
		PHASE_WARNING:
			if elapsed_ms > PHASE_DETONATE_LIMIT_MS:
				tb_phase = PHASE_DETONATING
		PHASE_DETONATING:
			if elapsed_ms > PHASE_EXPLODE_LIMIT_MS:
				detonate()
				clear_timebomb()
	return tb_phase


# @orig_method: 0x0074DF01 CGOTimebombBomber::CanPassTimebombTo
func can_pass_timebomb_to(other: GameObject) -> bool:
	if other == null:
		return false
	if tb_phase != PHASE_PASSABLE and tb_phase != PHASE_WARNING:
		return false
	var rect: Rect2i = Rect2i(pos_x + PASS_RECT_OFFSET_X, pos_y + PASS_RECT_OFFSET_Y, PASS_RECT_W, PASS_RECT_H)
	return rect.has_point(Vector2i(other.pos_x, other.pos_y))


# @orig_method: 0x0074EA6E CGOTimebombBomber::StepAnim
func step_anim() -> int:
	if tb_phase == PHASE_PASSABLE or tb_phase == PHASE_WARNING:
		last_sensor_x = pos_x
		last_sensor_y = pos_y
	prev_tb_phase = tb_phase
	if roulette_obj != null:
		roulette_obj.step_anim()
	return super.step_anim()


# @orig_method: 0x0074DCCB CGOTimebombBomber::RenderIndicator
func get_indicator_render_state() -> Dictionary:
	return {
		"visible": tb_phase == PHASE_ACQUIRED,
		"template": INDICATOR_TEMPLATE,
		"warning": indicator_warning,
		"pos": Vector2i(pos_x, pos_y),
	}


# @orig_method: 0x0074DF72 CGOTimebombBomber::RenderRoulette
func get_roulette_render_state() -> Dictionary:
	var show: bool = roulette_active and roulette_highlighted and is_timebomb_alive()
	var draw_y: int = pos_y + (MOUNTED_ROULETTE_Y_SHIFT if is_mounted_ship else 0)
	return {
		"visible": show,
		"template": ROULETTE_TEMPLATE,
		"pos": Vector2i(pos_x, draw_y),
	}


func get_mode_render_extras() -> Dictionary:
	return {
		"mode_kind": "timebomb",
		"has_timebomb": tb_phase != PHASE_NONE,
		"tb_phase": tb_phase,
		"indicator": get_indicator_render_state(),
		"roulette": get_roulette_render_state(),
	}


# @orig_method: 0x0074E059 CGOTimebombBomber::Render
func get_render_state(elapsed_ms: int = 0) -> Dictionary:
	return super.get_render_state(elapsed_ms)
