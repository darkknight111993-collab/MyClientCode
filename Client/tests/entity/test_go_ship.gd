# @orig_class: CGOShip
class_name TestGOShip
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_ctor_and_template_naming()
	_test_init_ship_and_shark_effect()
	_test_predicates_and_owner_state_sync()
	_test_mount_end_fallthrough_and_shark_variants()
	return _failures


func _make_states(count: int = 16, delay: int = 1) -> Array:
	var arr: Array = []
	for _i in range(count):
		arr.append({"frames": [{"delay": delay}]})
	return arr


func _test_ctor_and_template_naming() -> void:
	var owner := GameObject.new()
	var s := GOShip.new(owner)
	_expect_eq(s is GameObject, true, "ctor.extends_game_object")
	_expect_eq(s.prev_bomber_state, -1, "ctor.prev_bomber_state")
	_expect_eq(s.ship_id, 0, "ctor.ship_id")
	_expect_eq(s.ship_effect, null, "ctor.ship_effect")
	_expect_eq(s.owner == owner, true, "ctor.owner")

	_expect_eq(GOShip.build_template_name("Ship/Airship", AssetEnums.EShipId.SHIP_AIRSHIP, 2), "Ship/Airship", "tpl.non_shark")
	_expect_eq(GOShip.build_template_name("Ship/Shark", AssetEnums.EShipId.SHIP_SHARK, 2), "Ship/Shark02", "tpl.shark_02")


func _test_init_ship_and_shark_effect() -> void:
	var owner := GameObject.new()
	var s := GOShip.new(owner)
	s.init_ship(
		AssetEnums.EShipId.SHIP_SHARK,
		1,
		{
			"double_flag": 2,
			"attr_speed": [5, 7],
			"attr_stats": [10, 20, 30, 40, 50],
		},
		"Ship/Shark",
		_make_states(16)
	)
	_expect_eq(s.ship_id, AssetEnums.EShipId.SHIP_SHARK, "init.ship_id")
	_expect_eq(s.variant, 1, "init.variant")
	_expect_eq(s.is_double_mode, true, "init.double_mode")
	_expect_eq(s.attr_speed, [5, 7], "init.attr_speed")
	_expect_eq(s.attr_stats, [10, 20, 30, 40, 50], "init.attr_stats")
	_expect_eq(s.template_name, "Ship/Shark01", "init.shark_tpl")
	_expect_eq(s.state, 7, "init.idle_state_7")
	_expect_eq(s.is_valid, true, "init.valid")
	_expect_eq(s.ship_effect != null, true, "init.shark_creates_effect")
	_expect_eq(s.ship_effect.is_valid, false, "init.shark_effect_starts_invalid")
	_expect_eq(s.ship_effect.owner_ship == s, true, "init.shark_effect_owner")


func _test_predicates_and_owner_state_sync() -> void:
	var owner := GameObject.new()
	var s := GOShip.new(owner)
	s.init_ship(AssetEnums.EShipId.SHIP_KART, 0, {}, "Ship/Kart", _make_states(16))

	s.set_state(9)
	_expect_eq(s.is_special_mount_anim(), true, "pred.kart_special_mount")
	_expect_eq(s.is_mount_anim(), false, "pred.kart_not_tank_mount")

	s.ship_id = AssetEnums.EShipId.SHIP_TANK
	_expect_eq(s.is_mount_anim(), true, "pred.tank_mount")

	s.ship_id = AssetEnums.EShipId.SHIP_SHARK
	s.set_state(13)
	_expect_eq(s.is_shark_eat_anim(), true, "pred.shark_eat")

	# Owner walk state 4..7 -> state = mount_dir, anim_index = owner.anim_index, anim_counter = owner.anim_counter
	s.ship_id = AssetEnums.EShipId.SHIP_AIRSHIP
	s.set_state(7)
	s.owner_mount_dir = 2
	owner.set_state(5)
	owner.anim_index = 3
	owner.anim_counter = 9
	_expect_eq(s.step_anim(), 0, "sync.step_ret_0")
	_expect_eq(s.state, 2, "sync.walk_state")
	_expect_eq(s.anim_index, 3, "sync.walk_frame")
	_expect_eq(s.anim_counter, 9, "sync.walk_counter_copied")
	s.set_pos(100, 200)
	s.set_draw_z_bias(12)
	_expect_eq(s.get_ship_draw_z(), 212, "sync.ship_draw_z")

	# Owner spin state 39..42 -> (frame + state - 35) % 4, anim_index = 0, anim_counter copied
	owner.set_state(40)
	owner.anim_index = 1
	owner.anim_counter = 14
	_expect_eq(s.step_anim(), 0, "sync.spin_ret_0")
	_expect_eq(s.state, 2, "sync.spin_state")
	_expect_eq(s.anim_index, 0, "sync.spin_frame_0")
	_expect_eq(s.anim_counter, 14, "sync.spin_counter_copied")

	# Owner action state 8..11 -> mount_dir + 4, resets anim_counter to 0 (not copied from owner)
	owner.set_state(9)
	owner.anim_counter = 22
	_expect_eq(s.step_anim(), 0, "sync.action_ret_0")
	_expect_eq(s.state, 6, "sync.action_dir_plus_4")
	_expect_eq(s.prev_bomber_state, 9, "sync.prev_bomber_state")
	_expect_eq(s.anim_counter, 0, "sync.action_counter_not_copied")

	# Default fallback -> state 7, anim_counter reset to 0 (not copied from owner)
	owner.set_state(0)
	owner.anim_counter = 31
	_expect_eq(s.step_anim(), 0, "sync.default_ret_0")
	_expect_eq(s.state, 7, "sync.default_idle_7")
	_expect_eq(s.anim_counter, 0, "sync.default_counter_not_copied")


func _test_mount_end_fallthrough_and_shark_variants() -> void:
	var owner := GameObject.new()
	owner.set_state(5)
	owner.anim_index = 2
	owner.anim_counter = 4

	# Mount anim ANIM_END (2) calls on_action_end() and falls through to owner state sync -> returns 0
	var kart := GOShip.new(owner)
	kart.init_ship(AssetEnums.EShipId.SHIP_KART, 0, {}, "Ship/Kart", _make_states(16, 1))
	kart.owner_mount_dir = 1
	kart.set_state_and_reset(9) # is_special_mount_anim() == true
	kart.prev_bomber_state = 8
	_expect_eq(kart.step_anim(), 0, "mount_end.falls_through_returns_0")
	_expect_eq(kart.prev_bomber_state, -1, "mount_end.called_on_action_end")
	_expect_eq(kart.state, 1, "mount_end.synced_owner_walk_dir_1")
	_expect_eq(kart.anim_index, 2, "mount_end.synced_owner_frame")
	_expect_eq(kart.anim_counter, 4, "mount_end.synced_owner_counter")

	# Shark eat anim ANIM_END (2) also calls on_action_end() and falls through
	var shark := GOShip.new(owner)
	shark.init_ship(AssetEnums.EShipId.SHIP_SHARK, 0, {}, "Ship/Shark", _make_states(16, 1))
	shark.owner_mount_dir = 3
	shark.set_state_and_reset(12) # is_shark_eat_anim() == true
	shark.prev_bomber_state = 10
	_expect_eq(shark.step_anim(), 0, "shark_eat_end.falls_through_returns_0")
	_expect_eq(shark.prev_bomber_state, -1, "shark_eat_end.called_on_action_end")
	_expect_eq(shark.state, 3, "shark_eat_end.synced_owner_walk_dir_3")

	shark.set_state(12)
	shark.anim_index = 0
	shark.prev_bomber_state = 8
	shark.on_action_end(0, "Ship/Shark")
	_expect_eq(shark.variant, 0, "end.tier0_var0")
	_expect_eq(shark.template_name, "Ship/Shark00", "end.tier0_tpl")
	_expect_eq(shark.prev_bomber_state, -1, "end.resets_prev_state")

	shark.on_action_end(2, "Ship/Shark")
	_expect_eq(shark.variant, 1, "end.tier2_var1")
	_expect_eq(shark.template_name, "Ship/Shark01", "end.tier2_tpl")

	shark.on_action_end(3, "Ship/Shark")
	_expect_eq(shark.variant, 2, "end.tier3_var2")
	_expect_eq(shark.template_name, "Ship/Shark02", "end.tier3_tpl")
	_expect_eq(shark.state, 12, "end.preserves_state")
