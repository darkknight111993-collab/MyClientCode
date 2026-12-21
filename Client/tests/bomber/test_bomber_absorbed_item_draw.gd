# @orig_class: CGOBomber, CGOCharDecorator, CGOCharDecoratorSet
class_name TestBomberAbsorbedItemDraw
extends RefCounted

var _failures: Array[String] = []


class _MockFieldItemCatalog:
	extends CatalogDB
	var sprites: Dictionary = {} # rel -> { "texture": Texture2D, "offset": Vector2 }
	var by_name: Dictionary = {}
	var char_static_tex: Texture2D = null

	func has_sprite(sprite_rel: String) -> bool:
		return sprites.has(sprite_rel)

	func get_sprite_frame_count(sprite_rel: String) -> int:
		return 1 if sprites.has(sprite_rel) else 0

	func get_sprite_frame_direct(sprite_rel: String, _frame_idx: int = 0) -> Dictionary:
		if not sprites.has(sprite_rel):
			return {}
		var d: Dictionary = sprites[sprite_rel] as Dictionary
		return {
			"texture": d.get("texture", null),
			"offset": d.get("offset", Vector2.ZERO),
		}

	func get_outlined_sprite_frame(sprite_rel: String, base_frame_idx: int = 0, _outline_idx: int = 0) -> Dictionary:
		return get_sprite_frame_direct(sprite_rel, base_frame_idx)

	func get_default_visual(obj_name: String, _preferred_state: String = "Default") -> Dictionary:
		return get_sprite_frame_direct(obj_name, 0)

	func get_frame_visual(obj_name: String, _state_idx: int, anim_index: int) -> Dictionary:
		return get_sprite_frame_direct(obj_name, anim_index)

	func get_by_name(obj_name: String) -> Dictionary:
		return by_name.get(obj_name, {})

	func get_character_layer_visuals(
		_template_name: String,
		_state_idx: int,
		_anim_index: int,
		_custom_state_name: String = "",
		_anim_tick: int = 0
	) -> Dictionary:
		if char_static_tex == null:
			return {}
		return {
			"static": {"texture": char_static_tex, "offset": Vector2.ZERO},
			"adjust": {"texture": null, "offset": Vector2.ZERO},
			"sprite_static": "",
		}


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func _expect_near(actual: float, expected: float, eps: float, label: String) -> void:
	if absf(actual - expected) > eps:
		_failures.append("%s: expected=%.5f actual=%.5f" % [label, expected, actual])


func _make_dummy_tex() -> ImageTexture:
	var img: Image = Image.create(4, 4, false, Image.FORMAT_RGBA8)
	img.fill(Color.WHITE)
	return ImageTexture.create_from_image(img)


func run() -> Array[String]:
	_failures.clear()
	_test_rdata_tables()
	_test_draw_params_samples()
	_test_start_and_step_absorbed_item()
	_test_legacy_char_deco_helpers_preserved()
	_test_char_decorator_and_set()
	_test_bomber_view_layers_and_order()
	return _failures


func _test_rdata_tables() -> void:
	var expected_behind: Array = [
		[1, 1, 1, 1, 1, 0, 0, 0, 0],
		[1, 1, 1, 1, 1, 1, 1, 1, 1],
		[1, 1, 1, 1, 1, 0, 0, 0, 0],
		[1, 1, 1, 1, 1, 0, 0, 0, 0],
	]
	var expected_translucent: Array = [
		[1, 1, 1, 1, 1, 1, 1, 0, 0],
		[1, 1, 1, 1, 1, 1, 1, 1, 1],
		[1, 1, 1, 1, 1, 1, 1, 0, 0],
		[1, 1, 1, 1, 1, 1, 1, 0, 0],
	]
	var expected_offset_x: Array = [
		[12, 12, 12, 5, 5, -8, -8, -16, -16],
		[12, 12, 12, 10, 10, 7, 7, 5, 5],
		[12, 12, 12, 13, 13, 20, 20, 27, 27],
		[12, 12, 12, 10, 10, 7, 7, 5, 5],
	]
	var expected_scale: Array[float] = [0.55, 0.55, 0.55, 0.65, 0.65, 0.9, 0.9, 1.0, 1.0]

	_expect_eq(GOBomber.ABSORB_ITEM_MAX_FRAME, 8, "const.max_frame")
	_expect_eq(GOBomber.ABSORB_ITEM_CLEAR_FRAME, 9, "const.clear_frame")
	_expect_near(GOBomber.HELD_ITEM_SCALE, 0.55, 0.0001, "const.dbl_C34088")
	_expect_eq(GOBomber.HELD_ITEM_OFFSET_X, 12, "const.held_offset_x")
	_expect_eq(GOBomber.HELD_ITEM_ALPHA, 153, "const.held_alpha")

	_expect_eq(GOBomber.ABSORB_ITEM_BEHIND_TABLE.size(), 4, "behind.rows")
	_expect_eq(GOBomber.ABSORB_ITEM_TRANSLUCENT_TABLE.size(), 4, "translucent.rows")
	_expect_eq(GOBomber.ABSORB_ITEM_OFFSET_X_TABLE.size(), 4, "offset_x.rows")
	_expect_eq(GOBomber.ABSORB_ITEM_SCALE_TABLE.size(), 9, "scale.size")

	for d in range(4):
		_expect_eq(GOBomber.ABSORB_ITEM_BEHIND_TABLE[d].size(), 9, "behind.cols.%d" % d)
		_expect_eq(GOBomber.ABSORB_ITEM_TRANSLUCENT_TABLE[d].size(), 9, "translucent.cols.%d" % d)
		_expect_eq(GOBomber.ABSORB_ITEM_OFFSET_X_TABLE[d].size(), 9, "offset_x.cols.%d" % d)
		for f in range(9):
			_expect_eq(int(GOBomber.ABSORB_ITEM_BEHIND_TABLE[d][f]), int(expected_behind[d][f]), "byte_E2E8E8[%d][%d]" % [d, f])
			_expect_eq(int(GOBomber.ABSORB_ITEM_TRANSLUCENT_TABLE[d][f]), int(expected_translucent[d][f]), "byte_E2E8C4[%d][%d]" % [d, f])
			_expect_eq(int(GOBomber.ABSORB_ITEM_OFFSET_X_TABLE[d][f]), int(expected_offset_x[d][f]), "dword_E2E810[%d][%d]" % [d, f])

	for f in range(9):
		_expect_near(float(GOBomber.ABSORB_ITEM_SCALE_TABLE[f]), float(expected_scale[f]), 0.0001, "dbl_E2E910[%d]" % f)


func _test_draw_params_samples() -> void:
	var samples: Array = [
		{"dir": 0, "frame": 0, "valid": true, "behind": true, "translucent": true, "alpha": 153, "offset_x": 12, "scale": 0.55},
		{"dir": 0, "frame": 5, "valid": true, "behind": false, "translucent": true, "alpha": 153, "offset_x": -8, "scale": 0.9},
		{"dir": 0, "frame": 7, "valid": true, "behind": false, "translucent": false, "alpha": 255, "offset_x": -16, "scale": 1.0},
		{"dir": 1, "frame": 8, "valid": true, "behind": true, "translucent": true, "alpha": 153, "offset_x": 5, "scale": 1.0},
		{"dir": 2, "frame": 8, "valid": true, "behind": false, "translucent": false, "alpha": 255, "offset_x": 27, "scale": 1.0},
		{"dir": 4, "frame": 0, "valid": false},
		{"dir": 0, "frame": 9, "valid": false},
		{"dir": -1, "frame": 0, "valid": false},
		{"dir": 0, "frame": -1, "valid": false},
	]
	for s_v in samples:
		var s: Dictionary = s_v as Dictionary
		var d: int = int(s["dir"])
		var f: int = int(s["frame"])
		var p: Dictionary = GOBomber.get_absorbed_item_draw_params(d, f)
		var exp_valid: bool = bool(s["valid"])
		_expect_eq(bool(p.get("valid", false)), exp_valid, "sample(%d,%d).valid" % [d, f])
		if exp_valid:
			_expect_eq(bool(p.get("behind", false)), bool(s["behind"]), "sample(%d,%d).behind" % [d, f])
			_expect_eq(bool(p.get("translucent", false)), bool(s["translucent"]), "sample(%d,%d).translucent" % [d, f])
			_expect_eq(int(p.get("alpha", -1)), int(s["alpha"]), "sample(%d,%d).alpha" % [d, f])
			_expect_eq(int(p.get("offset_x", -999)), int(s["offset_x"]), "sample(%d,%d).offset_x" % [d, f])
			_expect_near(float(p.get("scale", 0.0)), float(s["scale"]), 0.0001, "sample(%d,%d).scale" % [d, f])

	var held: Dictionary = GOBomber.get_held_item_draw_params()
	_expect_eq(int(held.get("offset_x", -1)), 12, "held.offset_x")
	_expect_eq(int(held.get("offset_y", -1)), 0, "held.offset_y")
	_expect_near(float(held.get("scale", 0.0)), 0.55, 0.0001, "held.scale")
	_expect_eq(int(held.get("alpha", -1)), 153, "held.alpha")


func _test_start_and_step_absorbed_item() -> void:
	# Case 1: flag_0_noop
	var b := GOBomber.new()
	b.set_valid(true)
	b.emotion_block_flag = false
	b.absorbed_item_frame = 5
	b.absorbed_item_template = "Item/Keep"
	b.absorbed_item_active = true
	var started_0: bool = b.start_absorbed_field_item("Item/New", 2)
	_expect_eq(started_0, false, "uc.flag_0_noop.ret")
	_expect_eq(b.absorbed_item_frame, 5, "uc.flag_0_noop.frame_unchanged")
	_expect_eq(b.absorbed_item_template, "Item/Keep", "uc.flag_0_noop.tpl_unchanged")
	_expect_eq(b.absorbed_item_active, true, "uc.flag_0_noop.active_unchanged")

	# Case 2: flag_1_sets_item
	b.reset_attrs()
	b.set_valid(true)
	b.emotion_block_flag = true
	var started_1: bool = b.start_absorbed_field_item("fx/Item/Bomb", 0)
	_expect_eq(started_1, true, "uc.flag_1_sets_item.ret")
	_expect_eq(b.absorbed_item_frame, 0, "uc.flag_1_sets_item.frame_0")
	_expect_eq(b.absorbed_item_template, "fx/Item/Bomb", "uc.flag_1_sets_item.tpl")
	_expect_eq(b.absorbed_item_active, true, "uc.flag_1_sets_item.active")

	# Case 3: flag_1_resets_frame (initial_frame = 8 -> 0)
	b.absorbed_item_frame = 8
	var started_r: bool = b.start_absorbed_field_item("fx/Item/Skate", 2)
	_expect_eq(started_r, true, "uc.flag_1_resets_frame.ret")
	_expect_eq(b.absorbed_item_frame, 0, "uc.flag_1_resets_frame.frame_0")
	_expect_eq(b.absorbed_item_dir, 2, "uc.flag_1_resets_frame.dir")
	_expect_eq(b.absorbed_item_template, "fx/Item/Skate", "uc.flag_1_resets_frame.tpl")

	# Step ticks 1..8 stay active, tick == 9 clears and pops queue (count > 0)
	b.held_item_id = 42
	b.held_item_template = "fx/Item/Shoe"
	b.held_item_queue_count = 2
	b.absorbed_item_pop_flag = true
	for tick in range(1, 9):
		b.step_anim()
		_expect_eq(b.absorbed_item_active, true, "step.active_at_%d" % tick)
		_expect_eq(b.absorbed_item_frame, tick, "step.frame_at_%d" % tick)
	b.step_anim() # tick == 9 -> clear & pop queue
	_expect_eq(b.absorbed_item_active, false, "step.cleared_at_9")
	_expect_eq(b.absorbed_item_template, "", "step.tpl_cleared_at_9")
	_expect_eq(b.absorbed_item_frame, 0, "step.frame_reset_at_9")
	_expect_eq(b.held_item_queue_count, 1, "step.queue_decremented")
	_expect_eq(b.held_item_id, 42, "step.held_id_kept_while_queue_gt_0")

	# Queue == 0 with pop_flag clears held_item_id and held_item_template
	b.held_item_queue_count = 0
	b.start_absorbed_field_item("fx/Item/Dart", 1)
	for _t in range(9):
		b.step_anim()
	_expect_eq(b.absorbed_item_active, false, "step2.cleared_at_9")
	_expect_eq(b.held_item_id, -1, "step2.held_id_cleared")
	_expect_eq(b.held_item_template, "", "step2.held_tpl_cleared")

	# Reset attrs clears held/absorbed state
	b.held_item_id = 7
	b.held_item_template = "fx/Item/Bomb"
	b.held_item_queue_count = 3
	b.absorbed_item_active = true
	b.absorbed_item_pop_flag = true
	b.reset_attrs()
	_expect_eq(b.held_item_id, -1, "reset.held_id")
	_expect_eq(b.held_item_template, "", "reset.held_tpl")
	_expect_eq(b.held_item_queue_count, 0, "reset.queue")
	_expect_eq(b.absorbed_item_active, false, "reset.absorbed_active")
	_expect_eq(b.absorbed_item_pop_flag, false, "reset.pop_flag")


func _test_legacy_char_deco_helpers_preserved() -> void:
	var b := GOBomber.new()
	_expect_eq(b.is_char_deco_behind_dir(GOBomberBase.DIR_DOWN), true, "legacy.behind_down")
	_expect_eq(b.is_char_deco_behind_dir(GOBomberBase.DIR_UP), false, "legacy.front_up")
	_expect_eq(b.get_char_deco_dir_offset(GOBomberBase.DIR_LEFT), Vector2i(2, 0), "legacy.off_left")
	_expect_eq(b.get_char_deco_dir_offset(GOBomberBase.DIR_RIGHT), Vector2i(-2, 0), "legacy.off_right")
	_expect_eq(b.get_char_deco_dir_offset(GOBomberBase.DIR_DOWN), Vector2i.ZERO, "legacy.off_down")


func _test_char_decorator_and_set() -> void:
	var d_back := GOCharDecorator.new(10)
	d_back.template_name = "CharDeco/A"
	d_back.back_flag = 1
	_expect_eq(d_back.should_draw_back(), true, "deco.should_draw_back_true")
	_expect_eq(d_back.should_draw_front(), false, "deco.should_draw_front_false")
	d_back.set_dir_state(2)
	_expect_eq(d_back.dir_state, 2, "deco.dir_state_2")
	_expect_eq(d_back.state, 2, "deco.state_2")

	var d_front := GOCharDecorator.new(11)
	d_front.template_name = "CharDeco/B"
	d_front.back_flag = 0
	_expect_eq(d_front.should_draw_back(), false, "deco_f.should_draw_back_false")
	_expect_eq(d_front.should_draw_front(), true, "deco_f.should_draw_front_true")

	var d_invalid := GOCharDecorator.new(-1)
	d_invalid.template_name = "CharDeco/C"
	d_invalid.back_flag = 1
	_expect_eq(d_invalid.should_draw_back(), false, "deco_inv.back_false")
	_expect_eq(d_invalid.should_draw_front(), false, "deco_inv.front_false")

	var ds := GOCharDecoratorSet.new()
	_expect_eq(GOCharDecoratorSet.MAX_SLOTS, 9, "set.max_slots_9")
	_expect_eq(ds.slots.size(), 9, "set.slots_size_9")
	_expect_eq(ds.enabled, true, "set.default_enabled")
	ds.set_slot(0, d_back)
	ds.set_slot(8, d_front)
	ds.set_slot(9, d_invalid) # out of bounds ignored
	ds.set_slot(-1, d_invalid) # out of bounds ignored
	_expect_eq(ds.get_back_slots().size(), 1, "set.back_count_1")
	_expect_eq(ds.get_front_slots().size(), 1, "set.front_count_1")

	ds.set_all_pos(120, 240)
	_expect_eq(d_back.pos_x, 120, "set.all_pos_x_0")
	_expect_eq(d_front.pos_y, 240, "set.all_pos_y_8")

	ds.set_all_dir_state(3, false)
	_expect_eq(d_back.dir_state, 3, "set.dir_state_0")
	_expect_eq(d_front.dir_state, 3, "set.dir_state_8")

	_expect_eq(ds.step_all(), 4, "set.step_enabled_returns_4")
	ds.enabled = false
	_expect_eq(ds.step_all(), 0, "set.step_disabled_returns_0")
	_expect_eq(ds.get_back_slots().size(), 0, "set.back_disabled_empty")
	_expect_eq(ds.get_front_slots().size(), 0, "set.front_disabled_empty")

	# Backward compatibility of decorators / add_decorator / update_for_bomber
	var b := GOBomber.new()
	b.set_valid(true)
	b.set_pos(80, 100)
	ds.add_decorator(d_back)
	_expect_eq(ds.decorators.size(), 1, "set.compat_decorators_size")
	ds.update_for_bomber(b)
	_expect_eq(d_back.pos_x, 80 + d_back.offset_x, "set.compat_update_x")


func _test_bomber_view_layers_and_order() -> void:
	var tex := _make_dummy_tex()
	var cat := _MockFieldItemCatalog.new()
	cat.char_static_tex = tex
	cat.sprites["fx/Item/Bomb"] = {"texture": tex, "offset": Vector2.ZERO}
	cat.sprites["fx/Item/Skate"] = {"texture": tex, "offset": Vector2.ZERO}

	var b := GOBomber.new()
	b.set_valid(true)
	b.set_char_id_and_avatar(CharacterCatalog.CHAR_C00)
	b.emotion_block_flag = false

	var view := GOBomberView.new()
	view.bind_bomber(b, cat)
	view.sync_from_sim(0)

	# All 3 new sprites exist with z_index == 0
	_expect_eq(view._held_item_sprite != null, true, "view.held_exists")
	_expect_eq(view._absorbed_item_back_sprite != null, true, "view.abs_back_exists")
	_expect_eq(view._absorbed_item_front_sprite != null, true, "view.abs_front_exists")
	_expect_eq(view._held_item_sprite.z_index, 0, "view.held_z0")
	_expect_eq(view._absorbed_item_back_sprite.z_index, 0, "view.abs_back_z0")
	_expect_eq(view._absorbed_item_front_sprite.z_index, 0, "view.abs_front_z0")

	# Strict Painter's Order (spec.md §4)
	_expect_eq(view._shadow_sprite.get_index() < view._held_item_sprite.get_index(), true, "order.shadow_before_held")
	_expect_eq(view._held_item_sprite.get_index() < view._absorbed_item_back_sprite.get_index(), true, "order.held_before_abs_back")
	_expect_eq(view._absorbed_item_back_sprite.get_index() < view._ship_back_sprite.get_index(), true, "order.abs_back_before_ship")
	_expect_eq(view._ship_back_sprite.get_index() < view._back_deco_sprite.get_index(), true, "order.ship_before_back_deco")
	_expect_eq(view._back_deco_adj_sprite.get_index() < view._avatar_static_sprites[0].get_index(), true, "order.back_deco_before_avatar")
	_expect_eq(view._emotion_adjust_sprite.get_index() < view._front_deco_sprite.get_index(), true, "order.emotion_before_front_deco")
	_expect_eq(view._front_deco_adj_sprite.get_index() < view._bubble_sprite.get_index(), true, "order.front_deco_before_bubble")
	_expect_eq(view._bubble_help_sprite.get_index() < view._shield_sprite.get_index(), true, "order.bubble_before_shield")
	_expect_eq(view._shield_sprite.get_index() < view._curse_sprite.get_index(), true, "order.shield_before_curse")
	_expect_eq(view._attached_fx_holder.get_index() < view._absorbed_item_front_sprite.get_index(), true, "order.fx_before_abs_front")
	_expect_eq(view._absorbed_item_front_sprite.get_index() < view._overhead_icon_sprite.get_index(), true, "order.abs_front_before_overhead")
	_expect_eq(view._overhead_indicator_sprite.get_index() < view._id_tag_label.get_index(), true, "order.overhead_before_id")
	_expect_eq(view._id_tag_label.get_index() < view._chat_balloon_sprite.get_index(), true, "order.id_before_chat")

	# Normal avatar alpha override == 1.0
	_expect_near(view._avatar_static_sprites[0].modulate.a, 1.0, 0.001, "view.avatar_alpha_normal")

	# Held item + absorbed item behind (dir=0, frame=0) with emotion_block_flag = true
	b.emotion_block_flag = true
	b.held_item_id = 1
	b.held_item_template = "fx/Item/Bomb"
	b.start_absorbed_field_item("fx/Item/Skate", 0)
	view.sync_from_sim(0)

	_expect_near(view._avatar_static_sprites[0].modulate.a, 153.0 / 255.0, 0.002, "view.avatar_alpha_153")
	_expect_eq(view._held_item_sprite.visible, true, "view.held_visible")
	_expect_near(view._held_item_sprite.position.x, 12.0, 0.001, "view.held_offset_x")
	_expect_near(view._held_item_sprite.scale.x, 0.55, 0.001, "view.held_scale_x")
	_expect_near(view._held_item_sprite.modulate.a, 153.0 / 255.0, 0.002, "view.held_alpha")

	_expect_eq(view._absorbed_item_back_sprite.visible, true, "view.abs_back_visible_f0")
	_expect_eq(view._absorbed_item_front_sprite.visible, false, "view.abs_front_hidden_f0")
	_expect_near(view._absorbed_item_back_sprite.position.x, 12.0, 0.001, "view.abs_back_offx_f0")
	_expect_near(view._absorbed_item_back_sprite.scale.x, 0.55, 0.001, "view.abs_back_scale_f0")
	_expect_near(view._absorbed_item_back_sprite.modulate.a, 153.0 / 255.0, 0.002, "view.abs_back_alpha_f0")

	# Absorbed item front opaque (dir=0, frame=7)
	b.absorbed_item_frame = 7
	view.sync_from_sim(0)
	_expect_eq(view._absorbed_item_back_sprite.visible, false, "view.abs_back_hidden_f7")
	_expect_eq(view._absorbed_item_front_sprite.visible, true, "view.abs_front_visible_f7")
	_expect_near(view._absorbed_item_front_sprite.position.x, -16.0, 0.001, "view.abs_front_offx_f7")
	_expect_near(view._absorbed_item_front_sprite.scale.x, 1.0, 0.001, "view.abs_front_scale_f7")
	_expect_near(view._absorbed_item_front_sprite.modulate.a, 1.0, 0.002, "view.abs_front_alpha_f7")

	# Missing texture hides cleanly
	b.held_item_template = "fx/Item/Missing_DoesNotExist"
	b.absorbed_item_template = "fx/Item/Missing_DoesNotExist"
	view.sync_from_sim(0)
	_expect_eq(view._held_item_sprite.visible, false, "view.held_missing_hidden")
	_expect_eq(view._absorbed_item_back_sprite.visible, false, "view.abs_back_missing_hidden")
	_expect_eq(view._absorbed_item_front_sprite.visible, false, "view.abs_front_missing_hidden")

	view.free()
