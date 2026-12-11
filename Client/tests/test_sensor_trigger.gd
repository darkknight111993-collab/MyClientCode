# @orig_class: CSensorTrigger
class_name TestSensorTrigger
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_ctor_and_getter()
	_test_suppression_gate()
	_test_power_and_compat_alias()
	return _failures


func _test_ctor_and_getter() -> void:
	var s1 := SensorTrigger.new(1)
	_expect_eq(s1.get_trigger_type(), 1, "ctor.type1")
	_expect_eq(s1.suppress_flag, GameplayEnums.ESensorSuppressFlag.SENSOR_ACTIVE, "ctor.suppress_default")

	var s2 := SensorTrigger.new(2)
	_expect_eq(s2.get_trigger_type(), 2, "ctor.type2")


func _test_suppression_gate() -> void:
	var s := SensorTrigger.new(1)
	_expect_eq(s.is_suppressed(), false, "gate.active.suppressed")
	_expect_eq(s.get_effective_trigger_type(), 1, "gate.active.type")

	s.suppress_flag = GameplayEnums.ESensorSuppressFlag.SENSOR_SUPPRESSED_1
	_expect_eq(s.is_suppressed(), true, "gate.sup1.suppressed")
	_expect_eq(s.get_effective_trigger_type(), 0, "gate.sup1.type")

	s.suppress_flag = GameplayEnums.ESensorSuppressFlag.SENSOR_SUPPRESSED_2
	_expect_eq(s.is_suppressed(), true, "gate.sup2.suppressed")
	_expect_eq(s.get_effective_trigger_type(), 0, "gate.sup2.type")

	s.suppress_flag = 3
	_expect_eq(s.is_suppressed(), false, "gate.other3.suppressed")
	_expect_eq(s.get_effective_trigger_type(), 1, "gate.other3.type")


class _MockPowerTrigger extends SensorTrigger:
	var power: int = 0

	func _init(p_type: int, p_power: int) -> void:
		super._init(p_type)
		power = p_power

	func get_power() -> int:
		return power


func _test_power_and_compat_alias() -> void:
	var base := SensorTrigger.new(1)
	_expect_eq(base.get_grid_row(), 0, "power.base_grid_row")
	_expect_eq(base.get_grid_col(), 0, "power.base_grid_col")
	_expect_eq(base.get_power(), 0, "power.base_get_power")
	_expect_eq(base.get_sensor_sub_state(), 0, "power.base_compat_alias")

	var override_trigger := _MockPowerTrigger.new(1, 5)
	_expect_eq(override_trigger.get_power(), 5, "power.override_get_power")
	_expect_eq(override_trigger.get_sensor_sub_state(), 5, "power.override_compat_alias")
