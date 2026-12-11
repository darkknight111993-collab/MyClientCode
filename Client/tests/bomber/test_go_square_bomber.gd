# @orig_class: CGOSquareBomber
class_name TestGOSquareBomber
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_ctor_no_template_and_movement()
	_test_chat_bubble_ms_clock_slow_sfx_and_view()
	return _failures


func _make_square_states() -> Array:
	var arr: Array = []
	for _i in range(26):
		arr.append({"frames": [{"delay": 2}]})
	return arr


func _test_ctor_no_template_and_movement() -> void:
	var sb := GOSquareBomber.new()
	_expect_eq(sb is GOBomber, true, "ctor.extends_go_bomber")
	_expect_eq(sb.get_square_bubble_flag(), false, "ctor.square_bubble_false")
	_expect_eq(sb.active_chat_channel, -1, "ctor.active_chat_channel_neg1")

	# Early return -1 when no template is bound (0x008655D4)
	sb.set_pos(80, 119)
	sb.set_state(22)
	_expect_eq(sb.square_step_logic(), -1, "step.no_template_returns_neg1")
	_expect_eq(sb.pos_x, 80, "step.no_template_no_move")

	sb.bind_template("Char/Bazzi", 0, _make_square_states())
	sb.set_map_grid(TileGrid.new(15, 13))
	sb.set_valid(true)
	sb.base_speed = 6
	sb.set_state(22) # dir = 22 - 20 = 2 (RIGHT)
	sb.step_anim()
	_expect_eq(sb.pos_x, 86, "move.state22_advances_6")

	# Reverse curse in plaza swaps dir 0 (LEFT) -> 2 (RIGHT)
	sb.buff_timers["reverse_curse"] = 5
	sb.square_move(GOBomberBase.DIR_LEFT, 4)
	_expect_eq(sb.pos_x, 90, "curse.left_moves_right_90")


func _test_chat_bubble_ms_clock_slow_sfx_and_view() -> void:
	var sb := GOSquareBomber.new()
	sb.bind_template("Char/Bazzi", 0, _make_square_states())
	sb.set_valid(true)
	sb.set_pos(40, 79)
	sb.sync_last_update_pos()

	# Slow tile SFX: 49 on enter, 48 on exit
	sb.set_slow_tile_callback(func(_c: int, _r: int) -> bool: return true)
	sb.step_anim()
	_expect_eq(sb.emitted_sounds, [GOBomber.SFX_SLOW_TILE_ENTER], "slow.enter_sfx_49")
	sb.set_slow_tile_callback(func(_c: int, _r: int) -> bool: return false)
	sb.step_anim()
	_expect_eq(sb.emitted_sounds, [GOBomber.SFX_SLOW_TILE_ENTER, GOBomber.SFX_SLOW_TILE_EXIT], "slow.exit_sfx_48")

	# MS-clock chat bubble switching (0x00864956): hold 1000ms, ch0=10000*a, ch1=30000 (or 60000*b if b>=5)
	sb.chat_text = "Hello Plaza"
	sb.chat_bubble_timer_a = 1000
	sb.chat_state_a = 1 # timeout 10000ms
	sb.chat_bubble_timer_b = 1000
	sb.chat_state_b = 5 # >= 5 => timeout 300000ms
	sb.active_chat_channel = -1
	sb.update_chat_bubble(1500) # picks ch0 first, switches at 1500
	_expect_eq(sb.active_chat_channel, 0, "bubble.picks_ch0")
	_expect_eq(sb.chat_switch_ms, 1500, "bubble.switch_ms_1500")
	_expect_eq(sb.chat_bubble_visible, true, "bubble.visible_true")

	# Within 1000ms hold (2400 - 1500 = 900 <= 1000): holds ch0
	sb.update_chat_bubble(2400)
	_expect_eq(sb.active_chat_channel, 0, "bubble.holds_ch0_within_1000ms")

	# Past 1000ms hold (2600 - 1500 = 1100 > 1000): rotates to ch1
	sb.update_chat_bubble(2600)
	_expect_eq(sb.active_chat_channel, 1, "bubble.rotates_to_ch1")
	_expect_eq(sb.chat_switch_ms, 2600, "bubble.switch_ms_2600")

	# Headless view adapter renders chat bubble
	var view := GOBomberView.new()
	view._ready()
	view.bind_bomber(sb, null)
	view.sync_from_sim(0)
	_expect_eq(view._chat_label.visible, true, "view.chat_label_visible")
	_expect_eq(view._chat_label.text, "Hello Plaza", "view.chat_label_text")

	# Expire ch0 (> 10000ms since 1000) and ch1 (> 300000ms since 1000)
	sb.update_chat_bubble(305000)
	_expect_eq(sb.active_chat_channel, -1, "bubble.both_expired_neg1")
	_expect_eq(sb.chat_bubble_visible, false, "bubble.expired_false")

	view.sync_from_sim(0)
	_expect_eq(view._chat_label.visible, false, "view.chat_label_hidden")
	view.free()
