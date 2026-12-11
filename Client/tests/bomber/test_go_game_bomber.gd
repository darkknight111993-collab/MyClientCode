# @orig_class: CGOGameBomber
class_name TestGOGameBomber
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_ctor_indicator_and_step()
	return _failures


class _MockGuideCtrl extends RefCounted:
	var steps: int = 0
	var last_in: Vector2i = Vector2i.ZERO
	func get_guide_pos(gx: int, gy: int) -> Vector2i:
		last_in = Vector2i(gx, gy)
		return Vector2i(220, 185)
	func step(_bomber: GOGameBomber) -> void:
		steps += 1


func _test_ctor_indicator_and_step() -> void:
	var gb := GOGameBomber.new()
	_expect_eq(gb is GOBomber, true, "ctor.extends_go_bomber")
	_expect_eq(gb.hide_bomber, false, "ctor.hide_bomber")
	_expect_eq(gb.game_state_flags, 0, "ctor.game_state_flags")
	_expect_eq(gb.overhead_indicator != null, true, "ctor.overhead_indicator")

	# Indicator placement (0x005AEE4F)
	gb.set_overhead_indicator_state(1, true)
	_expect_eq(gb.overhead_indicator.is_valid, false, "indicator.headless_skipped")

	gb.set_overhead_indicator_state(1, false)
	_expect_eq(gb.overhead_indicator.get_pos(), Vector2i(-55, -170), "indicator.pos_neg55_neg170")
	_expect_eq(gb.overhead_indicator.state, 0, "indicator.state_0")
	_expect_eq(gb.overhead_indicator.is_valid, true, "indicator.valid_true")

	gb.set_overhead_indicator_state(0, false)
	_expect_eq(gb.overhead_indicator.get_pos(), Vector2i(-55, -160), "indicator.pos_neg55_neg160")
	_expect_eq(gb.overhead_indicator.state, 1, "indicator.state_1")

	# Auto-hide on ANIM_END (2) + guide_ctrl get_guide_pos (x-20, y+15) sync + !is_normal_alive clears snapping
	gb.overhead_indicator.bind_template("Game/Ind", 0, [
		{"frames": [{"delay": 1}]},
		{"frames": [{"delay": 1}]},
	])
	gb.set_pos(80, 119)
	var guide := _MockGuideCtrl.new()
	gb.guide_ctrl = guide
	gb.trap_bubble_state = 0
	gb.is_snapping = true
	gb.step_anim()
	_expect_eq(gb.overhead_indicator.is_valid, false, "step.indicator_auto_hidden")
	_expect_eq(gb.is_snapping, false, "step.not_normal_alive_clears_snap")
	_expect_eq(guide.last_in, Vector2i(100, 104), "step.guide_in_plus20_minus15")
	_expect_eq(gb.get_pos(), Vector2i(200, 200), "step.guide_pos_synced_minus20_plus15")
	_expect_eq(guide.steps, 1, "step.guide_stepped")

	# hide_bomber suppresses render state
	gb.hide_bomber = true
	gb.step_anim()
	_expect_eq(gb.overlay_hidden, true, "step.hide_sets_overlay_hidden")
	var rs: Dictionary = gb.get_render_state(0)
	_expect_eq(rs.get("visible", true), false, "draw.hide_bomber_visible_false")
	_expect_eq(rs.get("overhead_indicator_visible", true), false, "draw.hide_bomber_ind_false")
