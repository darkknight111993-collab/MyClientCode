# @orig_class: CGOAvatar, CGOBomberBase, CGOBomber, CGOGameBomber, CGOShopBomber
class_name TestGOAvatarCParity
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_inheritance_chain()
	_test_slot_code_and_formatting()
	_test_13_slot_overrides_and_char_defaults()
	_test_character_folder_parser_and_adjust_derivation()
	_test_bomber_c_render_helpers()
	_test_shop_bomber_preview_state()
	return _failures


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
	var av := GOAvatar.new()
	av.set_character_prefix("Character/C00", 0)
	_expect_eq(av.avatar_layer_paths[0], "Character/C00_A", "prefix.slot0_A")
	_expect_eq(av.avatar_layer_paths[2], "Character/C00_B", "prefix.slot2_B")
	_expect_eq(av.avatar_layer_paths[4], "Character/C00_C", "prefix.slot4_C")

	# Slot 10 (code 21) overrides slot 2 and resets slot 3
	av.set_avatar_deco_slot(GOAvatar.SLOT_FACE_ACC, "AvatarDeco/A00_30_0001", 1)
	av.set_avatar_deco_slot(GOAvatar.SLOT_SET_HEAD, "AvatarDeco/A00_21_0005", 5)
	av.resolve_composite_layers()
	_expect_eq(av.avatar_layer_paths[GOAvatar.SLOT_HEAD_B], "AvatarDeco/A00_21_0005", "override.s10_replaces_s2")
	_expect_eq(av.avatar_layer_paths[GOAvatar.SLOT_FACE_ACC], "", "override.s10_clears_s3")

	# Slot 11 (code 41) overrides slot 4 and resets slot 6
	av.clear_avatar_deco_slots()
	av.set_avatar_deco_slot(GOAvatar.SLOT_CLOTH_ACC, "AvatarDeco/A00_60_0002", 2)
	av.set_avatar_deco_slot(GOAvatar.SLOT_SET_BODY, "AvatarDeco/A00_41_0009", 9)
	av.resolve_composite_layers()
	_expect_eq(av.avatar_layer_paths[GOAvatar.SLOT_BODY_C], "AvatarDeco/A00_41_0009", "override.s11_replaces_s4")
	_expect_eq(av.avatar_layer_paths[GOAvatar.SLOT_CLOTH_ACC], "", "override.s11_clears_s6")

	# Slot 12 (code 22) overrides slot 4 and clears slots 2, 3, 6
	av.clear_avatar_deco_slots()
	av.set_avatar_deco_slot(GOAvatar.SLOT_SET_FULL, "AvatarDeco/A00_22_0007", 7)
	av.resolve_composite_layers()
	_expect_eq(av.avatar_layer_paths[GOAvatar.SLOT_BODY_C], "AvatarDeco/A00_22_0007", "override.s12_replaces_s4")
	_expect_eq(av.avatar_layer_paths[GOAvatar.SLOT_HEAD_B], "Character/C00_B", "override.s12_resets_s2_to_base")
	_expect_eq(av.avatar_layer_paths[GOAvatar.SLOT_CLOTH_ACC], "", "override.s12_clears_s6")

	# Char 5, 10, 14 default AvatarDeco fallbacks (0x0058EF7E)
	var av5 := GOAvatar.new()
	av5.set_character_prefix("Character/C05", 5)
	_expect_eq(av5.avatar_layer_paths[GOAvatar.SLOT_FACE_ACC], "AvatarDeco/A05_30_0001", "default.char5_slot3")

	var av10 := GOAvatar.new()
	av10.set_character_prefix("Character/C10", 10)
	_expect_eq(av10.avatar_layer_paths[GOAvatar.SLOT_CLOTH_ACC], "AvatarDeco/A10_60_0001", "default.char10_slot6")

	var av14 := GOAvatar.new()
	av14.set_character_prefix("Character/C14", 14)
	_expect_eq(av14.avatar_layer_paths[GOAvatar.SLOT_FACE_ACC], "AvatarDeco/A14_30_0010", "default.char14_slot3")

	# Cosmetic loadout separates AvatarDeco/* into 13 slots and ignores CharDeco/*
	av.apply_cosmetic_loadout_to_avatar_slots({
		"head": {"resolved_template": "AvatarDeco/A02_10_0001"},
		"accessory": {"resolved_template": "CharDeco/CharDeco_A0012"},
	}, 0)
	_expect_eq(av.avatar_layer_paths[GOAvatar.SLOT_BACK_ACC], "AvatarDeco/A02_10_0001", "loadout.avatar_deco_slot1")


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


func _test_shop_bomber_preview_state() -> void:
	var sb := GOShopBomber.new()
	sb.set_char_id_and_avatar(CharacterCatalog.CHAR_DAO)
	sb.set_preview_dir(GOBomberBase.DIR_RIGHT)
	_expect_eq(sb.get_facing_dir(), GOBomberBase.DIR_RIGHT, "shop.set_preview_dir_right")
	sb.apply_cosmetic_loadout({"bomb": {"resolved_template": "BombDeco/Bomb001"}})
	_expect_eq(sb.get_bomb_deco_template(), "BombDeco/Bomb001", "shop.get_bomb_deco_template")
	sb.play_custom_preview_state("Win", 15)
	_expect_eq(sb.custom_state_name, "Win", "shop.custom_preview_state")
