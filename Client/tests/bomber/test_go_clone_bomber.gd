# @orig_class: CGOCloneBomber
class_name TestGOCloneBomber
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_stub_inheritance()
	return _failures


func _test_stub_inheritance() -> void:
	var cb := GOCloneBomber.new()
	_expect_eq(cb is GOGameBomber, true, "ctor.extends_go_game_bomber")
	_expect_eq(cb is GOBomber, true, "ctor.extends_go_bomber")
	_expect_eq(GOCloneBomber.SFX_CLONE_BOMBER_PATH, "Wave/Item_CloneBomber", "const.sfx_path")
