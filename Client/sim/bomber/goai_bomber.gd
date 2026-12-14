# @orig_class: CGOAIBomber
# @status: done
class_name GOAIBomber
extends GOGameBomber

# Binary RTTI is CGOAIBattleBomber (0x0078727A, vtable 0x00C6040C).
const EMOTE_THROTTLE_MS: int = 166 # 0xA6
const PACKET_AI_EMOTE: int = 165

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
func _init(p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init(p_stage, p_ctx)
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
