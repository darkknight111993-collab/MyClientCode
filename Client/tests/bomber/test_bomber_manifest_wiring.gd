# Automated manifest alignment, real PNG loading, Shop/Square bomber & Mode subclass verification.
class_name TestBomberManifestWiring
extends RefCounted

var _failures: Array[String] = []


func _check(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)


func run() -> Array[String]:
	_failures.clear()
	var fx_set: Dictionary = _load_manifest_set("res://Assets/fx/manifest.json")
	var charte_set: Dictionary = _load_manifest_set("res://Assets/charte/manifest.json")
	_test_motion_blur_100pct_manifest(fx_set)
	_test_mode_and_view_templates_in_manifest(fx_set)
	_test_real_disk_sample_pngs_and_bomber_view(charte_set)
	_test_shop_and_square_bomber_wiring()
	_test_match_controller_mode_subclasses()
	return _failures


func _load_manifest_set(manifest_path: String) -> Dictionary:
	var out: Dictionary = {}
	if not FileAccess.file_exists(manifest_path):
		return out
	var f: FileAccess = FileAccess.open(manifest_path, FileAccess.READ)
	if f == null:
		return out
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if not (parsed is Dictionary):
		return out
	var files_arr: Array = (parsed as Dictionary).get("files", []) as Array
	for item in files_arr:
		var p: String = str(item.get("path", "")) if item is Dictionary else str(item)
		if not p.is_empty():
			out[p] = true
	return out


func _test_motion_blur_100pct_manifest(fx_set: Dictionary) -> void:
	if not FileAccess.file_exists("res://Assets/fx/manifest.json"):
		return
	_check(not fx_set.is_empty(), "manifest.fx_loaded")
	if fx_set.is_empty():
		return
	var blur_paths: Array[String] = []
	for k in fx_set.keys():
		var p: String = str(k)
		if p.begins_with("MotionBlur/"):
			blur_paths.append(p)
	_check(blur_paths.size() == 246, "manifest.motion_blur_count_246 (actual=%d)" % blur_paths.size())

	# Every single MotionBlur/* path in fx/manifest.json must map to a valid blur ID & hydrate cleanly.
	var unmapped: Array[String] = []
	for p: String in blur_paths:
		var bid: int = GOMotionBlur.get_blur_id_from_code(p)
		if bid == GOMotionBlur.BLUR_NONE:
			unmapped.append(p)
	_check(unmapped.is_empty(), "motion_blur.all_246_paths_mapped (unmapped=%s)" % str(unmapped.slice(0, 5)))

	# Generated templates for standard styles (IDs 4..22) across all 4 dirs must hit manifest entries
	var missing_gen: Array[String] = []
	for bid in range(4, 23):
		for d in range(4):
			var tpl_norm: String = GOMotionBlur.get_manifest_template(bid, d, false, 6, 0)
			var tpl_adv: String = GOMotionBlur.get_manifest_template(bid, d, true, 8, 0)
			if tpl_norm.is_empty() or not fx_set.has(tpl_norm):
				missing_gen.append("id=%d dir=%d norm=%s" % [bid, d, tpl_norm])
			if tpl_adv.is_empty() or not fx_set.has(tpl_adv):
				missing_gen.append("id=%d dir=%d adv=%s" % [bid, d, tpl_adv])
	_check(missing_gen.is_empty(), "motion_blur.generated_templates_in_manifest (%s)" % str(missing_gen.slice(0, 5)))

	# Rainbow, Stripe, and FloorEffect templates must match manifest entries
	_check(fx_set.has(GOMotionBlur.get_manifest_template(GOMotionBlur.BLUR_RAINBOW, 3, false, 6, 0)), "motion_blur.rainbow_in_manifest")
	_check(fx_set.has(GOMotionBlur.get_manifest_template(GOMotionBlur.BLUR_STRIPE, 3, false, 6, 0)), "motion_blur.stripe_in_manifest")
	for fvar in [0, 1, 2]:
		var ftpl: String = GOMotionBlur.get_manifest_template(GOMotionBlur.BLUR_FLOOR_FOOTPRINT, 3, false, 6, fvar)
		_check(fx_set.has(ftpl), "motion_blur.floor_%d_in_manifest (%s)" % [fvar, ftpl])


func _test_mode_and_view_templates_in_manifest(fx_set: Dictionary) -> void:
	if fx_set.is_empty():
		return
	var required_templates: Array[String] = [
		GOIamBossBomber.GAUGE_TEX_BAR,
		"IamBoss/B01-Effect-Transform",
		GOTimebombBomber.INDICATOR_TEMPLATE,
		GOTimebombBomber.ROULETTE_TEMPLATE,
		GOHiddenCatchBombPointEffect.MANIFEST_EFFECT_PATH,
		"Game/CaptainFlag",
		"Game/ZombieSeedEffect",
		"Game/ZombieInfectionEffect_Transform",
		"Game/ZombieInfectionEffect_Ing",
		"Item/ShieldOn",
		"Item/ShieldFlash",
		"Item/TeamShieldOn",
		"Item/TeamShieldFlash",
		"Item/BlackDevilEffect",
	]
	for tpl: String in required_templates:
		_check(fx_set.has(tpl), "manifest.required_template_exists (%s)" % tpl)


func _test_real_disk_sample_pngs_and_bomber_view(charte_set: Dictionary) -> void:
	var db := CatalogDB.new()
	db.load_all()
	if FileAccess.file_exists("res://Assets/charte/manifest.json"):
		_check(charte_set.size() > 0, "manifest.charte_loaded")

	# Sample sprites known to exist in extracted Assets samples
	var sample_sprites: Array[String] = [
		"MotionBlur/Blur_BazziBubble01_Down",
		"Character/B01-AttackB_Down_ALayerStatic",
		"Item/AdvMotionBlur",
		"IamBoss/B01-Effect-Transform",
		"Pet/Pet001_AirshipDown",
		"CharDeco/CharDeco_A0012",
		"GradeDeco/GradeDeco_S001_01",
		"AvatarDeco/A06_30_0001_0LayerStatic",
	]
	for sp_name: String in sample_sprites:
		if db.has_sprite(sp_name):
			var vis: Dictionary = db.get_sprite_frame_direct(sp_name, 0)
			var tex: Texture2D = vis.get("texture", null) as Texture2D
			_check(tex != null, "sample_png.loaded (%s)" % sp_name)

	# Verify Character/B01_A synthesizes cleanly from B01-AttackB_Down_ALayerStatic when unpacked
	if db.has_sprite("Character/B01-AttackB_Down_ALayerStatic"):
		var b01_entry: Dictionary = db.get_by_name("Character/B01_A")
		_check(not b01_entry.is_empty() and not (b01_entry.get("states", []) as Array).is_empty(), "catalog.b01_synthesized_from_disk_sample")

	# Verify GOBomberView binds attached GOBomberEffect & CharDeco sprites to real Texture2D
	var b := GOBomber.new()
	b.set_char_id_and_avatar(CharacterCatalog.CHAR_B01)
	b.set_valid(true)
	b.set_pos(80, 119)
	b.sync_last_update_pos()
	b.apply_cosmetic_loadout({
		"effect": {"template": "CharDeco/CharDeco_A0012", "resolved_template": "CharDeco/CharDeco_A0012"},
		"cloth": {"template": "AvatarDeco/A06_30_0001_0LayerStatic", "resolved_template": "AvatarDeco/A06_30_0001_0LayerStatic"},
	})
	var fx := GOBomberEffect.new(b, "IamBoss/B01-Effect-Transform", true)
	fx.set_valid(true)
	b.bomber_effects.append(fx)
	b.set_overhead_icon("Icon/CharDeco_I0000icon")

	var bv := GOBomberView.new()
	bv._ready()
	bv.bind_bomber(b, db)
	bv.sync_from_sim(0)
	if db.has_sprite("IamBoss/B01-Effect-Transform"):
		_check(bv._attached_fx_sprites.size() >= 1 and bv._attached_fx_sprites[0].visible and bv._attached_fx_sprites[0].texture != null, "bomber_view.attached_fx_renders_real_texture")
	if db.has_sprite("CharDeco/CharDeco_A0012"):
		_check(bv._back_deco_sprite.visible and bv._back_deco_sprite.texture != null, "bomber_view.char_deco_renders_real_texture")
	if db.has_sprite("Icon/CharDeco_I0000icon"):
		_check(bv._overhead_icon_sprite.visible and bv._overhead_icon_sprite.texture != null, "bomber_view.overhead_icon_renders_real_texture")
	if db.has_sprite("AvatarDeco/A06_30_0001_0LayerStatic"):
		var b_c06 := GOBomber.new()
		b_c06.set_char_id_and_avatar(6)
		b_c06.set_valid(true)
		b_c06.state = GOBomber.STATE_BLINK
		b_c06.apply_cosmetic_loadout({
			"cloth": {"template": "AvatarDeco/A06_30_0001_0LayerStatic", "resolved_template": "AvatarDeco/A06_30_0001_0LayerStatic"},
		})
		bv.bind_bomber(b_c06, db)
		bv.sync_from_sim(0)
		var slot3_sp: Sprite2D = bv._avatar_static_sprites[GOAvatar.SLOT_FACE_ACC]
		_check(slot3_sp != null and slot3_sp.visible and slot3_sp.texture != null, "bomber_view.avatar_deco_slot3_renders_real_texture")
	bv.free()


func _test_shop_and_square_bomber_wiring() -> void:
	# ShopStageNew + ShopPlayWnd + GOShopBomber + ShopAction*
	var shop_sim := ShopStageNew.new()
	var sb: GOShopBomber = shop_sim.play_wnd.preview_bomber
	_check(sb != null and sb is GOAvatar, "shop.preview_bomber_exists_and_extends_go_avatar")
	sb.set_char_id_and_avatar(CharacterCatalog.CHAR_BAZZI)
	sb.set_preview_dir(GOBomberBase.DIR_LEFT)
	sb.place_preview_bomb(Vector2i(2, 2), 2)
	sb.activate_shield()
	sb.enqueue_action(ShopActionBomberUseSpring.new(sb, Vector2i(3, 3), 1))
	shop_sim.play_wnd.start_preview()
	shop_sim.play_wnd.update(16)
	_check(sb.placed_bombs.size() == 1 and sb.is_shield_active and sb.mount_hop_ticks > 0, "shop.actions_drive_go_shop_bomber")
	_check(sb.get_facing_dir() == GOBomberBase.DIR_LEFT, "shop.preview_dir_preserved")
	sb.lock_in_bubble()
	_check(sb.is_trapped, "shop.lock_in_bubble")
	sb.release_from_bubble()
	_check(not sb.is_trapped and sb.action_state_ticks > 0, "shop.release_from_bubble")

	# LobbySquareView + GOLobbySquareBomber + GOBomberView
	var sq_view := LobbySquareView.new()
	_check(sq_view.local_square_bomber is GOLobbySquareBomber, "square.local_bomber_is_lobby_square")
	_check(sq_view._player_bomber_view != null, "square.bomber_view_created")
	sq_view.show_square_chat("Test plaza chat!", 0)
	var sq_rs: Dictionary = sq_view.local_square_bomber.get_render_state(0)
	_check(bool(sq_rs.get("chat_bubble_visible", false)) and str(sq_rs.get("chat_text", "")) == "Test plaza chat!", "square.chat_bubble_synced")
	sq_view.local_square_bomber.square_move(GOBomberBase.DIR_RIGHT, 4)
	sq_view.local_square_bomber.square_step_logic()
	_check(sq_view.local_square_bomber.get_facing_dir() == GOBomberBase.DIR_RIGHT, "square.move_updates_facing_dir")
	sq_view.free()


func _test_match_controller_mode_subclasses() -> void:
	var ctx := AppContext.new()
	var mc := MatchController.new(ctx)
	var sample_map := {"cols": 11, "rows": 9, "tiles": [], "spawns": [[1, 1], [9, 7]]}

	var mode_expectations: Array[Dictionary] = [
		{"mode": GameplayEnums.EGameMode.MODE_ZOMBIE, "p0": GOZombieBomber, "p1": GOZombieBomber, "label": "Zombie"},
		{"mode": GameplayEnums.EGameMode.MODE_IAM_BOSS, "p0": GOIamBossBomber, "p1": GOIamBossBomber, "label": "IamBoss"},
		{"mode": GameplayEnums.EGameMode.MODE_CAPTAIN, "p0": GOCaptainBomber, "p1": GOCaptainBomber, "label": "Captain"},
		{"mode": GameplayEnums.EGameMode.MODE_RPG, "p0": GORPGBomber, "p1": GORPGBomber, "label": "RPG"},
		{"mode": GameplayEnums.EGameMode.MODE_AI_BATTLE, "p0": GOAIBattleBomber, "p1": GOAIBattleBomber, "label": "AIBattle"},
		{"mode": GameplayEnums.EGameMode.MODE_SURVIVAL, "p0": GOSurvivalBomber, "p1": GOSurvivalBomber, "label": "Survival"},
		{"mode": GameplayEnums.EGameMode.MODE_TIME_BOMB, "p0": GOTimebombBomber, "p1": GOTimebombBomber, "label": "Timebomb"},
		{"mode": GameplayEnums.EGameMode.MODE_SNOWBALL_FIGHT, "p0": GOSnowBallBomber, "p1": GOSnowBallBomber, "label": "Snowball"},
		{"mode": GameplayEnums.EGameMode.MODE_CA_HERO, "p0": GOCAHeroGameBomber, "p1": GOCAHeroGameBomber, "label": "CAHero"},
		{"mode": GameplayEnums.EGameMode.MODE_HIDDEN_CATCH, "p0": GOHiddenCatchBomber, "p1": GOHiddenCatchBomber, "label": "HiddenCatch"},
		{"mode": GameplayEnums.EGameMode.MODE_HEDGEHOG, "p0": GOHedgehogBomber, "p1": GOHedgehogBomber, "label": "Hedgehog"},
		{"mode": GameplayEnums.EGameMode.MODE_MONSTER, "p0": GOStageClearBomber, "p1": GOStageClearBomber, "label": "Monster"},
		{"mode": GameplayEnums.EGameMode.MODE_MONSTER_SEASON2, "p0": GOMonSeason2Bomber, "p1": GOMonSeason2Bomber, "label": "MonsterS2"},
		{"mode": GameplayEnums.EGameMode.MODE_CONFUSED_FIGHT, "p0": GOSuperFighterBomber, "p1": GOSuperFighterBomber, "label": "ConfusedFight"},
		{"mode": GameplayEnums.EGameMode.MODE_BONUS, "p0": GOCloverBomber, "p1": GOCloverBomber, "label": "BonusClover"},
		{"mode": GameplayEnums.EGameMode.MODE_PRACTICE, "p0": GOTutorialBomber, "p1": GOTutorialBomber, "label": "PracticeTutorial"},
	]

	for spec: Dictionary in mode_expectations:
		ctx.selected_game_mode = int(spec["mode"])
		mc.load_map(sample_map, {}, "test_mode", 1, 99)
		_check(mc.bombers.size() >= 2, "mode.%s.spawned_2_bombers" % str(spec["label"]))
		_check(mc.game_context.bombers == mc.bombers, "mode.%s.game_context_owns_bombers" % str(spec["label"]))
		_check(mc.game_stage.bomber_factory_type == mc.game_context.bomber_factory_type, "mode.%s.stage_factory_type_synced" % str(spec["label"]))
		if mc.bombers.size() >= 2:
			_check(is_instance_of(mc.bombers[0], spec["p0"]), "mode.%s.p0_subclass" % str(spec["label"]))
			_check(is_instance_of(mc.bombers[1], spec["p1"]), "mode.%s.p1_subclass" % str(spec["label"]))
			mc.step_tick()
			var rs0: Dictionary = mc.bombers[0].get_render_state(0)
			var rs1: Dictionary = mc.bombers[1].get_render_state(0)
			_check(rs0.has("bomber_effects") and rs1.has("bomber_effects"), "mode.%s.render_state_valid" % str(spec["label"]))

	# Verify Zombie, IamBoss & Timebomb extras propagate cleanly to render state
	ctx.selected_game_mode = GameplayEnums.EGameMode.MODE_ZOMBIE
	mc.load_map(sample_map, {}, "test_z", 1, 11)
	_check(bool(mc.bombers[1].get_render_state(0).get("is_zombie", false)), "mode.Zombie.seed_is_zombie_render_extra")

	ctx.selected_game_mode = GameplayEnums.EGameMode.MODE_IAM_BOSS
	mc.load_map(sample_map, {}, "test_boss", 1, 11)
	var boss_rs: Dictionary = mc.bombers[1].get_render_state(0)
	_check(bool(boss_rs.get("is_boss", false)) and int(boss_rs.get("boss_max_hp", 0)) == 10, "mode.IamBoss.boss_gauge_render_extra")
	mc.iam_boss_component.damage_boss(4)
	_check(int(mc.bombers[1].get_render_state(0).get("boss_hp", -1)) == 6, "mode.IamBoss.damage_syncs_hp")
