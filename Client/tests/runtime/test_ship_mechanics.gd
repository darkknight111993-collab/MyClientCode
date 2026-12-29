class_name TestShipMechanics
extends RefCounted

const COL_TURTLE0: int = 2
const COL_AIRSHIP_BROKEN: int = 4
const COL_TANK: int = 6
const COL_SHARK: int = 8
const COL_OCTOPUS0: int = 10
const ROW_MOUNTS: int = 1

const POS_BOX := Vector2i(5, 3)
const POS_ROCK := Vector2i(7, 3)
const POS_HERB := Vector2i(9, 3)


func _check(cond: bool, msg: String, failures: Array[String]) -> void:
	if not cond:
		failures.append(msg)


func _has_active_fx(mc: MatchController, tpl_name: String) -> bool:
	for fx: GOSimpleShowEffect in mc.active_effects:
		if fx != null and fx.is_valid and fx.template_name == tpl_name:
			return true
	return false


func _setup_camp_ctx() -> AppContext:
	var ctx := AppContext.new()
	var xml: String = "<TileInfo>" \
		+ '<Tile Name="Tile16_Ground/Army01" Data="0000000001000000010000000000000000000000ffffffff0000000000000000000000000000000000cc00000000000000000000" />' \
		+ '<Tile Name="Tile16_Ground/Army02" Data="0000000001000000010000000000000000000000ffffffff0000000000000000000000000000000000cc00000000000000000000" />' \
		+ '<Tile Name="Tile16_Ground/Army03" Data="0000000001000000010000000000000000000000ffffffff0000000000000000000000000000000000cc00000000000000000000" />' \
		+ '<Tile Name="Tile16_Ground/Army04" Data="0000000001000000010000000000000000000000ffffffff0000000000000000000000000000000000cc00000000000000000000" />' \
		+ '<Tile Name="Tile16_Box/Box01" Data="02000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000" />' \
		+ '<Tile Name="Tile16_Static/Rock01" Data="01000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000" />' \
		+ '<Tile Name="Tile16_Passble/Herb01" Data="03000000010101010101010100000000000000000000000000000000000000000000000000000000000000000000000000000000" />' \
		+ "</TileInfo>"
	ctx.load_tile_info_xml(xml)
	return ctx


func _ship_test_id_to_name() -> Dictionary:
	return {
		6: "Tile16_Ground/Army01",
		7: "Tile16_Ground/Army02",
		8: "Tile16_Ground/Army03",
		9: "Tile16_Ground/Army04",
		21: "Tile16_Box/Box01",
		12: "Tile16_Static/Rock01",
		36: "Tile16_Passble/Herb01",
	}


func _build_ship_test_map() -> Dictionary:
	var rows: Array = []
	for r in range(13):
		var row: Array = []
		for c in range(15):
			var obj_id: int = -1
			if c == POS_BOX.x and r == POS_BOX.y:
				obj_id = 21 # Tile16_Box/Box01
			elif c == POS_ROCK.x and r == POS_ROCK.y:
				obj_id = 12 # Tile16_Static/Rock01
			elif c == POS_HERB.x and r == POS_HERB.y:
				obj_id = 36 # Tile16_Passble/Herb01
			row.append({
				"ground": 6 + ((r + c) % 4), # Tile16_Ground/Army01..04
				"object": obj_id,
			})
		rows.append(row)
	return {
		"cols": 15,
		"rows": 13,
		"spawns": [[1, 1], [13, 11], [13, 1], [1, 11]],
		"grid": rows,
		"items": [],
		"item_drop_rate": 0,
	}


func _place_field_item(mc: MatchController, col: int, row: int, item_code: int, raw_name: String = "") -> void:
	var item_obj: GOItem = mc._create_field_item_obj(col, row, item_code, raw_name)
	mc.field_items.append({
		"col": col,
		"row": row,
		"item_code": item_code,
		"name": item_obj.template_name,
		"obj": item_obj,
	})


func _spawn_ship_test_field_mounts(mc: MatchController) -> void:
	_place_field_item(mc, COL_TURTLE0, ROW_MOUNTS, AssetEnums.EItemCode.ITEM_TURTLE0, "Item/Turtle0")
	_place_field_item(mc, COL_AIRSHIP_BROKEN, ROW_MOUNTS, AssetEnums.EItemCode.ITEM_AIRSHIP_BROKEN, "Item/AirshipBroken")
	_place_field_item(mc, COL_TANK, ROW_MOUNTS, AssetEnums.EItemCode.ITEM_TANK, "Item/Tank")
	_place_field_item(mc, COL_SHARK, ROW_MOUNTS, AssetEnums.EItemCode.ITEM_SHARK, "Item/Shark")
	_place_field_item(mc, COL_OCTOPUS0, ROW_MOUNTS, AssetEnums.EItemCode.ITEM_OCTOPUS0, "Item/Octopus0")


func _create_ship_test_match(seed_val: int) -> Dictionary:
	var ctx: AppContext = _setup_camp_ctx()
	var router := StageRouter.new(ctx)
	var mc: MatchController = router.start_match_from_context(_build_ship_test_map(), _ship_test_id_to_name(), 1, seed_val)
	mc.set_slot_remote_controlled(1, true)
	_spawn_ship_test_field_mounts(mc)
	return {"ctx": ctx, "router": router, "mc": mc}


func _walk_right_until_mounted(ctx: AppContext, mc: MatchController, expected_ship_id: int, max_ticks: int = 30) -> bool:
	var p0: GOBomber = mc.bombers[0]
	ctx.input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYDOWN, MatchController.VK_RIGHT)
	var mounted: bool = false
	for _t in range(max_ticks):
		mc.step_tick()
		if p0.is_mounted_ship and p0.ship != null and p0.ship.ship_id == expected_ship_id:
			mounted = true
			break
	ctx.input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYUP, MatchController.VK_RIGHT)
	p0.move_input_dir = -1
	return mounted


func run() -> Array[String]:
	var failures: Array[String] = []
	_test_scenario_a_walk_onto_field_mount_and_hop_lock(failures)
	_test_scenario_b_upgrade_weak_ships_and_flying_collision(failures)
	_test_scenario_c_bomb_blast_dismount_and_fall_lock(failures)
	_test_scenario_d_tank_firing_and_shark_eat_throw(failures)
	return failures


func _test_scenario_a_walk_onto_field_mount_and_hop_lock(failures: Array[String]) -> void:
	var env: Dictionary = _create_ship_test_match(4101)
	var ctx: AppContext = env["ctx"] as AppContext
	var mc: MatchController = env["mc"] as MatchController
	var p0: GOBomber = mc.bombers[0]

	# Verify Camp test map tiles and all 5 field mount items exist.
	_check(mc.tile_grid.get_tile_type(POS_BOX.x, POS_BOX.y) == MapEnums.ETileType.TILE_BOX, "Camp Ship test map places Tile16_Box/Box01 at (5,3)", failures)
	_check(mc.tile_grid.get_tile_type(POS_ROCK.x, POS_ROCK.y) == MapEnums.ETileType.TILE_STATIC, "Camp Ship test map places Tile16_Static/Rock01 at (7,3)", failures)
	_check(mc.tile_grid.get_tile_type(POS_HERB.x, POS_HERB.y) == MapEnums.ETileType.TILE_PASSABLE, "Camp Ship test map places Tile16_Passble/Herb01 at (9,3)", failures)
	_check(mc.field_items.size() == 5, "Camp Ship test map spawns all 5 field mount items", failures)

	# Scenario A: Walk right from (1,1) onto ITEM_TURTLE0 at (2,1).
	ctx.drain_sounds()
	var mounted_turtle: bool = _walk_right_until_mounted(ctx, mc, AssetEnums.EShipId.SHIP_TURTLE0, 20)
	var sounds: Array[int] = ctx.drain_sounds()
	_check(mounted_turtle and p0.is_mounted_ship, "Walking onto ITEM_TURTLE0 mounts bomber onto Ship/Turtle0", failures)
	_check(p0.ship != null and p0.ship.ship_id == AssetEnums.EShipId.SHIP_TURTLE0 and p0.ship.template_name == "Ship/Turtle0", "Mounted ship is Ship/Turtle0 (ship_id=3)", failures)
	_check(p0.get_base_speed() == 2, "Ship/Turtle0 sets bomber base speed to 2", failures)
	_check(p0.ship_ride_counter == GOBomber.SHIP_RIDE_MOUNT_TICKS and p0.mount_hop_ticks == GOBomber.SHIP_RIDE_MOUNT_TICKS, "Mounting Ship/Turtle0 initializes 15-tick mount counter", failures)
	_check(p0.state >= GOBomber.STATE_STOP_RIDE_BASE and p0.state <= GOBomber.STATE_STOP_RIDE_BASE + 3, "Mounting Ship/Turtle0 uses StopRide pose instead of Jump", failures)
	_check(not sounds.has(70), "Mounting Ship/Turtle0 does NOT emit AirDrop SFX 70 (sub_89CAC8 only plays 154 for Tank)", failures)

	# Airborne lock: cannot move or place bomb while mounting (ship_ride_counter > 0), unlocked at tick 15.
	var mount_start_x: int = p0.pos_x
	p0.move_input_dir = GOBomberBase.DIR_RIGHT
	_check(not mc.try_place_bomb(0), "try_place_bomb(0) returns false while mount_hop_ticks > 0", failures)
	for _t in range(GOBomber.SHIP_RIDE_MOUNT_TICKS):
		mc.step_tick()
	p0.move_input_dir = -1
	_check(p0.ship_ride_counter == 0 and p0.mount_hop_ticks == 0 and p0.get_jump_z_offset() == 0, "Mount hop completes cleanly after 15 ticks", failures)
	_check(p0.pos_x == mount_start_x, "Bomber cannot walk away before mount animation finishes", failures)
	_check(mc.try_place_bomb(0), "try_place_bomb(0) returns true once landed (ship_ride_counter == 0)", failures)


func _test_scenario_b_upgrade_weak_ships_and_flying_collision(failures: Array[String]) -> void:
	var env: Dictionary = _create_ship_test_match(4102)
	var ctx: AppContext = env["ctx"] as AppContext
	var mc: MatchController = env["mc"] as MatchController
	var p0: GOBomber = mc.bombers[0]

	# 1. Ship/Turtle0 (id=3, spd 2) + ITEM_CAN -> Ship/Turtle1 (id=4, spd 9) + RedSpark FX.
	_check(_walk_right_until_mounted(ctx, mc, AssetEnums.EShipId.SHIP_TURTLE0, 20), "Walks onto ITEM_TURTLE0 before Can upgrade", failures)
	for _mt in range(GOBomber.SHIP_RIDE_MOUNT_TICKS):
		mc.step_tick()
	_check(p0.ship.ship_id == AssetEnums.EShipId.SHIP_TURTLE0 and p0.get_base_speed() == 2, "Pre-upgrade Turtle0 has id=3, speed=2", failures)
	mc.active_effects.clear()
	ctx.drain_sounds()
	var can_slot_1: int = mc.give_active_item(0, AssetEnums.EItemCode.ITEM_CAN, 1)
	_check(mc.use_belt_slot(0, can_slot_1), "ITEM_CAN upgrades Turtle0 via GRP_SHIP_UPGRADE", failures)
	var upg_sounds: Array[int] = ctx.drain_sounds()
	_check(p0.ship.ship_id == AssetEnums.EShipId.SHIP_TURTLE1 and p0.ship.template_name == "Ship/Turtle1" and p0.get_base_speed() == 9, "Turtle0 upgrades to Ship/Turtle1 (id=4, speed=9)", failures)
	_check(upg_sounds.has(168), "Ship/Turtle0 -> Ship/Turtle1 upgrade emits authentic Wave/Itm_UseCan (168, sub_59ADD8)", failures)

	# 1b. Already mounted on a ship: picking up / mounting another ship (non-upgrade) must NOT switch ships.
	_check(not mc.mount_ship(0, AssetEnums.EShipId.SHIP_OCTOPUS0), "mount_ship returns false when already mounted (non-upgrade)", failures)
	_check(p0.ship.ship_id == AssetEnums.EShipId.SHIP_TURTLE1, "Non-upgrade mount_ship keeps current Ship/Turtle1", failures)

	# 2. Ship/Octopus0 (id=6, spd 2) + ITEM_CAN (p6=6 -> p5=7) -> Ship/Octopus1 (id=7, spd 9).
	mc.dismount_ship(0)
	for _do in range(GOBomber.SHIP_RIDE_DISMOUNT_TICKS):
		mc.step_tick()
	p0.clamp_pos_and_set_bound(TileGrid.grid_to_pixel_anchor(COL_OCTOPUS0 - 1, ROW_MOUNTS).x, TileGrid.grid_to_pixel_anchor(COL_OCTOPUS0 - 1, ROW_MOUNTS).y, mc.tile_grid.rows)
	_check(_walk_right_until_mounted(ctx, mc, AssetEnums.EShipId.SHIP_OCTOPUS0, 20), "Walks onto ITEM_OCTOPUS0 before Can upgrade", failures)
	for _mo in range(GOBomber.SHIP_RIDE_MOUNT_TICKS):
		mc.step_tick()
	_check(p0.ship.ship_id == AssetEnums.EShipId.SHIP_OCTOPUS0 and p0.get_base_speed() == 2, "Pre-upgrade Octopus0 has id=6, speed=2", failures)
	var can_slot_2: int = mc.give_active_item(0, AssetEnums.EItemCode.ITEM_CAN, 1)
	_check(mc.use_belt_slot(0, can_slot_2), "ITEM_CAN upgrades Octopus0 via p6=6 -> p5=7", failures)
	_check(p0.ship.ship_id == AssetEnums.EShipId.SHIP_OCTOPUS1 and p0.ship.template_name == "Ship/Octopus1" and p0.get_base_speed() == 9, "Octopus0 upgrades to Ship/Octopus1 (id=7, speed=9)", failures)

	# 3. Ship/AirshipBroken (id=5, spd 2) + ITEM_SPANNER -> Ship/Airship (id=1, spd 10, flying over Box01 & bombs, blocked by Rock01).
	mc.dismount_ship(0)
	for _da in range(GOBomber.SHIP_RIDE_DISMOUNT_TICKS):
		mc.step_tick()
	p0.clamp_pos_and_set_bound(TileGrid.grid_to_pixel_anchor(COL_AIRSHIP_BROKEN - 1, ROW_MOUNTS).x, TileGrid.grid_to_pixel_anchor(COL_AIRSHIP_BROKEN - 1, ROW_MOUNTS).y, mc.tile_grid.rows)
	_check(_walk_right_until_mounted(ctx, mc, AssetEnums.EShipId.SHIP_AIRSHIP_BROKEN, 20), "Walks onto ITEM_AIRSHIP_BROKEN before Spanner upgrade", failures)
	for _ma in range(GOBomber.SHIP_RIDE_MOUNT_TICKS):
		mc.step_tick()
	_check(p0.ship.ship_id == AssetEnums.EShipId.SHIP_AIRSHIP_BROKEN and p0.get_base_speed() == 2, "Pre-upgrade AirshipBroken has id=5, speed=2", failures)
	var spanner_slot: int = mc.give_active_item(0, AssetEnums.EItemCode.ITEM_SPANNER, 1)
	_check(mc.use_belt_slot(0, spanner_slot), "ITEM_SPANNER upgrades AirshipBroken via p4=5 -> p3=1", failures)
	_check(p0.ship.ship_id == AssetEnums.EShipId.SHIP_AIRSHIP and p0.ship.template_name == "Ship/Airship" and p0.get_base_speed() == 10, "AirshipBroken upgrades to Ship/Airship (id=1, speed=10)", failures)
	_check(p0.is_flying_mount(), "Upgraded Ship/Airship reports is_flying_mount() == true", failures)
	_check(p0.has_ship_ability(1), "Upgraded Ship/Airship enables ability 1 (m_fAbNotEatItem)", failures)
	_check(GOBomber.DEFAULT_SHIP_FUEL == 680, "DEFAULT_SHIP_FUEL matches ca_unpacked.exe 0x2A8 (680)", failures)
	_check(ActiveItemMan.get_ship_spec(9999).is_empty(), "ActiveItemMan.get_ship_spec has no fallback for unknown ship_id", failures)
	var pre_items: int = mc.field_items.size()
	var acell: Vector2i = p0.get_grid_cell()
	_place_field_item(mc, acell.x, acell.y, AssetEnums.EItemCode.ITEM_BOMB, "Item/Bomb")
	mc._check_item_pickup_for_bomber(0)
	_check(mc.field_items.size() == pre_items + 1, "Mounted Ship/Airship cannot pick up field items (m_fAbNotEatItem)", failures)
	mc.field_items.pop_back()

	# Verify flying Airship passes over Box01 (5,3) and bomb at (6,3), and is still blocked by Rock01 (7,3).
	var bomb_cell := Vector2i(6, 3)
	var obstacle_bomb: GOBomb = mc._spawn_bomb_object_at(1, bomb_cell, 0, 0, 1, 200)
	_check(obstacle_bomb != null, "Placed stationary bomb at (6,3) between Box01 and Rock01", failures)
	_check(not p0.is_cell_blocked(POS_BOX.x, POS_BOX.y), "Flying Airship is NOT blocked by TILE_BOX (Box01)", failures)
	_check(not p0.is_cell_blocked(bomb_cell.x, bomb_cell.y), "Flying Airship is NOT blocked by bombs", failures)
	_check(p0.is_cell_blocked(POS_ROCK.x, POS_ROCK.y), "Flying Airship IS still blocked by TILE_STATIC (Rock01)", failures)
	p0.clamp_pos_and_set_bound(TileGrid.grid_to_pixel_anchor(4, 3).x, TileGrid.grid_to_pixel_anchor(4, 3).y, mc.tile_grid.rows)
	for _fly in range(12):
		p0.move_in_direction(GOBomberBase.DIR_RIGHT, p0.get_base_speed())
	var landed_cell: Vector2i = p0.get_grid_cell()
	_check(landed_cell.x == 6 and landed_cell.y == 3, "Flying Airship flies right across Box01 (5,3) and bomb (6,3) and stops at Rock01 (7,3)", failures)

	# 4. Ship/RailCar (id=8, spd 2) + ITEM_MOTOR (GRP_SHIP_MOTOR, sub_59AEA1) -> attr_speed = [9, 0], speed == 9, SFX 169.
	mc.dismount_ship(0)
	for _dmr in range(GOBomber.SHIP_RIDE_DISMOUNT_TICKS):
		mc.step_tick()
	mc.mount_ship(0, AssetEnums.EShipId.SHIP_RAIL_CAR, false)
	for _mr in range(GOBomber.SHIP_RIDE_MOUNT_TICKS):
		mc.step_tick()
	_check(p0.ship.ship_id == AssetEnums.EShipId.SHIP_RAIL_CAR and p0.get_base_speed() == 2 and not p0.ship_turbo_override, "Pre-motor RailCar has id=8, speed=2, ship_turbo_override == false", failures)
	var motor_slot: int = mc.give_active_item(0, AssetEnums.EItemCode.ITEM_MOTOR, 2)
	ctx.drain_sounds()
	_check(mc.use_belt_slot(0, motor_slot), "ITEM_MOTOR activates GRP_SHIP_MOTOR on Ship/RailCar", failures)
	var motor_sounds: Array[int] = ctx.drain_sounds()
	_check(p0.ship.attr_speed == [9, 0] and p0.get_base_speed() == 9 and not p0.ship_turbo_override, "ITEM_MOTOR sets attr_speed=[9, 0] and speed==9 without fabricated turbo override", failures)
	_check(not mc.use_belt_slot(0, motor_slot), "ITEM_MOTOR rejects duplicate activation when attr_speed already matches (sub_59AEA1)", failures)
	_check(motor_sounds.has(169), "ITEM_MOTOR emits authentic Wave/Itm_UseMotor (169)", failures)


func _test_scenario_c_bomb_blast_dismount_and_fall_lock(failures: Array[String]) -> void:
	var env: Dictionary = _create_ship_test_match(4103)
	var ctx: AppContext = env["ctx"] as AppContext
	var mc: MatchController = env["mc"] as MatchController
	var p0: GOBomber = mc.bombers[0]

	# Mount Ship/Turtle1, land cleanly, place bomb on (3,5), and stand in blast radius with invuln_timer = 0.
	p0.clamp_pos_and_set_bound(TileGrid.grid_to_pixel_anchor(3, 5).x, TileGrid.grid_to_pixel_anchor(3, 5).y, mc.tile_grid.rows)
	mc.mount_ship(0, AssetEnums.EShipId.SHIP_TURTLE1, false)
	for _l in range(GOBomber.SHIP_RIDE_MOUNT_TICKS):
		mc.step_tick()
	_check(p0.ship_ride_counter == 0 and p0.mount_hop_ticks == 0 and p0.is_mounted_ship, "Ship/Turtle1 landed and ready to place bomb", failures)
	p0.invuln_timer = 0
	_check(mc.try_place_bomb(0), "Mounted Ship/Turtle1 places bomb at (3,5)", failures)
	ctx.drain_sounds()

	var dismount_started_by_blast: bool = false
	var blast_sounds: Array[int] = []
	for _wait in range(120):
		mc.step_tick()
		blast_sounds.append_array(ctx.drain_sounds())
		if p0.ship_ride_counter < 0:
			dismount_started_by_blast = true
			break

	_check(dismount_started_by_blast and p0.is_mounted_ship, "Bomb detonation starts 50-tick dismount while ship stays visible to blink", failures)
	_check(not p0.is_trapped and not p0.is_dead, "Ship absorbs bomb blast so bomber is NOT trapped or killed", failures)
	_check(int(mc.bomber_stats[0]["ship_id"]) == 0, "Dismount clears bomber_stats ship_id to 0", failures)
	_check(p0.invuln_timer >= 45, "Dismount grants invuln_timer >= 45", failures)
	_check(p0.ship_ride_counter < 0 and p0.state >= GOBomber.STATE_STOP_RIDE_BASE and p0.state <= GOBomber.STATE_STOP_RIDE_BASE + 3, "Dismount holds StopRide pose during -50 tick transition", failures)
	_check(not blast_sounds.has(71), "Dismount does NOT emit AirDrop SFX 71 (sub_59F248 / sub_59937D)", failures)

	# Locked while dismounting: cannot move or place bomb until ship_ride_counter reaches 0.
	var dm_start_x: int = p0.pos_x
	p0.move_input_dir = GOBomberBase.DIR_RIGHT
	_check(not mc.try_place_bomb(0), "try_place_bomb(0) returns false while dismounting (ship_ride_counter < 0)", failures)
	while p0.ship_ride_counter < 0:
		mc.step_tick()
	p0.move_input_dir = -1
	_check(p0.pos_x == dm_start_x, "Bomber cannot walk away before dismount animation finishes", failures)
	_check(not p0.is_mounted_ship and p0.ship_ride_counter == 0 and p0.get_jump_z_offset() == 0, "Dismount completes cleanly at counter == 0 and clears ship", failures)
	_check(p0.state >= GOBomber.STATE_STOP_BASE and p0.state <= GOBomber.STATE_STOP_BASE + 3, "Dismount end converts StopRide (8..11) to Stop (12..15)", failures)
	_check(mc.try_place_bomb(0), "try_place_bomb(0) returns true immediately after dismount finishes", failures)


func _test_scenario_d_tank_firing_and_shark_eat_throw(failures: Array[String]) -> void:
	var env: Dictionary = _create_ship_test_match(4104)
	var ctx: AppContext = env["ctx"] as AppContext
	var mc: MatchController = env["mc"] as MatchController
	var p0: GOBomber = mc.bombers[0]

	# 1. Tank (id=12): walk onto field ITEM_TANK, fire ground-sliding bomb (SLIDE_KICK, state 8 + facing, NO 26-tick cd, ONLY SFX 152), respect max_bombs.
	p0.clamp_pos_and_set_bound(TileGrid.grid_to_pixel_anchor(COL_TANK - 1, ROW_MOUNTS).x, TileGrid.grid_to_pixel_anchor(COL_TANK - 1, ROW_MOUNTS).y, mc.tile_grid.rows)
	_check(_walk_right_until_mounted(ctx, mc, AssetEnums.EShipId.SHIP_TANK, 20), "Walks onto field ITEM_TANK to mount Ship/Tank (id=12)", failures)
	for _lt in range(GOBomber.SHIP_RIDE_MOUNT_TICKS):
		mc.step_tick()
	p0.clamp_pos_and_set_bound(TileGrid.grid_to_pixel_anchor(2, 7).x, TileGrid.grid_to_pixel_anchor(2, 7).y, mc.tile_grid.rows)
	p0.move_dir = GOBomberBase.DIR_RIGHT
	mc.bomber_stats[0]["max_bombs"] = 1
	ctx.drain_sounds()
	var tank_fired: bool = mc.try_place_bomb(0)
	var tank_sounds: Array[int] = ctx.drain_sounds()
	_check(tank_fired and mc.bombs.size() == 1 and mc.bombs[0].slide_state == GOBomb.SLIDE_KICK, "Tank firing launches a ground-sliding bomb forward (SLIDE_KICK)", failures)
	_check(p0.ship.state == 8 + GOBomberBase.DIR_RIGHT, "Tank firing sets ship.state == 8 + facing", failures)
	_check(int(mc.bomber_stats[0]["ship_fire_cd"]) == 0, "Tank firing has no 26-tick cooldown (sub_5B1D7B)", failures)
	_check(tank_sounds.has(152) and not tank_sounds.has(155), "Tank firing emits ONLY Wave/Itm_TankFire (152), NOT Itm_SharkFire (155)", failures)
	_check(not mc.try_place_bomb(0), "Tank firing respects bomber max_bombs limit (1 active / 1 max)", failures)
	mc.bomber_stats[0]["max_bombs"] = 2
	_check(mc.try_place_bomb(0) and mc.count_active_bombs_for_slot(0) == 2 and mc.bombs[1].slide_state == GOBomb.SLIDE_KICK, "Tank fires second sliding bomb immediately once max_bombs is raised to 2", failures)

	# Tank blocked directly ahead by a wall places a stationary bomb under itself (sub_5B0053 fallback).
	mc.bombs.clear()
	mc.bomb_fuses.clear()
	mc.bomber_stats[0]["ship_fire_cd"] = 0
	mc.tile_grid.set_cell(3, 7, MapEnums.ETileType.TILE_STATIC, 1, 0, false)
	p0.clamp_pos_and_set_bound(TileGrid.grid_to_pixel_anchor(2, 7).x, TileGrid.grid_to_pixel_anchor(2, 7).y, mc.tile_grid.rows)
	p0.move_dir = GOBomberBase.DIR_RIGHT
	_check(mc.try_place_bomb(0) and mc.bombs.size() == 1 and mc.bombs[0].slide_state == GOBomb.SLIDE_IDLE and mc.bombs[0].grid_col == 2 and mc.bombs[0].grid_row == 7, "Blocked Tank drops stationary bomb under itself instead of sliding into wall", failures)
	mc.tile_grid.set_cell(3, 7, MapEnums.ETileType.TILE_GROUND, -1, 0, false)

	# 2. Shark (id=16): dismount Tank first, then walk onto field ITEM_SHARK.
	mc.bombs.clear()
	mc.bomb_fuses.clear()
	mc.bomber_stats[0]["ship_fire_cd"] = 0
	mc.bomber_stats[0]["max_bombs"] = 6
	mc.dismount_ship(0)
	for _ds in range(GOBomber.SHIP_RIDE_DISMOUNT_TICKS):
		mc.step_tick()
	p0.clamp_pos_and_set_bound(TileGrid.grid_to_pixel_anchor(COL_SHARK - 1, ROW_MOUNTS).x, TileGrid.grid_to_pixel_anchor(COL_SHARK - 1, ROW_MOUNTS).y, mc.tile_grid.rows)
	_check(_walk_right_until_mounted(ctx, mc, AssetEnums.EShipId.SHIP_SHARK, 20), "Walks onto field ITEM_SHARK to mount Ship/Shark (id=16)", failures)
	for _ls in range(GOBomber.SHIP_RIDE_MOUNT_TICKS):
		mc.step_tick()

	# 2a. Empty Shark (eaten == 0) fires a single ground-sliding bomb like Tank (sub_5B19B3 -> sub_5B0053).
	p0.clamp_pos_and_set_bound(TileGrid.grid_to_pixel_anchor(2, 7).x, TileGrid.grid_to_pixel_anchor(2, 7).y, mc.tile_grid.rows)
	p0.move_dir = GOBomberBase.DIR_RIGHT
	ctx.drain_sounds()
	var empty_shark_fired: bool = mc.try_place_bomb(0)
	var empty_shark_sounds: Array[int] = ctx.drain_sounds()
	_check(empty_shark_fired and mc.bombs.size() == 1 and mc.bombs[0].slide_state == GOBomb.SLIDE_KICK, "Empty Shark (eaten==0) fires a ground-sliding bomb (SLIDE_KICK)", failures)
	_check(empty_shark_sounds.has(155), "Empty Shark fire emits authentic Wave/Itm_SharkFire (155)", failures)
	mc.bombs.clear()
	mc.bomb_fuses.clear()
	mc.bomber_stats[0]["ship_fire_cd"] = 0

	# 2b. Shark automatically eats adjacent stationary bombs on walk contact (up to 3), updating Ship/Shark00 -> Shark01 -> Shark02 + GOShipEffectSharkEatBomb + SFX 156.
	p0.clamp_pos_and_set_bound(TileGrid.grid_to_pixel_anchor(2, 7).x, TileGrid.grid_to_pixel_anchor(2, 7).y, mc.tile_grid.rows)
	p0.move_dir = GOBomberBase.DIR_RIGHT
	p0.move_input_dir = GOBomberBase.DIR_RIGHT
	mc.bomber_stats[0]["can_kick"] = true
	for eat_n in range(1, 4):
		var snack: GOBomb = mc._spawn_bomb_object_at(1, Vector2i(3, 7), 0, 0, 1, 200)
		_check(snack != null, "Spawned snack bomb #%d at (3,7) for Shark walk-eat" % eat_n, failures)
		ctx.drain_sounds()
		mc._try_kick_or_push_for_bomber(0)
		var eat_sounds: Array[int] = ctx.drain_sounds()
		_check(mc.bombs.is_empty() and int(mc.bomber_stats[0]["shark_eaten_bombs"]) == eat_n, "Shark walk-contact automatically eats bomb #%d without pressing Space" % eat_n, failures)
		_check(p0.ship.state == 12 + GOBomberBase.DIR_RIGHT and eat_sounds.has(156), "Shark eat #%d sets ship.state == 12 + facing and emits SFX 156" % eat_n, failures)
		var expected_tpl: String = "Ship/Shark01" if eat_n < 3 else "Ship/Shark02"
		_check(p0.ship.template_name == expected_tpl, "Shark template updates to %s at eaten=%d" % [expected_tpl, eat_n], failures)
		_check(p0.ship.ship_effect is GOShipEffectSharkEatBomb and p0.ship.ship_effect.is_valid, "Shark eat #%d triggers GOShipEffectSharkEatBomb visual effect" % eat_n, failures)

	# 2c. When full (eaten == 3), walking into a 4th bomb with Shoe kicks it instead of eating (cap stays 3).
	var fourth_bomb: GOBomb = mc._spawn_bomb_object_at(1, Vector2i(3, 7), 0, 0, 1, 200)
	_check(fourth_bomb != null, "Spawned 4th bomb at (3,7) while Shark stomach is full (eaten==3)", failures)
	mc._try_kick_or_push_for_bomber(0)
	_check(int(mc.bomber_stats[0]["shark_eaten_bombs"]) == 3 and mc.bombs.size() == 1 and fourth_bomb.slide_state == GOBomb.SLIDE_KICK, "Full Shark (eaten==3) does not exceed cap and falls back to kick when equipped with Shoe", failures)
	mc.bombs.clear()
	mc.bomb_fuses.clear()
	p0.move_input_dir = -1

	# 2d. Shark spit (eaten == 2 -> spits 2 * 2 = 4 bombs via SLIDE_THROW_FAR to distinct valid cells, resets to Shark00, emits SFX 157).
	mc.bomber_stats[0]["shark_eaten_bombs"] = 2
	p0.ship.set_shark_eaten_tier(2, true)
	mc.bomber_stats[0]["ship_fire_cd"] = 0
	p0.clamp_pos_and_set_bound(TileGrid.grid_to_pixel_anchor(2, 7).x, TileGrid.grid_to_pixel_anchor(2, 7).y, mc.tile_grid.rows)
	p0.move_dir = GOBomberBase.DIR_RIGHT
	ctx.drain_sounds()
	var shark_spit: bool = mc.try_place_bomb(0)
	var spit_sounds: Array[int] = ctx.drain_sounds()
	_check(shark_spit and mc.bombs.size() == 4, "Shark with eaten==2 spits 2*2=4 bombs (sub_5B19B3 / sub_591E1D)", failures)
	var distinct_targets: Dictionary = {}
	var all_far_throw: bool = true
	for sb: GOBomb in mc.bombs:
		if sb.slide_state != GOBomb.SLIDE_THROW_FAR:
			all_far_throw = false
		distinct_targets[Vector2i(sb.grid_col, sb.grid_row)] = true
	_check(all_far_throw and distinct_targets.size() == 4, "All 4 spat Shark bombs use SLIDE_THROW_FAR and target 4 distinct valid cells", failures)
	_check(int(mc.bomber_stats[0]["shark_eaten_bombs"]) == 0 and p0.ship.template_name == "Ship/Shark00", "Shark spit resets eaten count to 0 and restores Ship/Shark00 template", failures)
	_check(p0.ship.state == 8 + GOBomberBase.DIR_RIGHT and int(mc.bomber_stats[0]["ship_fire_cd"]) == 26, "Shark spit sets ship.state == 8 + facing and ship_fire_cd == 26", failures)
	_check(spit_sounds.has(157), "Shark spit emits authentic Wave/Itm_SharkThrowBomb (157)", failures)

