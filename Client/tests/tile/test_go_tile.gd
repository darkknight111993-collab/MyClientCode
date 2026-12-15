# @orig_class: CGOTile
class_name TestGOTile
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_ctor_defaults()
	_test_init_tile_anchor()
	_test_bit_helpers()
	return _failures


func _test_ctor_defaults() -> void:
	var t := GOTile.new()
	_expect_eq(t.pos_x, -1, "ctor.pos_x")
	_expect_eq(t.pos_y, -1, "ctor.pos_y")
	_expect_eq(t.is_valid, false, "ctor.is_valid")
	_expect_eq(t.context_ref, null, "ctor.context_ref")
	_expect_eq(t.tile_param_a, 0, "ctor.param_a")
	_expect_eq(t.tile_param_b, 0, "ctor.param_b")
	_expect_eq(t.get_template_tile_type(), -1, "ctor.template_tile_type")


func _test_init_tile_anchor() -> void:
	var t := GOTile.new()
	t.last_update_x = 123
	t.last_update_y = 456
	t.init_tile(
		null,
		"Tile00_Ground/00",
		5,
		4,
		10,
		20,
		[],
		MapEnums.ETileType.TILE_GROUND
	)
	_expect_eq(t.pos_x, 160, "init.pos_x")
	_expect_eq(t.pos_y, 239, "init.pos_y")
	_expect_eq(t.tile_param_b, 10, "init.param_b")
	_expect_eq(t.tile_param_a, 20, "init.param_a")
	_expect_eq(t.is_valid, true, "init.is_valid")
	_expect_eq(t.last_update_x, 160, "init.resets_last_x")
	_expect_eq(t.last_update_y, 239, "init.resets_last_y")
	_expect_eq(t.template_name, "Tile00_Ground/00", "init.template_name")
	_expect_eq(t.get_template_tile_type(), MapEnums.ETileType.TILE_GROUND, "init.tile_type")


func _test_bit_helpers() -> void:
	_expect_eq(GOTile.u8(0x1FF), 0xFF, "bits.u8")
	_expect_eq(GOTile.s8(0xFF), -1, "bits.s8_neg")
	_expect_eq(GOTile.s8(0x7F), 127, "bits.s8_pos")
	_expect_eq(GOTile.s16(0xFFFE), -2, "bits.s16_neg")
	_expect_eq(GOTile.u16(0x1FFFF), 0xFFFF, "bits.u16")
	_expect_eq(GOTile.u32(-1), 0xFFFFFFFF, "bits.u32")
