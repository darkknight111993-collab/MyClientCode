# @orig_class: IBomberExternalContext
class_name TestIBomberExternalContext
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_pure_interface_defaults()
	return _failures


func _test_pure_interface_defaults() -> void:
	var ctx := IBomberExternalContext.new()
	_expect_eq(ctx is RefCounted, true, "ctor.extends_refcounted")
	_expect_eq(ctx.get_equip_slot_a(0, 0), 0, "iface.equip_a")
	_expect_eq(ctx.get_equip_slot_b(0, 1), 0, "iface.equip_b")
	_expect_eq(ctx.get_char_code(0), 0, "iface.char_code")
	_expect_eq(ctx.get_user_ptr(0), 0, "iface.user_ptr")
	_expect_eq(ctx.get_slot_field_112(0), 0, "iface.field_112")
	_expect_eq(ctx.get_slot_field_496(0), 0, "iface.field_496")
	_expect_eq(ctx.get_slot_field_508(0), 0, "iface.field_508")
	_expect_eq(ctx.get_slot_field_520(0), 0, "iface.field_520")
	_expect_eq(ctx.get_player_name(0), "", "iface.player_name")
