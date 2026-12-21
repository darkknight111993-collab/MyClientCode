# @orig_class: CGOEmotionActor
class_name TestGOEmotionActor
extends RefCounted

var _failures: Array[String] = []


class _MockEmotionCatalog:
	extends CatalogDB
	var sprites: Dictionary = {} # rel -> { "texture": Texture2D, "offset": Vector2, "count": int }
	var by_name: Dictionary = {}

	func has_sprite(sprite_rel: String) -> bool:
		return sprites.has(sprite_rel)

	func get_sprite_frame_count(sprite_rel: String) -> int:
		if not sprites.has(sprite_rel):
			return 0
		return int((sprites[sprite_rel] as Dictionary).get("count", 1))

	func get_sprite_frame_direct(sprite_rel: String, _frame_idx: int = 0) -> Dictionary:
		if not sprites.has(sprite_rel):
			return {}
		var d: Dictionary = sprites[sprite_rel] as Dictionary
		return {
			"texture": d.get("texture", null),
			"offset": d.get("offset", Vector2.ZERO),
		}

	func get_by_name(obj_name: String) -> Dictionary:
		return by_name.get(obj_name, {})

	func get_frame_visual(obj_name: String, state_idx: int, anim_index: int) -> Dictionary:
		if not by_name.has(obj_name):
			return {}
		var states: Array = (by_name[obj_name] as Dictionary).get("states", []) as Array
		if state_idx < 0 or state_idx >= states.size():
			return {}
		var srel: String = str((states[state_idx] as Dictionary).get("sprite", ""))
		return get_sprite_frame_direct(srel, anim_index)


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_ctor_and_accessors()
	_test_remap_char_id()
	_test_format_paths()
	_test_lifecycle_and_early_out()
	_test_bomber_guards_and_cancels()
	_test_bomber_render_state_and_view_layer4()
	return _failures


func _test_ctor_and_accessors() -> void:
	var ea := GOEmotionActor.new()
	_expect_eq(ea is GameObject, true, "ctor.extends_game_object")
	_expect_eq(ea.char_id, 0, "ctor.char_id_0")
	_expect_eq(ea.team_color, 0, "ctor.team_color_0")
	_expect_eq(ea.category, 0, "ctor.category_0")
	_expect_eq(ea.anim_id, 0, "ctor.anim_id_0")
	_expect_eq(ea.repeat_count, 0, "ctor.repeat_count_0")
	_expect_eq(ea.sound_handle, -1, "ctor.sound_handle_neg1")
	_expect_eq(ea.is_active(), false, "ctor.not_active")
	ea.set_char_id(5)
	ea.set_team_color(2)
	_expect_eq(ea.char_id, 5, "accessor.set_char_id")
	_expect_eq(ea.team_color, 2, "accessor.set_team_color")


func _test_remap_char_id() -> void:
	var cases: Array = [
		[-1, -1], [0, -1], [1, -1], [6, -1], [7, -1],
		[8, 8], [9, 9], [10, 4], [11, 7], [12, 6],
		[13, 0], [14, 5], [15, 8],
		[16, -1], [17, -1], [39, -1], [41, -1], [42, -1],
	]
	for pair in cases:
		var inp: int = int(pair[0])
		var exp: int = int(pair[1])
		_expect_eq(GOEmotionActor.remap_char_id(inp), exp, "remap.%d" % inp)

	_expect_eq(GOEmotionActor.is_cat2_char_id(9), false, "cat2.9_false")
	_expect_eq(GOEmotionActor.is_cat2_char_id(10), true, "cat2.10_true")
	_expect_eq(GOEmotionActor.is_cat2_char_id(15), true, "cat2.15_true")
	_expect_eq(GOEmotionActor.is_cat2_char_id(16), false, "cat2.16_false")


func _test_format_paths() -> void:
	var cases: Array = [
		["c00_h046", 0, 7, 46, 0, "Character/C00_EmotionH046", "Wave/EmotionH046"],
		["c12_remaps_to_c06", 12, 0, 1, 6, "Character/C06_EmotionA001", "Wave/EmotionA001"],
		["c13_remaps_to_c00", 13, 2, 5, 0, "Character/C00_EmotionC005", "Wave/EmotionC005"],
		["c10_no_remap_in_sub_5ABF0D", 10, 1, 2, 10, "Character/C10_EmotionB002", "Wave/EmotionB002"],
	]
	for c in cases:
		var name: String = str(c[0])
		var cid: int = int(c[1])
		var cat: int = int(c[2])
		var aid: int = int(c[3])
		var exp_eff: int = int(c[4])
		var exp_tpl: String = str(c[5])
		var exp_snd: String = str(c[6])

		var ea := GOEmotionActor.new()
		var ok: bool = ea.play_emotion(cid, 1, cat, aid)
		_expect_eq(ok, true, "fmt.%s.ok" % name)
		_expect_eq(ea.char_id, exp_eff, "fmt.%s.eff_char" % name)
		_expect_eq(ea.template_name, exp_tpl, "fmt.%s.tpl" % name)
		_expect_eq(ea.sound_path, exp_snd, "fmt.%s.snd" % name)
		_expect_eq(GOEmotionActor.format_sound_path(exp_tpl), exp_snd, "fmt.%s.static_snd" % name)

	_expect_eq(
		GOEmotionActor.format_template_name("Character/C00_Emotion", 7, 46),
		"Character/C00_EmotionH046",
		"fmt.static_tpl_c00_h046"
	)


func _test_lifecycle_and_early_out() -> void:
	# repeat_count_1_survives_first_finish
	var ea := GOEmotionActor.new()
	_expect_eq(ea.play_emotion(0, 1, 7, 46), true, "rep.play_ok")
	ea.bind_template("Character/C00_EmotionH046", -1, [{"frames": [{"delay": 1}]}])
	ea.repeat_count = 1
	_expect_eq(ea.step_anim(), 2, "rep.step1_ret_2")
	_expect_eq(ea.is_active(), true, "rep.step1_active")
	_expect_eq(ea.repeat_count, 0, "rep.step1_repeat_0")
	_expect_eq(ea.step_anim(), 2, "rep.step2_ret_2")
	_expect_eq(ea.is_active(), false, "rep.step2_inactive")
	_expect_eq(ea.repeat_count, 0, "rep.step2_repeat_0")

	# step_return_0_or_1_stops_immediately
	var ea1 := GOEmotionActor.new()
	ea1.play_emotion(0, 1, 7, 46)
	ea1.bind_template("Character/C00_EmotionH046", -1, [{"frames": [{"delay": -1}]}])
	ea1.repeat_count = 3
	_expect_eq(ea1.step_anim(), 1, "stop1.ret_1")
	_expect_eq(ea1.is_active(), false, "stop1.inactive_immediately")

	var ea0 := GOEmotionActor.new()
	ea0.play_emotion(0, 1, 7, 46)
	ea0.bind_template("Character/C00_EmotionH046", -1, [])
	ea0.repeat_count = 3
	_expect_eq(ea0.step_anim(), 0, "stop0.ret_0")
	_expect_eq(ea0.is_active(), false, "stop0.inactive_immediately")

	# duplicate_play_is_noop
	var dup := GOEmotionActor.new()
	_expect_eq(dup.play_emotion(0, 1, 7, 46), true, "dup.first_ok")
	var first_count: int = dup.play_count
	dup.anim_counter = 7
	_expect_eq(dup.play_emotion(0, 1, 7, 46), true, "dup.second_ok")
	_expect_eq(dup.play_count, first_count, "dup.play_count_unchanged")
	_expect_eq(dup.anim_counter, 7, "dup.state_not_reset")

	# missing template validator stops emotion and returns false
	var miss := GOEmotionActor.new()
	miss.play_emotion(0, 1, 7, 46)
	var rejected: bool = miss.play_emotion(0, 1, 7, 49, false, func(_t: String) -> bool: return false)
	_expect_eq(rejected, false, "validator.rejects_false")
	_expect_eq(miss.is_active(), false, "validator.stops_emotion")

	# stop_emotion clears active/flags/counters
	var st := GOEmotionActor.new()
	st.play_emotion(0, 1, 7, 46, true)
	st.anim_index = 2
	st.anim_counter = 5
	st.stop_emotion()
	_expect_eq(st.is_active(), false, "stop.not_active")
	_expect_eq(st.anim_index, 0, "stop.anim_index_0")
	_expect_eq(st.anim_counter, 0, "stop.anim_counter_0")
	_expect_eq(st.loop_flag, false, "stop.loop_flag_false")


func _test_bomber_guards_and_cancels() -> void:
	var b := GOBomber.new()
	b.set_valid(true)
	b.set_char_id_and_avatar(0, GameplayEnums.ETeamColor.TEAM_BLUE)
	_expect_eq(b.emotion_actor != null, true, "bomber.has_emotion_actor")
	_expect_eq(b.emotion_actor.char_id, 0, "bomber.sync_char_id")
	_expect_eq(b.emotion_actor.team_color, GameplayEnums.ETeamColor.TEAM_BLUE, "bomber.sync_team_color")

	# Guard: is_mounted_ship
	b.is_mounted_ship = true
	_expect_eq(b.play_emotion(7, 46), false, "guard.mounted_rejected")
	b.is_mounted_ship = false

	# Guard: is_dead
	b.is_dead = true
	_expect_eq(b.play_emotion(7, 46), false, "guard.dead_rejected")
	b.is_dead = false

	# Guard: is_trapped
	b.trap_bubble_state = 0
	_expect_eq(b.play_emotion(7, 46), false, "guard.trapped_rejected")
	b.trap_bubble_state = -1

	# Guard: emotion_block_flag (sub_594D4A / this[2333])
	b.emotion_block_flag = true
	_expect_eq(b.play_emotion(7, 46), false, "guard.block_flag_rejected")
	b.emotion_block_flag = false

	# Normal play succeeds
	_expect_eq(b.play_emotion(7, 46), true, "bomber.play_ok")
	_expect_eq(b.is_emotion_active(), true, "bomber.active_after_play")

	# Blocked move (0 px) keeps emotion active
	var grid := TileGrid.new(5, 5)
	grid.set_cell(2, 1, MapEnums.ETileType.TILE_STATIC, 100, 1, false)
	b.set_map_grid(grid)
	b.set_pos(40, 79)
	_expect_eq(b.move_in_direction(GOBomberBase.DIR_RIGHT, 5), 0, "cancel.move_0px")
	_expect_eq(b.is_emotion_active(), true, "cancel.move_0px_stays_active")

	# Actual move (>0 px) cancels emotion
	_expect_eq(b.move_in_direction(GOBomberBase.DIR_LEFT, 5) > 0, true, "cancel.move_gt0px")
	_expect_eq(b.is_emotion_active(), false, "cancel.move_gt0px_stops")

	# Spring jump cancels emotion
	b.play_emotion(7, 46)
	b.start_spring_jump(2, 2, 1, GOBomberBase.DIR_RIGHT)
	_expect_eq(b.is_emotion_active(), false, "cancel.spring_jump_stops")
	b.jump_duration = 0

	# Ship mount / dismount / finalize cancel emotion
	b.play_emotion(7, 46)
	b.start_ship_mount(40, 79)
	_expect_eq(b.is_emotion_active(), false, "cancel.ship_mount_stops")
	b.ship_ride_counter = 0
	b.mount_hop_ticks = 0

	b.play_emotion(7, 46)
	b.start_ship_dismount()
	_expect_eq(b.is_emotion_active(), false, "cancel.ship_dismount_stops")
	b.ship_ride_counter = 0
	b.mount_hop_ticks = 0

	b.play_emotion(7, 46)
	b.finalize_ship_dismount()
	_expect_eq(b.is_emotion_active(), false, "cancel.ship_finalize_stops")

	# Trapped cancels emotion
	b.play_emotion(7, 46)
	b.is_trapped = true
	_expect_eq(b.is_emotion_active(), false, "cancel.trapped_stops")
	b.is_trapped = false

	# Dead cancels emotion in step_anim
	b.play_emotion(7, 46)
	b.is_dead = true
	b.step_anim()
	_expect_eq(b.is_emotion_active(), false, "cancel.dead_step_stops")
	b.is_dead = false

	# Ghost flag cancels emotion in step_anim
	b.play_emotion(7, 46)
	b.ghost_flag = true
	b.step_anim()
	_expect_eq(b.is_emotion_active(), false, "cancel.ghost_step_stops")
	b.ghost_flag = false

	# reset_attrs cancels emotion and clears block flag
	b.play_emotion(7, 46)
	b.emotion_block_flag = true
	b.reset_attrs()
	_expect_eq(b.is_emotion_active(), false, "cancel.reset_attrs_stops")
	_expect_eq(b.emotion_block_flag, false, "cancel.reset_attrs_clears_block")


func _test_bomber_render_state_and_view_layer4() -> void:
	var b := GOBomber.new()
	b.set_valid(true)
	b.set_char_id_and_avatar(0, GameplayEnums.ETeamColor.TEAM_RED)
	b.set_pos(80, 119)
	b.sync_last_update_pos()
	_expect_eq(b.play_emotion(7, 46), true, "rs.play_ok")

	var rs_active: Dictionary = b.get_render_state(0)
	_expect_eq(rs_active.get("emotion_active", false), true, "rs.active_true")
	_expect_eq(rs_active.get("emotion_template", ""), "Character/C00_EmotionH046", "rs.template")
	_expect_eq(rs_active.get("emotion_anim_index", -1), 0, "rs.anim_index_0")
	_expect_eq(rs_active.get("emotion_sound_path", ""), "Wave/EmotionH046", "rs.sound_path")

	# Mock catalog with emotion LayerStatic + LayerAdjust textures
	var img := Image.create(2, 2, false, Image.FORMAT_RGBA8)
	img.fill(Color.WHITE)
	var tex := ImageTexture.create_from_image(img)
	var mock_db := _MockEmotionCatalog.new()
	mock_db.sprites["emote/Character/C00-EmotionH046LayerStatic"] = {"texture": tex, "offset": Vector2.ZERO, "count": 1}
	mock_db.sprites["emote/Character/C00-EmotionH046LayerAdjust"] = {"texture": tex, "offset": Vector2.ZERO, "count": 1}

	var view := GOBomberView.new()
	view._ready()
	view.bind_bomber(b, mock_db)

	# Verify Layer 4 node placement (after avatar slots, before bubble sprite, z_index = 0)
	_expect_eq(view._emotion_static_sprite != null, true, "view.emotion_static_exists")
	_expect_eq(view._emotion_adjust_sprite != null, true, "view.emotion_adjust_exists")
	_expect_eq(view._emotion_static_sprite.z_index, 0, "view.emotion_static_z0")
	_expect_eq(view._emotion_adjust_sprite.z_index, 0, "view.emotion_adjust_z0")
	var last_avatar_idx: int = view._avatar_adjust_sprites.back().get_index()
	_expect_eq(view._emotion_static_sprite.get_index() > last_avatar_idx, true, "view.after_avatar_slots")
	_expect_eq(view._emotion_adjust_sprite.get_index() < view._bubble_sprite.get_index(), true, "view.before_bubble")

	# Active & unmounted with valid textures -> emotion overrides all 13 avatar slots
	view.sync_from_sim(0)
	_expect_eq(view._emotion_static_sprite.visible, true, "view.emotion_static_visible")
	_expect_eq(view._emotion_adjust_sprite.visible, true, "view.emotion_adjust_visible")
	_expect_eq(view._emotion_adjust_sprite.material != null, true, "view.emotion_adjust_has_team_mat")
	_expect_eq(view.has_visible_avatar_sprite(), false, "view.avatar_hidden_during_emotion")

	# Missing texture fallback -> hides emotion sprites
	view.catalog = null
	view.sync_from_sim(0)
	_expect_eq(view._emotion_static_sprite.visible, false, "view.missing_asset_hides_static")
	_expect_eq(view._emotion_adjust_sprite.visible, false, "view.missing_asset_hides_adjust")

	# Mounted while emotion active -> stops emotion & reports false
	view.catalog = mock_db
	b.is_mounted_ship = true
	view.sync_from_sim(0)
	_expect_eq(b.is_emotion_active(), false, "view.mounted_stops_emotion")
	_expect_eq(view._emotion_static_sprite.visible, false, "view.mounted_hides_static")
	_expect_eq(view._emotion_adjust_sprite.visible, false, "view.mounted_hides_adjust")

	# get_render_state directly when mounted while active also stops emotion
	b.is_mounted_ship = false
	b.play_emotion(7, 46)
	b.is_mounted_ship = true
	var rs_mounted: Dictionary = b.get_render_state(0)
	_expect_eq(rs_mounted.get("emotion_active", true), false, "rs.mounted_active_false")
	_expect_eq(b.is_emotion_active(), false, "rs.mounted_stops_emotion")

	view.free()
