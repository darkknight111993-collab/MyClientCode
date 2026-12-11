# @orig_class: CGOTileBox
class_name TestGOTileBox
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_ctor_defaults()
	_test_step_hit_state_helper()
	return _failures


func _test_ctor_defaults() -> void:
	var box := GOTileBox.new()
	_expect_eq(box is GOTileFixed, true, "ctor.inherits_fixed")
	_expect_eq(box.box_movability, MapEnums.EBoxMovability.BOX_FIXED, "ctor.movability")
	_expect_eq(box.item_drop_slot_id, -1, "ctor.slot_id")
	_expect_eq(box.item_type_id, -1, "ctor.item_type")
	_expect_eq(box.peek_visible, false, "ctor.peek_visible")
	_expect_eq(box.broken, false, "ctor.broken")
	_expect_eq(box.peek_alpha_step, 0, "ctor.peek_alpha_step")
	_expect_eq(box.peek_phase, 0, "ctor.peek_phase")
	_expect_eq(box.damage_count, 0, "ctor.damage_count")
	_expect_eq(box.break_timer, -1, "ctor.break_timer")
	_expect_eq(box.item_preview_icon_id, 0, "ctor.preview_icon")


func _test_step_hit_state_helper() -> void:
	_expect_eq(GOTileBox.step_hit_state(0), 2, "hit_state.0")
	_expect_eq(GOTileBox.step_hit_state(1), 2, "hit_state.1")
	_expect_eq(GOTileBox.step_hit_state(2), 2, "hit_state.2")
	_expect_eq(GOTileBox.step_hit_state(3), 4, "hit_state.3")
	_expect_eq(GOTileBox.step_hit_state(-1), 2, "hit_state.neg")
