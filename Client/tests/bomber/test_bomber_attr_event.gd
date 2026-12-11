# @orig_class: CBomberAttrEvent
class_name TestBomberAttrEvent
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_ctor_u16_and_factory()
	return _failures


func _test_ctor_u16_and_factory() -> void:
	var ev := BomberAttrEvent.new(1, 2, 3, 4, "Dao")
	_expect_eq(ev.event_type, 6, "ctor.event_type_6")
	_expect_eq(ev.param_a, 1, "ctor.param_a")
	_expect_eq(ev.param_b, 2, "ctor.param_b")
	_expect_eq(ev.param_c, 3, "ctor.param_c")
	_expect_eq(ev.param_d, 4, "ctor.param_d")
	_expect_eq(ev.target_name, "Dao", "ctor.target_name")
	_expect_eq(ev.registered, true, "ctor.registered")
	_expect_eq(ev.format_payload(), "1 2 3 4 Dao", "ctor.format_payload")

	# 16-bit unsigned truncation (0x10005 -> 5)
	var wrap := BomberAttrEvent.new(0x10005, 0xFFFF, -1, 0x20001, "Bazzi")
	_expect_eq(wrap.param_a, 5, "u16.wrap_0x10005")
	_expect_eq(wrap.param_b, 0xFFFF, "u16.max_ffff")
	_expect_eq(wrap.param_c, 0xFFFF, "u16.neg1_ffff")
	_expect_eq(wrap.param_d, 1, "u16.wrap_0x20001")

	# Factory reordering (0x009BA27D): (v2->b, v3->c, v5->d, v6->a)
	var fac := BomberAttrEvent.create_from_struct(20, 30, 40, 10, "Marid")
	_expect_eq(fac.param_a, 10, "factory.param_a_v6")
	_expect_eq(fac.param_b, 20, "factory.param_b_v2")
	_expect_eq(fac.param_c, 30, "factory.param_c_v3")
	_expect_eq(fac.param_d, 40, "factory.param_d_v5")
	_expect_eq(fac.target_name, "Marid", "factory.target_name")

	fac.unregister()
	_expect_eq(fac.registered, false, "dtor.unregistered")
