# @orig_class: CGOEffectHPRecover
class_name TestGOEffectHPRecover
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_ctor_and_lifecycle()
	return _failures


func _test_ctor_and_lifecycle() -> void:
	var owner := GameObject.new()
	owner.set_pos(200, 240)
	owner.set_valid(true)

	var e := GOEffectHPRecover.new(owner)
	_expect_eq(e is GOEffect, true, "ctor.extends_go_effect")
	_expect_eq(e.effect_template, "Monster2nd/Effect_Recovery", "ctor.template")
	_expect_eq(e.persist_on_end, false, "ctor.persist_false")
	_expect_eq(e.owner == owner, true, "ctor.owner")

	_expect_eq(e.init_effect(null, "", [{"frames": [{"delay": 1}]}]), true, "init.ok")
	_expect_eq(e.get_pos(), Vector2i(200, 240), "init.pos")
	_expect_eq(e.step_anim(), 2, "step.end_ret_2")
	_expect_eq(e.is_valid, false, "step.invalid_on_end")
