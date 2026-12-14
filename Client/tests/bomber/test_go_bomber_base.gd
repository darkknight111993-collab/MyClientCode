# @orig_class: CGOBomberBase
class_name TestGOBomberBase
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_avatar_slots_and_helpers()
	_test_axis_alignment()
	return _failures


func _test_avatar_slots_and_helpers() -> void:
	var b := GOBomberBase.new()
	_expect_eq(b is GOAvatar, true, "ctor.extends_go_avatar")
	_expect_eq(b is GameObject, true, "ctor.extends_game_object")
	_expect_eq(b.avatar_slot_state, -1, "ctor.slot_state")
	_expect_eq(b.avatar_mode_state, -1, "ctor.mode_state")
	_expect_eq(b.avatar_layer_ids.size(), 13, "ctor.layer_ids_13")
	_expect_eq(b.avatar_layer_flags.size(), 13, "ctor.layer_flags_13")
	_expect_eq(b.avatar_layer_paths.size(), 13, "ctor.layer_paths_13")
	_expect_eq(b.avatar_layer_anims.size(), 13, "ctor.layer_anims_13")
	_expect_eq(b.overlay_layers.size(), 3, "ctor.overlay_layers_3")
	var all_zero := true
	var all_empty := true
	for i in range(13):
		if b.avatar_layer_ids[i] != 0 or b.avatar_layer_flags[i] != 0:
			all_zero = false
		if not b.avatar_layer_paths[i].is_empty() or not b.avatar_layer_anims[i].is_empty():
			all_empty = false
	_expect_eq(all_zero, true, "ctor.layer_ids_zeros")
	_expect_eq(all_empty, true, "ctor.layer_paths_empty")

	_expect_eq(GOBomberBase.u8(0x1AA), 0xAA, "bits.u8")
	_expect_eq(GOBomberBase.s8(0xFE), -2, "bits.s8")
	_expect_eq(GOBomberBase.s16(0xFFFB), -5, "bits.s16")
	_expect_eq(GOBomberBase.u16(-1), 0xFFFF, "bits.u16")
	_expect_eq(GOBomberBase.u32(-1), 0xFFFFFFFF, "bits.u32")
	_expect_eq(GOBomberBase.from_gameplay_dir(GameplayEnums.EDirection.DIR_LEFT), 0, "enum.dir_left")
	_expect_eq(GOBomberBase.from_gameplay_dir(GameplayEnums.EDirection.DIR_DOWN), 3, "enum.dir_down")


func _test_axis_alignment() -> void:
	var b := GOBomberBase.new()
	b.set_pos(80, 159)
	_expect_eq(b.is_aligned_to_move_axis(0), true, "align.80_159_horiz_true")
	_expect_eq(b.is_aligned_to_move_axis(2), true, "align.80_159_right_true")
	_expect_eq(b.is_aligned_to_move_axis(1), true, "align.80_159_up_true")
	_expect_eq(b.is_aligned_to_move_axis(3), true, "align.80_159_down_true")
	_expect_eq(b.is_aligned_to_move_axis(4), false, "align.invalid_dir_4_false")

	b.set_pos(85, 159)
	_expect_eq(b.is_aligned_to_move_axis(0), false, "align.85_horiz_false")
	_expect_eq(b.is_aligned_to_move_axis(1), true, "align.159_vert_still_true")

	b.set_pos(80, 160)
	_expect_eq(b.is_aligned_to_move_axis(1), false, "align.160_vert_false")
