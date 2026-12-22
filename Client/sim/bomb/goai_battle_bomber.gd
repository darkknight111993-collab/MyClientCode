# @orig_class: CGOAIBattleBomber
# @c_ref: 0x0078727A, vtable 0x00C6040C (factory case 11 in sub_576FCD)
# @status: done
class_name GOAIBattleBomber
extends GOGameBomber

const DEFAULT_AI_THINK_INTERVAL: int = 16
const EMOTE_THROTTLE_MS: int = 166 # 0xA6
const PACKET_AI_EMOTE: int = 165

var game_mode: int = GameplayEnums.EGameMode.MODE_AI_BATTLE

var ai_mode_flags: int = 0
var ai_difficulty: int = 0
var ai_target_id: int = -1
var ai_controller_state: int = 0
var ai_think_interval: int = DEFAULT_AI_THINK_INTERVAL
var ai_think_accumulator: int = 0
var ai_decision_timer_ms: int = 0

var ai_state_flags: int = 0
var fade_ticks: int = 0
var ai_cooldown: int = 0
var last_emote_tick_ms: int = 0
var extra_overlay: GameObject = null
var ai_controller: RefCounted = null
var ai_think_timer: int = 0
var emote_table_mode: int = 16
var ai_sub_mode: int = 0
var fade_alpha: int = 255
var emitted_emote_packets: Array[Dictionary] = []


# @orig_method: 0x0078727A CGOAIBattleBomber::CGOAIBattleBomber
func _init(p_controller_state: int = 0, p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init(p_stage, p_ctx)
	ai_mode_flags = 0
	ai_difficulty = 0
	ai_target_id = -1
	ai_controller_state = p_controller_state
	ai_think_interval = DEFAULT_AI_THINK_INTERVAL
	ai_think_accumulator = 0
	ai_decision_timer_ms = 0
	ai_state_flags = 0
	fade_ticks = 0
	ai_cooldown = 0
	last_emote_tick_ms = 0
	extra_overlay = null
	ai_controller = null
	ai_think_timer = 0
	emote_table_mode = 16
	ai_sub_mode = 0
	fade_alpha = 255
	emitted_emote_packets.clear()


# @orig_method: 0x00786F97 CGOAIBattleBomber::~CGOAIBattleBomber
func dispose() -> void:
	ai_target_id = -1
	ai_controller_state = 0
	ai_decision_timer_ms = 0
	ai_controller = null
	extra_overlay = null
	emitted_emote_packets.clear()


func tick_ai(delta_ms: int) -> bool:
	if delta_ms <= 0:
		return false
	ai_decision_timer_ms += delta_ms
	ai_think_accumulator += delta_ms
	if ai_think_accumulator >= ai_think_interval:
		ai_think_accumulator -= ai_think_interval
		return true
	return false


func set_ai_target(target_id: int) -> void:
	ai_target_id = target_id


# @orig_method: 0x00786A9D CGOAIBattleBomber::StepAnim
func step_anim() -> int:
	ai_think_timer = s32(ai_think_timer + 1)
	if is_valid:
		if ai_cooldown > 0:
			ai_cooldown = s32(ai_cooldown - 1)
		if fade_ticks > 0:
			fade_ticks = s32(fade_ticks - 1)
			if fade_ticks > 0:
				fade_alpha = int((255 * fade_ticks) / 100)
			else:
				fade_alpha = 0
				set_valid(false)
	if extra_overlay != null and extra_overlay.is_valid:
		extra_overlay.step_anim()
	if ai_controller != null and ai_controller.has_method("step"):
		ai_controller.call("step", self)
	return super.step_anim()


# @orig_method: 0x00786B27 CGOAIBattleBomber::SendEmotePacket
func send_emote_packet(
	player_slot: int,
	local_slot: int,
	emote_id: int,
	now_ms: int,
	resolved_anim_id: int = 0
) -> bool:
	if is_normal_alive() or not is_popped:
		return false
	if emote_table_mode != 16 and emote_table_mode != 32:
		return false
	if resolved_anim_id == -1:
		return false
	if player_slot == local_slot:
		var now_u32: int = u32(now_ms)
		if last_emote_tick_ms != 0 and u32(now_u32 - last_emote_tick_ms) < EMOTE_THROTTLE_MS:
			return false
		last_emote_tick_ms = now_u32
	emitted_emote_packets.append({
		"opcode": PACKET_AI_EMOTE,
		"slot": player_slot,
		"emote_id": emote_id,
		"anim_id": resolved_anim_id,
	})
	return true


func get_mode_render_extras() -> Dictionary:
	return {
		"mode_kind": "ai_battle",
		"is_ai_bomber": true,
		"fade_alpha": fade_alpha,
	}


# @orig_method: 0x00786614 CGOAIBattleBomber::Draw
func get_render_state(elapsed_ms: int = 0) -> Dictionary:
	var rs: Dictionary = super.get_render_state(elapsed_ms)
	rs["fade_alpha"] = fade_alpha
	return rs
