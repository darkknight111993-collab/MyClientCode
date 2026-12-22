# @orig_class: CGOAvatar, CGOBomberBase, CGOBomber, CGOGameBomber, CGOShopBomber
class_name TestGOAvatarCParity
extends RefCounted

const CharStateTestSceneScript = preload("res://tests/visual/char_state_test_scene.gd")

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_inheritance_chain()
	_test_slot_code_and_formatting()
	_test_13_slot_overrides_and_char_defaults()
	_test_avatar_group_compatibility_sub_970bbc()
	_test_single_body_states_sub_5c9ff4()
	_test_bomber_die_blank_frame_renders_nothing()
	_test_match_controller_death_flow_vanishes()
	_test_display_avatar_deco_directional_fallback()
	_test_char_state_visual_test_scene()
	_test_character_folder_parser_and_adjust_derivation()
	_test_bomber_c_render_helpers()
	_test_bubble_opacity_and_locked_in_animation()
	_test_locked_in_and_blink_state_rules()
	_test_shop_bomber_preview_state()
	return _failures


func _slot_indices_from_diag(diag: String) -> String:
	if diag.is_empty() or diag == "none":
		return "none"
	var idxs: Array[String] = []
	for tok: String in diag.split(",", false):
		var lp: int = tok.find("(")
		var rp: int = tok.find(")")
		var slot_part: String = tok.substr(0, lp) if lp > 0 else tok
		var tag_part: String = tok.substr(lp + 1, rp - lp - 1) if (lp > 0 and rp > lp) else ""
		if tag_part != "S" and tag_part != "A" and tag_part != "SA":
			return "INVALID:%s" % diag
		idxs.append(slot_part)
	return ",".join(idxs)


func _test_inheritance_chain() -> void:
	var base := GOBomberBase.new()
	var ch := GOCharacter.new()
	var bomber := GOBomber.new()
	var gbomber := GOGameBomber.new()
	var sbomber := GOShopBomber.new()
	_expect_eq(base is GOAvatar, true, "inherit.bomber_base_is_avatar")
	_expect_eq(ch is GOAvatar, true, "inherit.character_is_avatar")
	_expect_eq(bomber is GOAvatar, true, "inherit.bomber_is_avatar")
	_expect_eq(gbomber is GOAvatar, true, "inherit.game_bomber_is_avatar")
	_expect_eq(sbomber is GOAvatar, true, "inherit.shop_bomber_is_avatar")


func _test_slot_code_and_formatting() -> void:
	for s in range(10):
		_expect_eq(GOAvatar.map_avatar_slot_code(s), s * 10, "slot_code.%d" % s)
	_expect_eq(GOAvatar.map_avatar_slot_code(10), 21, "slot_code.10_is_21")
	_expect_eq(GOAvatar.map_avatar_slot_code(11), 41, "slot_code.11_is_41")
	_expect_eq(GOAvatar.map_avatar_slot_code(12), 22, "slot_code.12_is_22")
	_expect_eq(GOAvatar.format_avatar_deco_name(2, 1, 1), "A02_10_0001", "format.A02_10_0001")
	_expect_eq(GOAvatar.format_avatar_deco_path(5, 3, 1), "AvatarDeco/A05_30_0001", "format.A05_30_0001")
	_expect_eq(GOAvatar.format_avatar_deco_path(14, 3, 10), "AvatarDeco/A14_30_0010", "format.A14_30_0010")
	_expect_eq(GOAvatar.should_apply_team_color_for_state("WalkDown"), true, "team_color.walk_true")
	_expect_eq(GOAvatar.should_apply_team_color_for_state("Ghost"), false, "team_color.ghost_false")
	_expect_eq(GOAvatar.should_apply_team_color_for_state("Hedgehog"), false, "team_color.hedgehog_false")
	_expect_eq(GOAvatar.should_apply_team_color_for_state("Die"), false, "team_color.die_false")
	_expect_eq(GOAvatar.should_apply_team_color_for_state("Faint"), false, "team_color.faint_false")


func _test_13_slot_overrides_and_char_defaults() -> void:
	# 1-part characters (C00, C01, C03, N01) must keep SLOT_BASE_A only (no _B / _C)
	for one_code: String in ["C00", "C01", "C03", "N01"]:
		var cid: int = CharacterCatalog.get_char_id_for_code(one_code)
		var av1 := GOAvatar.new()
		av1.set_character_prefix("Character/%s" % one_code, cid)
		_expect_eq(av1.avatar_layer_paths[GOAvatar.SLOT_BASE_A], "Character/%s_A" % one_code, "prefix.1part_%s_slot0_A" % one_code)
		_expect_eq(av1.avatar_layer_paths[GOAvatar.SLOT_HEAD_B], "", "prefix.1part_%s_slot2_empty" % one_code)
		_expect_eq(av1.avatar_layer_paths[GOAvatar.SLOT_BODY_C], "", "prefix.1part_%s_slot4_empty" % one_code)

	# 3-part character (C02) populates _A, _B, _C in slots 0, 2, 4
	var av := GOAvatar.new()
	av.set_character_prefix("Character/C02", 6)
	_expect_eq(av.avatar_layer_paths[0], "Character/C02_A", "prefix.slot0_A")
	_expect_eq(av.avatar_layer_paths[2], "Character/C02_B", "prefix.slot2_B")
	_expect_eq(av.avatar_layer_paths[4], "Character/C02_C", "prefix.slot4_C")

	# Slot 10 (code 21) overrides slot 2 and resets slot 3
	av.set_avatar_deco_slot(GOAvatar.SLOT_FACE_ACC, "AvatarDeco/A02_30_0001", 1)
	av.set_avatar_deco_slot(GOAvatar.SLOT_SET_HEAD, "AvatarDeco/A02_21_0005", 5)
	av.resolve_composite_layers()
	_expect_eq(av.avatar_layer_paths[GOAvatar.SLOT_HEAD_B], "AvatarDeco/A02_21_0005", "override.s10_replaces_s2")
	_expect_eq(av.avatar_layer_paths[GOAvatar.SLOT_FACE_ACC], "", "override.s10_clears_s3")

	# Slot 11 (code 41) overrides slot 4 and resets slot 6
	av.clear_avatar_deco_slots()
	av.set_avatar_deco_slot(GOAvatar.SLOT_CLOTH_ACC, "AvatarDeco/A02_60_0002", 2)
	av.set_avatar_deco_slot(GOAvatar.SLOT_SET_BODY, "AvatarDeco/A02_41_0009", 9)
	av.resolve_composite_layers()
	_expect_eq(av.avatar_layer_paths[GOAvatar.SLOT_BODY_C], "AvatarDeco/A02_41_0009", "override.s11_replaces_s4")
	_expect_eq(av.avatar_layer_paths[GOAvatar.SLOT_CLOTH_ACC], "", "override.s11_clears_s6")

	# Slot 12 (code 22) overrides slot 4 and clears slots 2, 3, 6
	av.clear_avatar_deco_slots()
	av.set_avatar_deco_slot(GOAvatar.SLOT_SET_FULL, "AvatarDeco/A02_22_0007", 7)
	av.resolve_composite_layers()
	_expect_eq(av.avatar_layer_paths[GOAvatar.SLOT_BODY_C], "AvatarDeco/A02_22_0007", "override.s12_replaces_s4")
	_expect_eq(av.avatar_layer_paths[GOAvatar.SLOT_HEAD_B], "Character/C02_B", "override.s12_resets_s2_to_base")
	_expect_eq(av.avatar_layer_paths[GOAvatar.SLOT_CLOTH_ACC], "", "override.s12_clears_s6")

	# Char 5, 10, 14 default AvatarDeco fallbacks (0x0058EF7E + sub_58E2DA BomberAttr[5]='Character/C06')
	var av5 := GOAvatar.new()
	av5.set_character_prefix("Character/C06", 5)
	_expect_eq(av5.avatar_layer_paths[GOAvatar.SLOT_FACE_ACC], "AvatarDeco/A06_30_0001", "default.char5_slot3")

	var av10 := GOAvatar.new()
	av10.set_character_prefix("Character/C10", 10)
	_expect_eq(av10.avatar_layer_paths[GOAvatar.SLOT_CLOTH_ACC], "AvatarDeco/A10_60_0001", "default.char10_slot6")

	var av14 := GOAvatar.new()
	av14.set_character_prefix("Character/C17", 14)
	_expect_eq(av14.avatar_layer_paths[GOAvatar.SLOT_FACE_ACC], "AvatarDeco/A06_30_0010", "default.char14_slot3")

	# Cosmetic loadout separates compatible AvatarDeco/* into 13 slots and ignores CharDeco/*
	av.apply_cosmetic_loadout_to_avatar_slots({
		"head": {"resolved_template": "AvatarDeco/A02_10_0001"},
		"accessory": {"resolved_template": "CharDeco/CharDeco_A0012"},
	}, 6)
	_expect_eq(av.avatar_layer_paths[GOAvatar.SLOT_BACK_ACC], "AvatarDeco/A02_10_0001", "loadout.avatar_deco_slot1_c02")


func _test_avatar_group_compatibility_sub_970bbc() -> void:
	_expect_eq(GOAvatar.is_avatar_group_compatible(2, 2), true, "compat.a02_on_c02")
	_expect_eq(GOAvatar.is_avatar_group_compatible(2, 1), false, "compat.a02_rejected_on_c01")
	_expect_eq(GOAvatar.is_avatar_group_compatible(2, 0), false, "compat.a02_rejected_on_c00")
	_expect_eq(GOAvatar.is_avatar_group_compatible(6, 12), true, "compat.a06_allowed_on_c12")
	_expect_eq(GOAvatar.is_avatar_group_compatible(5, 14), true, "compat.a05_allowed_on_c14")
	_expect_eq(GOAvatar.is_avatar_group_compatible(8, 15), true, "compat.a08_allowed_on_c15")
	_expect_eq(GOAvatar.is_avatar_group_compatible(8, 12), false, "compat.a08_rejected_on_c12")

	# Incompatible A02_10_0001 and A02_41_0001 must be rejected on C01, C00, C03, N01
	for cid: int in [1, 0, 3, CharacterCatalog.CHAR_N01]:
		var code: String = CharacterCatalog.get_char_code(cid)
		var av := GOAvatar.new()
		av.set_character_prefix("Character/%s" % code, cid)
		av.set_avatar_deco_slot(GOAvatar.SLOT_BACK_ACC, "AvatarDeco/A02_10_0001", 2001)
		av.set_avatar_deco_slot(GOAvatar.SLOT_SET_BODY, "AvatarDeco/A02_41_0001", 2101)
		av.resolve_composite_layers()
		_expect_eq(av.avatar_layer_paths[GOAvatar.SLOT_BACK_ACC], "", "compat.reject_a02_slot1_on_%s" % code)
		_expect_eq(av.avatar_layer_paths[GOAvatar.SLOT_BODY_C], "", "compat.reject_a02_slot4_on_%s" % code)
		_expect_eq(av.avatar_layer_paths[GOAvatar.SLOT_BASE_A], "Character/%s_A" % code, "compat.keep_slot0_on_%s" % code)


func _register_mock_sprite(db: CatalogDB, sprite_rel: String) -> Texture2D:
	var tex := PlaceholderTexture2D.new()
	tex.size = Vector2(40.0, 52.0)
	db._sprite_cache[sprite_rel] = {
		"_base_dir": "mock://",
		"frames": [{"file": "frame_0000.png", "offset": [0, 0], "flag": 0}],
	}
	db._texture_cache["%s#0" % sprite_rel] = {
		"texture": tex,
		"offset": Vector2.ZERO,
		"flag": 0,
		"extra": [],
	}
	return tex


func _make_mock_state(st_name: String, sprite_rel: String) -> Dictionary:
	if sprite_rel.is_empty():
		return {"state": st_name, "sprite": "", "frames": []}
	return {"state": st_name, "sprite": sprite_rel, "frames": [{"index": 0, "delay": 4}]}


func _build_mock_c02_and_deco_db() -> CatalogDB:
	var db := CatalogDB.new()

	# Register C02_A, C02_B, C02_C with 48 states matching ObjectTable single-body + directional parts
	var a_states: Array = []
	var b_states: Array = []
	var c_states: Array = []
	for st in range(48):
		a_states.append(_make_mock_state("S%02d" % st, "Character/C02-WalkDown_ALayerStatic"))
		b_states.append(_make_mock_state("S%02d" % st, "Character/C02-WalkDown_BLayerStatic"))
		c_states.append(_make_mock_state("S%02d" % st, "Character/C02-WalkDown_CLayerStatic"))

	# Register sprites for WalkDown, WalkLeft, WalkUp (Up leaves _A blank), Blink, Hurrah, StopDown, single-body states, and Hedgehog
	var sprites_to_mock: Array[String] = [
		"Character/C02-WalkDown_ALayerStatic",
		"Character/C02-WalkDown_ALayerAdjust",
		"Character/C02-WalkDown_BLayerStatic",
		"Character/C02-WalkDown_BLayerAdjust",
		"Character/C02-WalkDown_CLayerStatic",
		"Character/C02-WalkDown_CLayerAdjust",
		"Character/C02-WalkLeft_ALayerStatic",
		"Character/C02-WalkLeft_BLayerStatic",
		"Character/C02-WalkLeft_CLayerStatic",
		"Character/C02-WalkUp_BLayerStatic",
		"Character/C02-WalkUp_CLayerStatic",
		"Character/C02-DieLayerStatic",
		"Character/C02-FaintLayerStatic",
		"Character/C02-LockingLayerStatic",
		"Character/C02-GhostLayerStatic",
		"Character/C02-HedgehogLayerStatic",
		"Character/C01-WalkDown_ALayerStatic",
		"Character/C01-WalkLeft_ALayerStatic",
		"AvatarDeco/A02_10_0001_0LayerStatic",
		"AvatarDeco/A02_10_0001_0LayerAdjust",
		"AvatarDeco/A02_41_0001_0LayerStatic",
		"AvatarDeco/A02_41_0001_0LayerAdjust",
	]
	for srel: String in sprites_to_mock:
		_register_mock_sprite(db, srel)

	# State 0 (Blink), 3 (Hurrah), 15 (StopD) -> Down A/B/C
	for front_st: int in [0, 3, 15]:
		a_states[front_st] = _make_mock_state("Front", "Character/C02-WalkDown_ALayerStatic")
		b_states[front_st] = _make_mock_state("Front", "Character/C02-WalkDown_BLayerStatic")
		c_states[front_st] = _make_mock_state("Front", "Character/C02-WalkDown_CLayerStatic")

	# Single-body states: 1=Die, 2=Faint, 25=Locking, 43=Ghost, 44=GhostWalk
	a_states[1] = _make_mock_state("01 Die", "Character/C02-DieLayerStatic")
	b_states[1] = _make_mock_state("01 Die", "Character/C02-DieLayerStatic")
	c_states[1] = _make_mock_state("01 Die", "Character/C02-DieLayerStatic")
	a_states[2] = _make_mock_state("02 Faint", "Character/C02-FaintLayerStatic")
	b_states[2] = _make_mock_state("02 Faint", "Character/C02-FaintLayerStatic")
	c_states[2] = _make_mock_state("02 Faint", "Character/C02-FaintLayerStatic")
	a_states[25] = _make_mock_state("25 Locking", "Character/C02-LockingLayerStatic")
	b_states[25] = _make_mock_state("25 Locking", "Character/C02-LockingLayerStatic")
	c_states[25] = _make_mock_state("25 Locking", "Character/C02-LockingLayerStatic")
	a_states[43] = _make_mock_state("43 GhostIn", "Character/C02-GhostLayerStatic")
	a_states[44] = _make_mock_state("44 GhostWalk", "Character/C02-GhostLayerStatic")

	# State 20 (WalkLeft) & 21 (WalkUp)
	a_states[20] = _make_mock_state("20 WalkLeft", "Character/C02-WalkLeft_ALayerStatic")
	b_states[20] = _make_mock_state("20 WalkLeft", "Character/C02-WalkLeft_BLayerStatic")
	c_states[20] = _make_mock_state("20 WalkLeft", "Character/C02-WalkLeft_CLayerStatic")
	a_states[21] = _make_mock_state("21 WalkUp", "")
	b_states[21] = _make_mock_state("21 WalkUp", "Character/C02-WalkUp_BLayerStatic")
	c_states[21] = _make_mock_state("21 WalkUp", "Character/C02-WalkUp_CLayerStatic")

	# State 39 (custom Hedgehog check): slot 0 sprite contains "Hedgehog"
	a_states[39] = _make_mock_state("39 Hedgehog", "Character/C02-HedgehogLayerStatic")
	b_states[39] = _make_mock_state("39 Hedgehog", "Character/C02-HedgehogLayerStatic")
	c_states[39] = _make_mock_state("39 Hedgehog", "Character/C02-HedgehogLayerStatic")

	db._by_name["Character/C02_A"] = {"table": "mock", "id": 1, "name": "Character/C02_A", "states": a_states}
	db._by_name["Character/C02_B"] = {"table": "mock", "id": 2, "name": "Character/C02_B", "states": b_states}
	db._by_name["Character/C02_C"] = {"table": "mock", "id": 3, "name": "Character/C02_C", "states": c_states}

	# 2-state Display-only AvatarDeco entries in CharTEObjectTable
	db._by_name["AvatarDeco/A02_10_0001"] = {
		"table": "charte",
		"id": 100,
		"name": "AvatarDeco/A02_10_0001",
		"states": [
			_make_mock_state("00", "AvatarDeco/A02_10_0001_0LayerStatic"),
			_make_mock_state("01", "AvatarDeco/A02_10_0001_0LayerAdjust"),
		],
	}
	db._by_name["AvatarDeco/A02_41_0001"] = {
		"table": "charte",
		"id": 101,
		"name": "AvatarDeco/A02_41_0001",
		"states": [
			_make_mock_state("00", "AvatarDeco/A02_41_0001_0LayerStatic"),
			_make_mock_state("01", "AvatarDeco/A02_41_0001_0LayerAdjust"),
		],
	}
	return db


func _test_single_body_states_sub_5c9ff4() -> void:
	var db: CatalogDB = _build_mock_c02_and_deco_db()
	var b := GOBomber.new()
	b.set_char_id_and_avatar(6, GameplayEnums.ETeamColor.TEAM_RED)
	b.set_valid(true)
	b.set_pos(40, 80)
	b.sync_last_update_pos()

	var bv := GOBomberView.new()
	bv._ready()
	bv.is_ally_of_local_viewer = true
	bv.bind_bomber(b, db)

	# Normal 3-part WalkDown renders slots 0, 2, 4
	b.state = GOBomber.STATE_WALK_BASE + GOBomberBase.DIR_DOWN
	bv.sync_from_sim(0)
	_expect_eq(_slot_indices_from_diag(CharStateTestSceneScript.format_visible_slot_diagnostics(bv)), "0,2,4", "sub5c9ff4.walkdown_3part_all")

	# WalkUp hides blank _A and renders _B & _C (S or SA depending on disk LayerAdjust)
	b.state = GOBomber.STATE_WALK_BASE + GOBomberBase.DIR_UP
	bv.sync_from_sim(0)
	_expect_eq(_slot_indices_from_diag(CharStateTestSceneScript.format_visible_slot_diagnostics(bv)), "2,4", "sub5c9ff4.walkup_b_c_only")

	# Single-body states (1=Die, 2=Faint, 25=Locking, 43=GhostIn, 44=GhostWalk) + Hedgehog sprite render ONLY slot 0
	b.ghost_flag = false
	for sb_state: int in [1, 2, 25, 43, 44, 39]:
		b.state = sb_state
		if sb_state == 44:
			b.ghost_flag = true
		else:
			b.ghost_flag = false
		bv.sync_from_sim(0)
		_expect_eq(_slot_indices_from_diag(CharStateTestSceneScript.format_visible_slot_diagnostics(bv)), "0", "sub5c9ff4.single_body_state_%d_slot0_only" % sb_state)

	bv.free()


func _test_bomber_die_blank_frame_renders_nothing() -> void:
	var db: CatalogDB = _build_mock_c02_and_deco_db()
	_register_mock_sprite(db, "Shadow/Shadow")
	_register_mock_sprite(db, "Bomb/Bubble00")

	# Configure Character/C02-DieLayerStatic and C02-DieLayerAdjust to end on a blank frame (file=null) matching ObjectTable Die [13,1],[10,1],[13,1]
	db._sprite_cache["Character/C02-DieLayerStatic"] = {
		"_base_dir": "mock://",
		"frames": [
			{"file": "frame_0000.png", "offset": [0, 0], "flag": 0},
			{"file": null, "offset": [0, 0], "flag": 0},
		],
	}
	db._sprite_cache["Character/C02-DieLayerAdjust"] = {
		"_base_dir": "mock://",
		"frames": [
			{"file": "frame_0000.png", "offset": [0, 0], "flag": 0},
			{"file": null, "offset": [0, 0], "flag": 0},
		],
	}
	var c02_a_entry: Dictionary = db._by_name["Character/C02_A"] as Dictionary
	var a_states: Array = c02_a_entry["states"] as Array
	a_states[GOBomber.STATE_DIE] = {
		"state": "01 Die",
		"sprite": "Character/C02-DieLayerStatic",
		"frames": [{"index": 0, "delay": 10}, {"index": 1, "delay": 1}],
	}

	var b := GOBomber.new()
	b.set_char_id_and_avatar(6, GameplayEnums.ETeamColor.TEAM_RED)
	b.set_valid(true)
	b.set_pos(40, 80)
	b.sync_last_update_pos()

	var bubble := GOBubble.new(0, 150)
	bubble.attach_to_bomber(b, 150)
	var id_tag := GOIdTag.new("BazziPro")
	id_tag.bind_to_bomber(b)

	var bv := GOBomberView.new()
	bv._ready()
	bv.bind_bomber(b, db)
	bv.bound_bubble = bubble
	bv.bound_id_tag = id_tag

	# Alive WalkDown shows shadow, id tag, and composite avatar
	b.state = GOBomber.STATE_WALK_BASE + GOBomberBase.DIR_DOWN
	bv.sync_from_sim(0)
	_expect_eq(bv.has_visible_avatar_sprite(), true, "die_blank.alive_has_avatar")
	_expect_eq(bv._shadow_sprite.visible, true, "die_blank.alive_has_shadow")
	_expect_eq(bv._id_tag_label.visible, true, "die_blank.alive_has_id_tag")

	# STATE_DIE frame 0 shows Die frame 0 only, hiding shadow/id tag/bubble while dead
	b.is_dead = true
	b.state = GOBomber.STATE_DIE
	b.anim_index = 0
	bv.sync_from_sim(0)
	_expect_eq(bv.has_visible_avatar_sprite(), true, "die_blank.frame0_visible")
	_expect_eq(bv._shadow_sprite.visible, false, "die_blank.frame0_hides_shadow")
	_expect_eq(bv._id_tag_label.visible, false, "die_blank.frame0_hides_id_tag")
	_expect_eq(bv._bubble_sprite.visible, false, "die_blank.frame0_hides_bubble")

	# STATE_DIE last blank frame MUST render nothing (never fallback to state 0 Blink) and keep shadow/id tag/bubble hidden
	b.anim_index = 1
	bv.sync_from_sim(0)
	_expect_eq(bv.has_visible_avatar_sprite(), false, "die_blank.last_frame_no_avatar_sprite")
	_expect_eq(bv._shadow_sprite.visible, false, "die_blank.last_frame_hides_shadow")
	_expect_eq(bv._id_tag_label.visible, false, "die_blank.last_frame_hides_id_tag")
	_expect_eq(bv._bubble_sprite.visible, false, "die_blank.last_frame_hides_bubble")

	bv.free()

	# Also verify against real CatalogDB ObjectTable when Assets/fx is mounted on disk
	var real_db := CatalogDB.new()
	real_db.load_all()
	var c00_entry: Dictionary = real_db.get_by_name("Character/C00_A")
	if not c00_entry.is_empty():
		var c00_states: Array = c00_entry.get("states", []) as Array
		if GOBomber.STATE_DIE < c00_states.size():
			var die_frames: Array = (c00_states[GOBomber.STATE_DIE] as Dictionary).get("frames", []) as Array
			if not die_frames.is_empty():
				var rb := GOBomber.new()
				rb.set_char_id_and_avatar(0, GameplayEnums.ETeamColor.TEAM_RED)
				rb.set_valid(true)
				rb.set_pos(40, 80)
				rb.sync_last_update_pos()
				real_db.bind_game_object(rb, rb.template_name)
				var rbv := GOBomberView.new()
				rbv._ready()
				rbv.bind_bomber(rb, real_db)
				rb.is_dead = true
				rb.set_state_and_reset(GOBomber.STATE_DIE)
				rb.do_not_repeat_flag = 1
				rb.anim_index = die_frames.size() - 1
				rbv.sync_from_sim(0)
				_expect_eq(rbv.has_visible_avatar_sprite(), false, "die_blank.real_c00_last_frame_no_avatar_sprite")
				rbv.free()


func _test_match_controller_death_flow_vanishes() -> void:
	var db: CatalogDB = _build_mock_c02_and_deco_db()
	_register_mock_sprite(db, "Shadow/Shadow")
	_register_mock_sprite(db, "Bomb/Bubble00")
	db._sprite_cache["Character/C02-DieLayerStatic"] = {
		"_base_dir": "mock://",
		"frames": [
			{"file": "frame_0000.png", "offset": [0, 0], "flag": 0},
			{"file": null, "offset": [0, 0], "flag": 0},
		],
	}
	db._sprite_cache["Character/C02-DieLayerAdjust"] = {
		"_base_dir": "mock://",
		"frames": [
			{"file": "frame_0000.png", "offset": [0, 0], "flag": 0},
			{"file": null, "offset": [0, 0], "flag": 0},
		],
	}
	var c02_a_entry: Dictionary = db._by_name["Character/C02_A"] as Dictionary
	var a_states: Array = c02_a_entry["states"] as Array
	a_states[GOBomber.STATE_DIE] = {
		"state": "01 Die",
		"sprite": "Character/C02-DieLayerStatic",
		"frames": [{"index": 0, "delay": 4}, {"index": 1, "delay": 1}],
	}

	var rows: Array = []
	for _r in range(7):
		var row: Array = []
		for _c in range(7):
			row.append({"ground": 0, "object": -1})
		rows.append(row)
	var m_data: Dictionary = {"cols": 7, "rows": 7, "spawns": [[1, 1], [5, 5]], "grid": rows, "items": [], "item_drop_rate": 0}
	var d_ctx := AppContext.new()
	var d_router := StageRouter.new(d_ctx)
	var mc: MatchController = d_router.start_quick_match(m_data, {}, "DeathFlowTest", 1, 100, 11)
	var p0: GOBomber = mc.bombers[0]
	p0.set_char_id_and_avatar(2, GameplayEnums.ETeamColor.TEAM_RED)
	db.bind_game_object(p0, p0.template_name)

	var bv := GOBomberView.new()
	bv._ready()
	bv.bind_bomber(p0, db)
	bv.bound_id_tag = mc.id_tags[0] if not mc.id_tags.is_empty() else null
	p0.state = GOBomber.STATE_WALK_BASE + GOBomberBase.DIR_DOWN
	bv.sync_from_sim(0)
	_expect_eq(bv.has_visible_avatar_sprite(), true, "death_flow.alive_visible_before_kill")

	mc._kill_bomber(0)
	var ever_reverted_to_blink: bool = false
	for _t in range(120):
		d_router.step_tick(200 + _t * GameObject.TICK_MS)
		bv.sync_from_sim(0)
		if p0.state == GOBomber.STATE_BLINK:
			ever_reverted_to_blink = true

	_expect_eq(ever_reverted_to_blink, false, "death_flow.never_reverts_to_blink")
	_expect_eq(p0.is_valid, false, "death_flow.bomber_invalid_after_die")
	_expect_eq(bv.has_visible_avatar_sprite(), false, "death_flow.no_avatar_sprite_after_die")
	_expect_eq(bv._shadow_sprite.visible, false, "death_flow.no_shadow_after_die")
	_expect_eq(bv._bubble_sprite.visible, false, "death_flow.no_bubble_after_die")
	_expect_eq(bv._id_tag_label.visible, false, "death_flow.no_id_tag_after_die")
	bv.free()


func _test_display_avatar_deco_directional_fallback() -> void:
	var db: CatalogDB = _build_mock_c02_and_deco_db()
	_expect_eq(db.has_avatar_deco_object_state("AvatarDeco/A02_41_0001", 0), true, "deco.2state_allows_state0")
	_expect_eq(db.has_avatar_deco_object_state("AvatarDeco/A02_41_0001", 20), false, "deco.2state_rejects_state20")

	var b := GOBomber.new()
	b.set_char_id_and_avatar(6, GameplayEnums.ETeamColor.TEAM_RED)
	b.set_valid(true)
	b.set_pos(40, 80)
	b.sync_last_update_pos()
	b.set_avatar_deco_slot(GOAvatar.SLOT_BACK_ACC, "AvatarDeco/A02_10_0001", 2001)
	b.set_avatar_deco_slot(GOAvatar.SLOT_SET_BODY, "AvatarDeco/A02_41_0001", 2101)
	b.resolve_composite_layers()

	var bv := GOBomberView.new()
	bv._ready()
	bv.bind_bomber(b, db)

	var deco_tex: Texture2D = (db._texture_cache["AvatarDeco/A02_41_0001_0LayerStatic#0"] as Dictionary).get("texture", null) as Texture2D
	var walkl_c_tex: Texture2D = (db._texture_cache["Character/C02-WalkLeft_CLayerStatic#0"] as Dictionary).get("texture", null) as Texture2D

	# Front-facing Blink (0), Hurrah (3), StopD (15), and portrait_mode allow Display AvatarDeco
	for front_st: int in [0, 3, 15]:
		bv.portrait_mode = false
		b.state = front_st
		bv.sync_from_sim(0)
		_expect_eq(bv._avatar_static_sprites[GOAvatar.SLOT_BACK_ACC].visible, true, "deco.front_st_%d_slot1_visible" % front_st)
		_expect_eq(bv._avatar_static_sprites[GOAvatar.SLOT_BODY_C].texture == deco_tex, true, "deco.front_st_%d_slot4_uses_deco" % front_st)

	bv.portrait_mode = true
	b.state = 20
	bv.sync_from_sim(0)
	_expect_eq(bv._avatar_static_sprites[GOAvatar.SLOT_BODY_C].texture == deco_tex, true, "deco.portrait_mode_uses_deco")
	bv.portrait_mode = false

	# Directional/action states (WalkL=20, RideD=7, ThrowL=16, Slide=27, Drill=35) must NOT freeze front Display AvatarDeco:
	# Slot 1 hides (empty base), Slot 4 falls back to Character/C02_C base sprite
	for act_st: int in [20, 7, 16, 27, 35]:
		b.state = act_st
		bv.sync_from_sim(0)
		_expect_eq(bv._avatar_static_sprites[GOAvatar.SLOT_BACK_ACC].visible, false, "deco.action_st_%d_slot1_hidden" % act_st)
		_expect_eq(bv._avatar_static_sprites[GOAvatar.SLOT_BODY_C].visible, true, "deco.action_st_%d_slot4_base_visible" % act_st)
		_expect_eq(bv._avatar_static_sprites[GOAvatar.SLOT_BODY_C].texture != deco_tex, true, "deco.action_st_%d_slot4_not_frozen_deco" % act_st)
		if act_st == 20:
			_expect_eq(bv._avatar_static_sprites[GOAvatar.SLOT_BODY_C].texture == walkl_c_tex, true, "deco.walkl_slot4_fallback_c02_c")

	bv.free()


func _test_char_state_visual_test_scene() -> void:
	var cli: Dictionary = CharStateTestSceneScript.parse_cli_args(PackedStringArray(["C01", "C02", "--out", "/tmp/char_shots", "--team", "1"]))
	_expect_eq(cli.get("codes", []), ["C01", "C02"], "visual_scene.cli_codes")
	_expect_eq(cli.get("out", ""), "/tmp/char_shots", "visual_scene.cli_out")
	_expect_eq(int(cli.get("team", -1)), 1, "visual_scene.cli_team")

	var scene = CharStateTestSceneScript.new()
	scene.set_catalog_for_test(_build_mock_c02_and_deco_db())
	scene.rebuild_for_char("C02")
	_expect_eq(scene.size, Vector2(800.0, 600.0), "visual_scene.viewport_800x600")
	_expect_eq(scene.get_cell_count(), 24, "visual_scene.24_cells")

	var expected_labels: Array[String] = [
		"0:Blink", "1:Die", "2:Faint", "3:Hurrah",
		"12:StopL", "13:StopU", "14:StopR", "15:StopD",
		"20:WalkL", "21:WalkU", "22:WalkR", "23:WalkD",
		"4:RideL", "5:RideU", "6:RideR", "7:RideD",
		"16:ThrowL", "19:ThrowD", "24:Start", "25:Trap",
		"27:Slide", "35:Drill", "43:GhostIn", "44:GhostWalk",
	]
	_expect_eq(scene.get_cell_labels(), expected_labels, "visual_scene.exact_24_labels")

	var in_bounds: bool = true
	for i in range(scene.get_cell_count()):
		var rec: Dictionary = scene.get_cell_record(i)
		var cell: Control = rec.get("cell", null) as Control
		if cell == null or cell.position.x < 0.0 or cell.position.y < 0.0 or (cell.position.x + cell.size.x) > 800.0 or (cell.position.y + cell.size.y) > 600.0:
			in_bounds = false
			break
	_expect_eq(in_bounds, true, "visual_scene.all_cells_inside_800x600")

	var trap_rec: Dictionary = scene.get_cell_record(19)
	var trap_bv: GOBomberView = trap_rec.get("view", null) as GOBomberView
	var trap_b: GOBomber = trap_rec.get("bomber", null) as GOBomber
	_expect_eq(trap_b != null and trap_b.is_trapped and trap_bv != null and trap_bv.bound_bubble is GOBubble, true, "visual_scene.trap_binds_go_bubble")

	var ride_rec: Dictionary = scene.get_cell_record(12)
	var ride_b: GOBomber = ride_rec.get("bomber", null) as GOBomber
	_expect_eq(ride_b != null and ride_b.is_mounted_ship and ride_b.ship is GOShip, true, "visual_scene.ride_mounts_go_ship")

	var diags: Array[String] = scene.get_cell_slot_diagnostics()
	_expect_eq(_slot_indices_from_diag(diags[0]), "0,2,4", "visual_scene.c02_blink_diag")
	_expect_eq(_slot_indices_from_diag(diags[1]), "0", "visual_scene.c02_die_diag")
	_expect_eq(_slot_indices_from_diag(diags[19]), "0", "visual_scene.c02_trap_diag")

	scene.free()


func _test_character_folder_parser_and_adjust_derivation() -> void:
	var p1: Dictionary = CatalogDB.parse_character_folder_name("B01-AttackB_Down_ALayerStatic")
	_expect_eq(p1.get("char_code", ""), "B01", "parse.b01_code")
	_expect_eq(p1.get("state_key", ""), "AttackB_Down", "parse.b01_state")
	_expect_eq(p1.get("part", ""), "A", "parse.b01_part")
	_expect_eq(p1.get("pass", ""), "static", "parse.b01_pass")

	var p2: Dictionary = CatalogDB.parse_character_folder_name("C00-WalkDown_BLayerAdjust")
	_expect_eq(p2.get("char_code", ""), "C00", "parse.c00_code")
	_expect_eq(p2.get("state_key", ""), "WalkDown", "parse.c00_state")
	_expect_eq(p2.get("part", ""), "B", "parse.c00_part")
	_expect_eq(p2.get("pass", ""), "adjust", "parse.c00_pass")

	var p3: Dictionary = CatalogDB.parse_character_folder_name("C00-DieLayerStatic")
	_expect_eq(p3.get("char_code", ""), "C00", "parse.die_code")
	_expect_eq(p3.get("state_key", ""), "Die", "parse.die_state")
	_expect_eq(p3.get("part", ""), "", "parse.die_shared_part")
	_expect_eq(p3.get("pass", ""), "static", "parse.die_pass")

	var p4: Dictionary = CatalogDB.parse_character_folder_name("N18-AttackLayerStatic")
	_expect_eq(p4.get("char_code", ""), "N18", "parse.n18_code")
	_expect_eq(p4.get("state_key", ""), "Attack", "parse.n18_state")

	_expect_eq(
		CatalogDB.derive_adjust_sprite_rel("Character/B01-AttackB_Down_ALayerStatic"),
		"Character/B01-AttackB_Down_ALayerAdjust",
		"derive.layer_static_to_adjust"
	)


func _test_bomber_c_render_helpers() -> void:
	var b := GOBomber.new()
	b.set_char_id_and_avatar(CharacterCatalog.CHAR_B01)
	_expect_eq(b.avatar_prefix, "Character/B01", "bomber.b01_prefix")
	_expect_eq(b.avatar_layer_paths[0], "Character/B01_A", "bomber.b01_slot0")
	_expect_eq(b.template_name, "Character/B01_A", "bomber.b01_template_name")
	_expect_eq(b.bubble_fx != null and b.bubble_fx.template_name == "Bomb/Bubble", true, "bomber.bubble_fx_template")
	_expect_eq(b.is_char_deco_behind_dir(GOBomberBase.DIR_DOWN), true, "bomber.char_deco_behind_down")
	_expect_eq(b.is_char_deco_behind_dir(GOBomberBase.DIR_UP), false, "bomber.char_deco_front_up")

	# Ship invulnerability blink helper (0x0059923A)
	b.is_mounted_ship = true
	b.ship.set_valid(true)
	b.invuln_timer = 5
	_expect_eq(b.is_ship_blink_visible(), false, "bomber.ship_invuln_blink_off")
	b.invuln_timer = 2
	_expect_eq(b.is_ship_blink_visible(), true, "bomber.ship_invuln_blink_on")
	b.invuln_timer = 0
	_expect_eq(b.is_ship_blink_visible(), true, "bomber.ship_no_invuln_always_on")


func _test_bubble_opacity_and_locked_in_animation() -> void:
	# 1. CGOBubble::Draw (sub_574463) alpha formulas
	_expect_eq(is_equal_approx(GOBomberView.compute_bubble_alpha(0, 0), 128.0 / 256.0), true, "bubble.alpha_lock_base")
	_expect_eq(is_equal_approx(GOBomberView.compute_bubble_alpha(0, 150), 128.0 / 256.0), true, "bubble.alpha_lock_at_150")
	_expect_eq(is_equal_approx(GOBomberView.compute_bubble_alpha(0, 175), 183.0 / 256.0), true, "bubble.alpha_lock_ramp_175")
	_expect_eq(is_equal_approx(GOBomberView.compute_bubble_alpha(0, 220), 1.0), true, "bubble.alpha_lock_clamped_256")
	_expect_eq(is_equal_approx(GOBomberView.compute_bubble_alpha(1, 0), 196.0 / 256.0), true, "bubble.alpha_explive_196")
	_expect_eq(is_equal_approx(GOBomberView.compute_bubble_alpha(2, 0), 196.0 / 256.0), true, "bubble.alpha_expkill_196")

	# 2. CGOBomber::DrawLockedIn (sub_596F58) bobbing gate + triangle wave + frame cadence
	_expect_eq(GOBomberView.compute_locked_in_bob_offset(15, 0, 3), Vector2i.ZERO, "bubble.bob_waits_for_inflate")
	_expect_eq(GOBomberView.compute_locked_in_bob_offset(0, 2, 3), Vector2i(-1, -3), "bubble.bob_t0")
	_expect_eq(GOBomberView.compute_locked_in_bob_offset(15, 2, 3), Vector2i(1, 0), "bubble.bob_t15")
	_expect_eq(GOBomberView.compute_locked_in_bob_offset(30, 2, 3), Vector2i(-1, 3), "bubble.bob_t30")
	_expect_eq(GOBomberView.compute_locked_in_frame_index(0, 2), 0, "bubble.char_frame_0")
	_expect_eq(GOBomberView.compute_locked_in_frame_index(4, 2), 1, "bubble.char_frame_4")
	_expect_eq(GOBomberView.compute_locked_in_frame_index(8, 2), 0, "bubble.char_frame_8")

	# 3. GOBomberView visual sync: Bomb/Bubble alias, delay=-1 hold, 0.85 squish, alpha, and reset on release
	var db: CatalogDB = _build_mock_c02_and_deco_db()
	_register_mock_sprite(db, "Shadow/Shadow")
	var bub_tex: Texture2D = _register_mock_sprite(db, "Bomb/Bubble00")
	db._sprite_cache["Bomb/Bubble00"]["frames"] = [
		{"file": "frame_0000.png", "offset": [10, 10], "flag": 0},
		{"file": "frame_0000.png", "offset": [10, 10], "flag": 0},
		{"file": "frame_0000.png", "offset": [10, 10], "flag": 0},
	]
	for _bfi in range(3):
		db._texture_cache["Bomb/Bubble00#%d" % _bfi] = {"texture": bub_tex, "offset": Vector2(10, 10), "flag": 0}
	var b_entry: Dictionary = db.get_by_name("Bomb/Bubble")
	_expect_eq(not b_entry.is_empty(), true, "bubble.catalog_resolves_bomb_bubble_alias")
	var b_frames: Array = ((b_entry.get("states", []) as Array)[0] as Dictionary).get("frames", []) as Array
	_expect_eq(int((b_frames[b_frames.size() - 1] as Dictionary).get("delay", 0)), -1, "bubble.synth_last_frame_delay_hold")

	var b := GOBomber.new()
	b.set_char_id_and_avatar(6, GameplayEnums.ETeamColor.TEAM_RED)
	b.set_valid(true)
	b.set_pos(40, 80)
	b.sync_last_update_pos()
	b.trap_bubble_state = 0
	b.set_state_and_reset(GOBomber.STATE_LOCKED_IN)

	var bub := GOBubble.new(0, 220)
	bub.attach_to_bomber(b, 220)
	db.bind_game_object(bub, "Bomb/Bubble")

	var bv := GOBomberView.new()
	bv._ready()
	bv.bind_bomber(b, db)
	bv.bound_bubble = bub
	bv.sync_from_sim(0)
	_expect_eq(bv._bubble_sprite.visible, true, "bubble.view_visible_in_trap")
	_expect_eq(is_equal_approx(bv._bubble_sprite.modulate.a, 0.5), true, "bubble.view_alpha_initial_half")
	_expect_eq(is_equal_approx(bv._avatar_static_sprites[0].scale.x, 0.85), true, "bubble.view_char_squish_x")
	_expect_eq(is_equal_approx(bv._avatar_static_sprites[0].scale.y, 0.85), true, "bubble.view_char_squish_y")
	_expect_eq(bv._bubble_sprite.position.y, 0.0, "bubble.view_no_bob_before_inflate_end")

	for _i in range(180):
		b.step_anim()
		bub.step_bubble(b)
	bv.sync_from_sim(0)
	_expect_eq(bub.anim_index, 2, "bubble.holds_final_inflate_frame")
	_expect_eq(bv._bubble_sprite.modulate.a > 0.5, true, "bubble.view_alpha_ramps_after_150")

	# Rescue starts ExpLive (state 1, alpha 196/256) and resets character scale back to 1.0
	b.trap_bubble_state = -1
	b.play_action_state(GOBomber.STATE_RELEASE, 16)
	bub.begin_rescue_anim(b.pos_x, b.pos_y)
	_expect_eq(bub.is_valid and bub.state == 1, true, "bubble.begin_rescue_anim_state_1")
	_expect_eq(is_equal_approx(GOBomberView.compute_bubble_alpha(bub.state, bub.anim_counter), 196.0 / 256.0), true, "bubble.rescue_alpha_196")
	bv.sync_from_sim(0)
	_expect_eq(is_equal_approx(bv._avatar_static_sprites[0].scale.x, 1.0), true, "bubble.view_resets_scale_on_release")
	bv.free()


func _test_shop_bomber_preview_state() -> void:
	var sb := GOShopBomber.new()
	sb.set_char_id_and_avatar(CharacterCatalog.CHAR_DAO)
	sb.set_preview_dir(GOBomberBase.DIR_RIGHT)
	_expect_eq(sb.get_facing_dir(), GOBomberBase.DIR_RIGHT, "shop.set_preview_dir_right")
	sb.apply_cosmetic_loadout({"bomb": {"resolved_template": "BombDeco/Bomb001"}})
	_expect_eq(sb.get_bomb_deco_template(), "BombDeco/Bomb001", "shop.get_bomb_deco_template")
	sb.play_custom_preview_state("Win", 15)
	_expect_eq(sb.custom_state_name, "Win", "shop.custom_preview_state")


func _test_locked_in_and_blink_state_rules() -> void:
	# 1. CatalogDB synth must map state 25 (LockedIn) to LockingLayerStatic / Faint, NEVER Blink
	var db := CatalogDB.new()
	_register_mock_sprite(db, "Character/C02-WalkDown_ALayerStatic")
	_register_mock_sprite(db, "Character/C02-Blink_ALayerStatic")
	_register_mock_sprite(db, "Character/C02-LockingLayerStatic")
	var c02_synth: Dictionary = db.get_by_name("Character/C02_A")
	var synth_states: Array = c02_synth.get("states", []) as Array
	var lock_st: Dictionary = synth_states[GOBomber.STATE_LOCKED_IN] as Dictionary
	_expect_eq(str(lock_st.get("sprite", "")), "Character/C02-LockingLayerStatic", "synth.state25_uses_locking_layer_static")
	_expect_eq(GOBomberView._sprite_rel_is_single_body("Character/C02-LockingLayerStatic"), true, "view.locking_is_single_body")

	var db_no_lock := CatalogDB.new()
	_register_mock_sprite(db_no_lock, "Character/C03-WalkDown_ALayerStatic")
	_register_mock_sprite(db_no_lock, "Character/C03-Blink_ALayerStatic")
	_register_mock_sprite(db_no_lock, "Character/C03-FaintLayerStatic")
	var c03_synth: Dictionary = db_no_lock.get_by_name("Character/C03_A")
	var c03_lock_st: Dictionary = (c03_synth.get("states", []) as Array)[GOBomber.STATE_LOCKED_IN] as Dictionary
	_expect_eq(str(c03_lock_st.get("sprite", "")), "Character/C03-FaintLayerStatic", "synth.state25_falls_back_faint_never_blink")

	var db_only_blink := CatalogDB.new()
	_register_mock_sprite(db_only_blink, "Character/C99-Blink_ALayerStatic")
	var c99_synth: Dictionary = db_only_blink.get_by_name("Character/C99_A")
	var c99_lock_st: Dictionary = (c99_synth.get("states", []) as Array)[GOBomber.STATE_LOCKED_IN] as Dictionary
	_expect_eq(str(c99_lock_st.get("sprite", "")), "", "synth.state25_never_falls_back_to_blink")

	# 2. MatchController C rules: StopRight stays StopRight; StopDown -> Blink after 90 ticks; LockedIn NEVER -> Blink; Release -> DIR_DOWN -> StopDown -> Blink
	var rows: Array = []
	for _r in range(7):
		var row: Array = []
		for _c in range(7):
			row.append({"ground": 0, "object": -1})
		rows.append(row)
	var m_data: Dictionary = {"cols": 7, "rows": 7, "spawns": [[1, 1], [5, 5]], "grid": rows, "items": [], "item_drop_rate": 0}
	var ctx := AppContext.new()
	var router := StageRouter.new(ctx)
	var mc: MatchController = router.start_quick_match(m_data, {}, "BlinkRulesTest", 0, 100, 1)
	var p0: GOBomber = mc.bombers[0]

	# Facing Right idle for 120 ticks must stay StopRight (14), never Blink (0)
	p0.action_state_ticks = 0
	p0.move_dir = GOBomberBase.DIR_RIGHT
	p0.move_input_dir = -1
	p0.idle_ticks = 0
	for t in range(120):
		router.step_tick(100 + t * GameObject.TICK_MS)
	_expect_eq(p0.state, GOBomber.STATE_STOP_BASE + GOBomberBase.DIR_RIGHT, "rules.stop_right_never_blinks")

	# Trap bomber in water bubble while idle -> stays STATE_LOCKED_IN (25) for 120+ ticks, never Blink
	mc._trap_bomber_in_bubble(0)
	_expect_eq(p0.state, GOBomber.STATE_LOCKED_IN, "rules.trap_enters_locked_in")
	p0.idle_ticks = 120
	p0.custom_state_name = "Blink"
	p0.set_state(GOBomber.STATE_BLINK)
	_expect_eq(p0.state, GOBomber.STATE_LOCKED_IN, "rules.trapped_set_state_locked")
	p0.set_state_and_reset(GOBomber.STATE_BLINK)
	_expect_eq(p0.state, GOBomber.STATE_LOCKED_IN, "rules.trapped_set_state_and_reset_locked")
	p0.play_action_state(GOBomber.STATE_BLINK, 12)
	_expect_eq(p0.state, GOBomber.STATE_LOCKED_IN, "rules.trapped_play_action_state_locked")
	_expect_eq(p0.idle_ticks, 0, "rules.trapped_resets_idle_ticks")
	_expect_eq(p0.action_state_ticks, 0, "rules.trapped_resets_action_state_ticks")
	_expect_eq(p0.custom_state_name, "", "rules.trapped_clears_custom_state_name")
	_expect_eq(p0.get_active_state_name(), "Locking", "rules.trapped_active_state_name_locking")
	var trapped_ever_blinked: bool = false
	for t in range(120):
		router.step_tick(5000 + t * GameObject.TICK_MS)
		if p0.state == GOBomber.STATE_BLINK:
			trapped_ever_blinked = true
	_expect_eq(trapped_ever_blinked, false, "rules.trapped_never_blinks")
	_expect_eq(p0.state, GOBomber.STATE_LOCKED_IN, "rules.trapped_stays_locked_in")

	# Escape bubble -> Release (26) -> forces DIR_DOWN -> StopDown (15) -> Blink (0) after 90 idle ticks
	mc._escape_bubble_for_bomber(0)
	_expect_eq(p0.state, GOBomber.STATE_RELEASE, "rules.escape_plays_release")
	_expect_eq(p0.move_dir, GOBomberBase.DIR_DOWN, "rules.escape_forces_dir_down")
	for t in range(16):
		router.step_tick(10000 + t * GameObject.TICK_MS)
	_expect_eq(p0.state, GOBomber.STATE_STOP_BASE + GOBomberBase.DIR_DOWN, "rules.after_release_enters_stop_down")
	for t in range(90):
		router.step_tick(11000 + t * GameObject.TICK_MS)
	_expect_eq(p0.state, GOBomber.STATE_BLINK, "rules.stop_down_blinks_after_90_ticks")

	# Net snapshot marking bomber trapped locks state back to STATE_LOCKED_IN from STATE_BLINK
	p0.custom_state_name = "Blink"
	mc.apply_net_snapshot({"bombers": [{"slot": 0, "x": p0.pos_x, "y": p0.pos_y, "dir": GOBomberBase.DIR_DOWN, "trapped": true, "dead": false}]})
	_expect_eq(p0.state, GOBomber.STATE_LOCKED_IN, "rules.snapshot_trapped_locks_state")
	_expect_eq(p0.idle_ticks, 0, "rules.snapshot_trapped_resets_idle_ticks")
	_expect_eq(p0.custom_state_name, "", "rules.snapshot_trapped_clears_custom_state")

