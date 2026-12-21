# @orig_class: CGODisplayBomber, CGONaviBomber, CGOCAHeroDlgBomber
class_name TestBomberUIAvatarHierarchy
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func _make_states(count: int, frame_count: int = 1, delay: int = 1) -> Array:
	var frames: Array = []
	for _f in range(frame_count):
		frames.append({"delay": delay})
	var states: Array = []
	for _s in range(count):
		states.append({"frames": frames.duplicate(true)})
	return states


func run() -> Array[String]:
	_failures.clear()
	_test_inheritance_and_embedded()
	_test_hero_get_action_type_uc()
	_test_hero_set_action_uc()
	_test_navi_set_move_state_uc()
	_test_navi_is_walking_uc()
	_test_set_pos_and_draw_order()
	_test_step_anim_all_three()
	_test_backward_compat()
	return _failures


func _test_inheritance_and_embedded() -> void:
	var disp := GODisplayBomber.new()
	_expect_eq(disp is GOAvatar, true, "disp.is_go_avatar")
	_expect_eq(disp.char_decorator_set != null, true, "disp.has_deco_set")
	_expect_eq(disp.char_decorator_set.slots.size(), GOCharDecoratorSet.MAX_SLOTS, "disp.deco_9_slots")
	disp.set_avatar(GameplayEnums.ECharacterId.CHAR_C00, 2)
	_expect_eq(disp.avatar_char_id, GameplayEnums.ECharacterId.CHAR_C00, "disp.sync_avatar_char_id")
	_expect_eq(disp.avatar_color_id, 2, "disp.sync_avatar_color_id")

	var navi := GONaviBomber.new()
	_expect_eq(navi is GOAvatar, true, "navi.is_go_avatar")
	_expect_eq(navi.char_decorator_set != null, true, "navi.has_deco_set")
	_expect_eq(navi.nav_step_index, 0, "navi.init_step_index")
	_expect_eq(navi.nav_step_width, 0, "navi.init_step_width")
	_expect_eq(navi.navi_flag, 0, "navi.init_navi_flag")

	var hero := GOCAHeroDlgBomber.new()
	_expect_eq(hero is GOAvatar, true, "hero.is_go_avatar")
	_expect_eq(hero.char_decorator_set != null, true, "hero.has_deco_set")
	_expect_eq(hero.emotion_actor != null, true, "hero.has_emotion_actor")
	_expect_eq(hero.emotion_actor.is_active(), false, "hero.emotion_stopped_on_init")
	_expect_eq(hero.hero_slot_index, GOCAHeroDlgBomber.DEFAULT_HERO_SLOT, "hero.default_slot_neg2")
	_expect_eq(hero.get_hero_dir(), -2, "hero.get_hero_dir_neg2")
	_expect_eq(hero.chat_balloon_pos, Vector2i(hero.pos_x + 20, hero.pos_y - 80), "hero.init_balloon_pos")


func _test_hero_get_action_type_uc() -> void:
	var cases: Array = [
		["act_s0", 0, 1],
		["act_s12", 12, 1],
		["act_s15", 15, 1],
		["act_s16", 16, 4],
		["act_s17", 17, 4],
		["act_s19", 19, 4],
		["act_s20", 20, 2],
		["act_s22", 22, 2],
		["act_s23", 23, 2],
		["act_s24", 24, 0],
		["act_s25", 25, 1],
		["act_s30", 30, 1],
	]
	var hero := GOCAHeroDlgBomber.new()
	for c in cases:
		hero.state = int(c[1])
		_expect_eq(hero.get_action_type(), int(c[2]), "hero.%s" % str(c[0]))


func _test_hero_set_action_uc() -> void:
	var cases: Array = [
		["setact_a0_dneg1", 15, 1, 0, -1, 24, 1],
		["setact_a1_d3", 0, 0, 1, 3, 15, 3],
		["setact_a2_d2", 0, 0, 2, 2, 22, 2],
		["setact_a4_d0", 0, 3, 4, 0, 16, 0],
		["setact_a1_dneg1_preset2", 0, 2, 1, -1, 14, 2],
		["setact_a3_dneg1_keep15", 15, 2, 3, -1, 15, 2],
	]
	for c in cases:
		var hero := GOCAHeroDlgBomber.new()
		var deco := GOCharDecorator.new(10)
		deco.template_name = "CharDeco/Test"
		hero.char_decorator_set.set_slot(0, deco)
		hero.state = int(c[1])
		hero.hero_slot_index = int(c[2])
		var ret: int = hero.set_action(int(c[3]), int(c[4]))
		_expect_eq(ret, int(c[5]), "hero.%s.ret" % str(c[0]))
		_expect_eq(hero.state, int(c[5]), "hero.%s.state" % str(c[0]))
		_expect_eq(hero.hero_slot_index, int(c[6]), "hero.%s.dir" % str(c[0]))
		if int(c[4]) != -1:
			_expect_eq(deco.dir_state, int(c[4]), "hero.%s.deco_dir_updated" % str(c[0]))


func _test_navi_set_move_state_uc() -> void:
	var cases: Array = [
		["navi_mode_0", 15, 0, 14],
		["navi_mode_1", 15, 1, 22],
		["navi_mode_2_keep15", 15, 2, 15],
	]
	for c in cases:
		var navi := GONaviBomber.new()
		navi.state = int(c[1])
		var ret: int = navi.set_navi_move_state(int(c[2]))
		_expect_eq(ret, int(c[3]), "navi.%s.ret" % str(c[0]))
		_expect_eq(navi.state, int(c[3]), "navi.%s.state" % str(c[0]))


func _test_navi_is_walking_uc() -> void:
	var cases: Array = [
		["navi_walk_s0", 0, false],
		["navi_walk_s14", 14, false],
		["navi_walk_s20", 20, false],
		["navi_walk_s22", 22, true],
		["navi_walk_s23", 23, false],
	]
	var navi := GONaviBomber.new()
	for c in cases:
		navi.state = int(c[1])
		_expect_eq(navi.is_navi_walking(), bool(c[2]), "navi.%s" % str(c[0]))


func _test_set_pos_and_draw_order() -> void:
	var disp := GODisplayBomber.new()
	_expect_eq(disp.get_draw_order(), ["shadow", "deco_back", "avatar", "deco_front"], "disp.draw_order")

	var navi := GONaviBomber.new()
	var n_deco := GOCharDecorator.new(1)
	n_deco.template_name = "CharDeco/N"
	navi.char_decorator_set.set_slot(0, n_deco)
	navi.set_pos(50, 75)
	_expect_eq(navi.pos_x, 50, "navi.set_pos_x")
	_expect_eq(n_deco.pos_x, 50, "navi.deco_pos_x")
	_expect_eq(n_deco.pos_y, 75, "navi.deco_pos_y")

	var hero := GOCAHeroDlgBomber.new()
	var h_deco := GOCharDecorator.new(2)
	h_deco.template_name = "CharDeco/H"
	hero.char_decorator_set.set_slot(0, h_deco)
	_expect_eq(hero.get_draw_order(), ["deco_back", "avatar", "deco_front", "chat_balloon"], "hero.draw_order_inactive")

	# Activate emotion_actor then verify draw order and set_pos stopping it
	hero.emotion_actor.set_valid(true)
	hero.emotion_actor.template_name = "emote/Character/C00-EmotionA000"
	_expect_eq(hero.emotion_actor.is_active(), true, "hero.emo_active_before_pos")
	_expect_eq(hero.get_draw_order(), ["emotion", "chat_balloon"], "hero.draw_order_active")

	hero.set_pos(100, 200)
	_expect_eq(h_deco.pos_x, 100, "hero.deco_pos_x")
	_expect_eq(h_deco.pos_y, 200, "hero.deco_pos_y")
	_expect_eq(hero.chat_balloon_pos, Vector2i(120, 120), "hero.balloon_pos")
	_expect_eq(hero.emotion_actor.pos_x, 100, "hero.emo_pos_x")
	_expect_eq(hero.emotion_actor.pos_y, 200, "hero.emo_pos_y")
	_expect_eq(hero.emotion_actor.is_active(), false, "hero.emo_stopped_by_set_pos")


func _test_step_anim_all_three() -> void:
	# 1. GODisplayBomber
	var disp := GODisplayBomber.new()
	var d_deco := GOCharDecorator.new(3)
	d_deco.bind_template("CharDeco/D", -1, _make_states(4, 2, 1))
	d_deco.set_valid(true)
	disp.char_decorator_set.set_slot(0, d_deco)
	disp.bind_template("Character/C00_A", -1, _make_states(25, 2, 1))
	var disp_ret: int = disp.step_anim()
	_expect_eq(disp_ret, 4, "disp.step_super_called")
	_expect_eq(d_deco.anim_index, 1, "disp.step_deco_called")

	# 2. GONaviBomber
	var navi := GONaviBomber.new()
	navi.bind_template("Character/C00_A", -1, _make_states(25, 2, 1))
	var n_deco := GOCharDecorator.new(4)
	n_deco.bind_template("CharDeco/N", -1, _make_states(4, 2, 1))
	n_deco.set_valid(true)
	navi.char_decorator_set.set_slot(0, n_deco)
	navi.nav_step_index = 2
	navi.nav_step_width = 10 # target_x = 2*10 + 18 = 38
	navi.set_pos(37, 10)
	navi.step_anim()
	_expect_eq(navi.pos_x, 38, "navi.step_moved_to_target")
	_expect_eq(n_deco.pos_x, 38, "navi.step_deco_synced")
	_expect_eq(navi.is_navi_walking(), true, "navi.step_walking_when_moved")
	_expect_eq(navi.state, 22, "navi.step_state_22")
	_expect_eq(n_deco.anim_index, 1, "navi.step_deco_stepped")
	navi.step_anim()
	_expect_eq(navi.pos_x, 38, "navi.step_stops_at_target")
	_expect_eq(navi.is_navi_walking(), false, "navi.step_not_walking_at_target")
	_expect_eq(navi.state, 14, "navi.step_state_14")

	# 3. GOCAHeroDlgBomber: act == 0 rotates deco dir and transitions on v2 == 2
	var hero := GOCAHeroDlgBomber.new()
	hero.bind_template("Character/C00_A", -1, _make_states(25, 2, 1))
	var h_deco := GOCharDecorator.new(5)
	h_deco.bind_template("CharDeco/H", -1, _make_states(4, 2, 1))
	h_deco.set_valid(true)
	hero.char_decorator_set.set_slot(0, h_deco)
	hero.emotion_actor.bind_template("emote/Character/C00-EmotionA000", -1, _make_states(1, 2, 1))
	hero.emotion_actor.set_valid(true)

	hero.set_action(0, -1) # state 24, anim_index 0
	var r1: int = hero.step_anim() # frame 0 -> 1 (ret 4)
	_expect_eq(r1, 4, "hero.act0_step1_ret4")
	_expect_eq(hero.emotion_actor.anim_index, 1, "hero.emo_stepped")
	_expect_eq(h_deco.dir_state, 2, "hero.act0_deco_dir_3_minus_1")
	var r2: int = hero.step_anim() # frame 1 -> wrap (ret 2) -> set_action(1, 3) -> state 15
	_expect_eq(r2, 2, "hero.act0_step2_ret2")
	_expect_eq(hero.state, 15, "hero.act0_wrap_to_state_15")
	_expect_eq(hero.hero_slot_index, 3, "hero.act0_wrap_dir_3")

	# act == 4 wrap with hero_dir = 1 (< 2) -> set_action(1, 0) (state 12)
	hero.bind_template("Character/C00_A", -1, _make_states(25, 1, 1))
	hero.set_action(4, 1)
	hero.step_anim()
	_expect_eq(hero.state, 12, "hero.act4_dir1_wrap_to_12")
	_expect_eq(hero.hero_slot_index, 0, "hero.act4_dir1_wrap_dir_0")

	# act == 4 wrap with hero_dir = 3 -> set_action(1, 2) (state 14)
	hero.set_action(4, 3)
	hero.step_anim()
	_expect_eq(hero.state, 14, "hero.act4_dir3_wrap_to_14")
	_expect_eq(hero.hero_slot_index, 2, "hero.act4_dir3_wrap_dir_2")

	# act == 4 wrap with hero_dir = -2 (unsigned 0xFFFFFFFE, NOT < 2 and NOT 2/3) -> stays state
	hero.hero_slot_index = -2
	hero.state = 16
	hero.anim_index = 0
	hero.anim_counter = 0
	hero.step_anim()
	_expect_eq(hero.hero_slot_index, -2, "hero.act4_neg2_unsigned_keeps_dir")


func _test_backward_compat() -> void:
	var disp := GODisplayBomber.new()
	disp.equip_decorator(1, 1001)
	_expect_eq(disp.decorator_ids.has(1001), true, "compat.disp_equip_1001")
	disp.clear_decorator(1)
	_expect_eq(disp.decorator_ids.has(1001), false, "compat.disp_clear_1001")
	disp.update(250)
	_expect_eq(disp.frame_index, 2, "compat.disp_update_frame")
	disp.dispose()

	var hero := GOCAHeroDlgBomber.new()
	_expect_eq(hero.hero_slot_index, -2, "compat.hero_slot_neg2")
	hero.play_emotion(5)
	_expect_eq(hero.emotion_id, 5, "compat.hero_play_emotion")
	hero.show_chat_balloon("hi", 100)
	hero.update(50)
	_expect_eq(hero.chat_balloon_text, "hi", "compat.hero_balloon_active")
	hero.update(60)
	_expect_eq(hero.chat_balloon_text, "", "compat.hero_balloon_expired")
	hero.dispose()

	var navi := GONaviBomber.new()
	_expect_eq(navi != null, true, "compat.navi_not_null")
	navi.update(100)
	_expect_eq(navi.anim_elapsed_ms, 100, "compat.navi_update")
	navi.dispose()
