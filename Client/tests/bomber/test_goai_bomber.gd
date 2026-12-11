# @orig_class: CGOAIBomber
class_name TestGOAIBomber
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_ctor_fade_and_emote_throttle()
	return _failures


func _test_ctor_fade_and_emote_throttle() -> void:
	var ai := GOAIBomber.new()
	_expect_eq(ai is GOGameBomber, true, "ctor.extends_go_game_bomber")
	_expect_eq(ai.emote_table_mode, 16, "ctor.emote_table_mode_16")
	_expect_eq(ai.ai_sub_mode, 0, "ctor.ai_sub_mode_0")
	_expect_eq(ai.fade_ticks, 0, "ctor.fade_ticks_0")
	_expect_eq(ai.fade_alpha, 255, "ctor.fade_alpha_255")

	# Fade curve: fade_ticks=50 -> 49 -> alpha = int(255 * 49 / 100) = 124
	ai.set_valid(true)
	ai.ai_cooldown = 2
	ai.fade_ticks = 50
	ai.step_anim()
	_expect_eq(ai.ai_think_timer, 1, "step.think_timer_1")
	_expect_eq(ai.ai_cooldown, 1, "step.cooldown_dec_1")
	_expect_eq(ai.fade_ticks, 49, "step.fade_ticks_49")
	_expect_eq(ai.fade_alpha, 124, "step.fade_alpha_124")
	_expect_eq(ai.get_render_state(0).get("fade_alpha", -1), 124, "draw.fade_alpha_124")

	# fade_ticks=1 -> 0 sets is_valid = false (0x00786AE9)
	ai.fade_ticks = 1
	ai.step_anim()
	_expect_eq(ai.fade_ticks, 0, "step.fade_ticks_0")
	_expect_eq(ai.fade_alpha, 0, "step.fade_alpha_0")
	_expect_eq(ai.is_valid, false, "step.fade_zero_invalidates")

	# Emote guard (0x00786B4A): rejects when is_normal_alive() or not is_popped
	ai.trap_bubble_state = -1
	ai.is_popped = false
	_expect_eq(ai.send_emote_packet(0, 0, 5, 1000, 12), false, "emote.rejects_when_normal_alive")
	ai.trap_bubble_state = 0
	ai.is_popped = false
	_expect_eq(ai.send_emote_packet(0, 0, 5, 1000, 12), false, "emote.rejects_when_not_popped")

	# Accepts when not is_normal_alive() and is_popped, throttling local sends < 166ms (0xA6)
	ai.is_popped = true
	_expect_eq(ai.send_emote_packet(0, 0, 5, 1000, 12), true, "emote.first_ok")
	_expect_eq(ai.emitted_emote_packets.size(), 1, "emote.first_emitted")
	_expect_eq(ai.send_emote_packet(0, 0, 5, 1100, 12), false, "emote.100ms_throttled")
	_expect_eq(ai.send_emote_packet(0, 0, 5, 1166, 12), true, "emote.166ms_ok")
	_expect_eq(ai.emitted_emote_packets.size(), 2, "emote.second_emitted")

	# Remote player not throttled by local timer; resolved_anim_id == -1 rejected
	_expect_eq(ai.send_emote_packet(1, 0, 5, 1166, 12), true, "emote.remote_ok")
	_expect_eq(ai.send_emote_packet(0, 0, 5, 2000, -1), false, "emote.invalid_anim_neg1")
