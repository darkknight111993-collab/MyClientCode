# @orig_class: CBomberExternalContextPreview
class_name TestBomberExternalContextPreview
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_preview_constants()
	return _failures


func _test_preview_constants() -> void:
	var p := BomberExternalContextPreview.new({"nick": "PreviewUser"})
	_expect_eq(p is IBomberExternalContext, true, "ctor.extends_iface")
	_expect_eq(p.preview_user.get("nick", ""), "PreviewUser", "ctor.preview_user")
	_expect_eq(p.get_equip_slot_a(0, 0), 0, "prev.equip_a")
	_expect_eq(p.get_equip_slot_b(0, 0), 0, "prev.equip_b")
	_expect_eq(p.get_char_code(0), 0, "prev.char_code")
	_expect_eq(p.get_user_ptr(0), 255, "prev.user_ptr_255")
	_expect_eq(p.get_slot_field_112(0), 0, "prev.field_112_0")
	_expect_eq(p.get_slot_field_496(0), 0, "prev.field_496_0")
	_expect_eq(p.get_slot_field_508(0), 0, "prev.field_508_0")
	_expect_eq(p.get_slot_field_520(0), 0, "prev.field_520_0")
	_expect_eq(p.get_player_name(0), "", "prev.player_name_empty")
