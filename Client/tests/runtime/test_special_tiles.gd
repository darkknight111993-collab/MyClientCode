class_name TestSpecialTiles
extends RefCounted


func _check(cond: bool, msg: String, failures: Array[String]) -> void:
	if not cond:
		failures.append(msg)


func _make_empty_grid(cols: int, rows: int, ground_id: int = 1) -> Array:
	var grid: Array = []
	for _r in range(rows):
		var row: Array = []
		for _c in range(cols):
			row.append({"ground": ground_id, "object": -1})
		grid.append(row)
	return grid


func _setup_ctx_with_xml() -> AppContext:
	var ctx: AppContext = AppContext.new()
	var xml: String = "<TileInfo>" \
		+ '<Tile Name="Tile00_Ground/Grass00" Data="0000000001000000010000000000000000000000ffffffff0000000000000000000000000000000000cc00000000000000000000" />' \
		+ '<Tile Name="Tile00_Box/BoxGray" Data="02000000000000000100000000000000000000000000000000000000000000000000000000000000000000000000000000000000" />' \
		+ '<Tile Name="Tile16_Box/StrongBox01" Data="02000000050000000100000000000000000000000000000000000000000000000000000000000000000000000000000000000000" />' \
		+ '<Tile Name="Tile30_Box/PinBlock01" Data="02000000ff0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000" />' \
		+ '<Tile Name="Tile00_Passable/Herb00" Data="0300000001010101010101010101010100000000000000000000000000000000e8cc1d018e374100e8cc1d010000000000000000" />' \
		+ '<Tile Name="Tile16_Passble/ArmyTent01" Data="03000000000100010001000100010001000000000000000001000000000000000a39d27700000000ffffffff0000000000000000" />' \
		+ '<Tile Name="Tile16_Passble/BombProof01" Data="03000000000000010000000100000001000000000000000001000000000000000000e30000000000000000000000000000000000" />' \
		+ '<Tile Name="Tile16_Passble/Line01" Data="03000000000000000100010001010101010000010100000001000000000000000031f8770000000018fb12000000000000000000" />' \
		+ '<Tile Name="Tile16_Passble/PinTile01" Data="03000000010101010101010101010101010101010100000001000000000000000000e30000000000000000000000000000000000" />' \
		+ '<Tile Name="Tile16_Passble/Herb01" Data="03000000010101010101010100000000000000000000000000000000000000000000000000000000000000000000000000000000" />' \
		+ '<Tile Name="Tile16_Static/PinPillar01" Data="01000000010000000100000000000000000000000101010100000000000000000000000000000000000000000000000000000000" />' \
		+ '<Tile Name="Tile16_Static/PinPillar02" Data="010000000100000001000000000000000000000000010000000000006499f8770000e300f06ae300000000000000000000000000" />' \
		+ '<Tile Name="Tile16_Ground/Army01" Data="0000000001000000010000000000000000000000ffffffff0000000000000000000000000000000000cc00000000000000000000" />' \
		+ '<Tile Name="Tile16_Ground/Army02" Data="0000000001000000010000000000000000000000ffffffff0000000000000000000000000000000000cc00000000000000000000" />' \
		+ '<Tile Name="Tile16_Ground/Army03" Data="0000000001000000010000000000000000000000ffffffff0000000000000000000000000000000000cc00000000000000000000" />' \
		+ '<Tile Name="Tile16_Ground/Army04" Data="0000000001000000010000000000000000000000ffffffff0000000000000000000000000000000000cc00000000000000000000" />' \
		+ '<Tile Name="Tile16_Ground/PinGround01" Data="0000000001000000010000000000000000000000ffffffff00000000000000000000000000000000009010270000000000000000" />' \
		+ '<Tile Name="Tile18_Ground/Hole00" Data="0000000001000000010000000000000000000000ffffffff00000000000000000000000000000000000000000000000000000000" />' \
		+ '<Tile Name="Tile02_Ground/Ice00" Data="0000000001000000010000000000000000000000ffffffff0000000000000000000000000000000000cc00000000000000000000" />' \
		+ '<Tile Name="Tile33_Passble/Pass_Right" Data="0300000001010101010101010101010101010101010000000100000000000000000000000000000000000000ca92380118b55908" />' \
		+ "</TileInfo>"
	ctx.load_tile_info_xml(xml)
	return ctx


func _base_id_to_name() -> Dictionary:
	return {
		1: "Tile00_Ground/Grass00",
		2: "Tile16_Ground/PinGround01",
		3: "Tile18_Ground/Hole00",
		4: "Tile02_Ground/Ice00",
		6: "Tile16_Ground/Army01",
		7: "Tile16_Ground/Army02",
		8: "Tile16_Ground/Army03",
		9: "Tile16_Ground/Army04",
		10: "Tile00_Static/HouseBlue",
		11: "Tile16_Static/PinPillar02",
		13: "Tile16_Static/PinPillar01",
		20: "Tile00_Box/BoxGray",
		22: "Tile16_Box/StrongBox01",
		23: "Tile30_Box/PinBlock01",
		30: "Tile00_Passable/Herb00",
		31: "Tile16_Passble/ArmyTent01",
		32: "Tile16_Passble/BombProof01",
		33: "Tile16_Passble/Line01",
		34: "Tile16_Passble/PinTile01",
		35: "Tile33_Passble/Pass_Right",
		36: "Tile16_Passble/Herb01",
	}


func run() -> Array[String]:
	var failures: Array[String] = []
	_test_tile_info_52_byte_decoding(failures)
	_test_cover_hiding_fading_and_sfx(failures)
	_test_bombproof_and_tent_direction_gating(failures)
	_test_pin_ground_and_pin_pillar(failures)
	_test_hole_chain_explosion(failures)
	_test_ice_conveyor_teleport_and_dynamic_map(failures)
	_test_box_lifecycle_passable_layering_and_tile_animations(failures)
	_test_camp_tile16_special_tiles(failures)
	_test_tile_collision_events(failures)
	_test_ground_blocked_object_prop_collision(failures)
	_test_spike_hazards_detonate_all_bomb_states(failures)
	_test_audited_tile_behaviors(failures)
	return failures


func _test_tile_info_52_byte_decoding(failures: Array[String]) -> void:
	var ctx: AppContext = _setup_ctx_with_xml()
	_check(ctx.tile_info_man != null and ctx.tile_info_man.has_tile_info("tile16_passble\\armytent01"), "MapObjToTileInfo resolves normalized case-insensitive tile names", failures)
	var bp: Dictionary = ctx.tile_info_by_name.get("Tile16_Passble/BombProof01", {})
	_check(int(bp.get("tile_type", -1)) == MapEnums.ETileType.TILE_PASSABLE, "BombProof01 decodes as TILE_PASSABLE", failures)
	_check((bp.get("pass_in_mask", PackedByteArray()) as PackedByteArray) == PackedByteArray([0, 0, 0, 1]), "BombProof01 pass_in_mask=[0,0,0,1]", failures)
	_check((bp.get("blast_pass_mask", PackedByteArray()) as PackedByteArray) == PackedByteArray([0, 0, 0, 1]), "BombProof01 blast_pass_mask=[0,0,0,1]", failures)

	var line: Dictionary = ctx.tile_info_by_name.get("Tile16_Passble/Line01", {})
	_check((line.get("pass_in_mask", PackedByteArray()) as PackedByteArray) == PackedByteArray([0, 0, 0, 0]), "Line01 pass_in_mask=[0,0,0,0]", failures)
	_check((line.get("pass_out_mask", PackedByteArray()) as PackedByteArray) == PackedByteArray([1, 0, 1, 0]), "Line01 pass_out_mask=[1,0,1,0]", failures)
	_check((line.get("blast_pass_mask", PackedByteArray()) as PackedByteArray) == PackedByteArray([1, 1, 1, 1]), "Line01 blast_pass_mask=[1,1,1,1]", failures)
	_check(int(line.get("tile_attr_19", 0)) == 1, "Line01 decodes tile_attr_19", failures)
	_check(bool(line.get("show_flame_under", false)) and not bool(line.get("show_bomb_on_tile", true)) and not bool(line.get("show_item_on_tile", true)), "Line01 decodes b16=[1,0,0,1] per-layer visibility flags", failures)

	var pp: Dictionary = ctx.tile_info_by_name.get("Tile16_Static/PinPillar02", {})
	_check(int(pp.get("tile_type", -1)) == MapEnums.ETileType.TILE_STATIC, "PinPillar02 decodes as TILE_STATIC", failures)
	_check((pp.get("pin_dir_mask", PackedByteArray()) as PackedByteArray) == PackedByteArray([0, 1, 0, 0]), "PinPillar02 pin_dir_mask=[0,1,0,0]", failures)

	var sb: Dictionary = ctx.tile_info_by_name.get("Tile16_Box/StrongBox01", {})
	_check(int(sb.get("tile_type", -1)) == MapEnums.ETileType.TILE_BOX, "StrongBox01 decodes as TILE_BOX", failures)
	_check(int(sb.get("damage_count", -1)) == 5, "StrongBox01 decodes damage_count == 5", failures)
	_check(bool(sb.get("movable", false)), "StrongBox01 decodes movable == true", failures)

	var pb: Dictionary = ctx.tile_info_by_name.get("Tile30_Box/PinBlock01", {})
	_check(int(pb.get("tile_type", -1)) == MapEnums.ETileType.TILE_BOX, "PinBlock01 decodes as TILE_BOX", failures)
	_check(int(pb.get("damage_count", -1)) == 255, "PinBlock01 decodes damage_count == 255 (indestructible)", failures)
	_check(not bool(pb.get("movable", true)), "PinBlock01 decodes movable == false", failures)


func _test_cover_hiding_fading_and_sfx(failures: Array[String]) -> void:
	var ctx: AppContext = _setup_ctx_with_xml()
	var grid: Array = _make_empty_grid(7, 7)
	grid[1][2]["object"] = 30 # Herb00 at (2, 1)
	grid[1][3]["object"] = 31 # ArmyTent01 at (3, 1)
	var map_data: Dictionary = {
		"cols": 7,
		"rows": 7,
		"spawns": [[1, 1], [2, 1]],
		"grid": grid,
	}
	var mc: MatchController = MatchController.new(ctx)
	mc.load_map(map_data, _base_id_to_name(), "CoverTest", 1, 10)
	mc.step_tick()

	var p1: GOBomber = mc.bombers[0]
	var bot: GOBomber = mc.bombers[1]
	_check(mc.is_cell_opaque_cover(2, 1), "Herb00 cell marks opaque cover", failures)
	_check(mc.is_cell_opaque_cover(3, 1), "ArmyTent01 cell marks opaque cover", failures)
	_check(bot.overlay_hidden, "Bot inside Herb00 is hidden when P1 is outside", failures)
	_check(not p1.overlay_hidden, "P1 outside Herb00 remains visible", failures)
	_check(not mc.should_fade_passable_at(2, 1), "Herb00 stays opaque when P1 is outside", failures)

	# Move P1 into Herb00 at (2, 1).
	ctx.drain_sounds()
	var anc_herb: Vector2i = TileGrid.grid_to_pixel_anchor(2, 1)
	var anc_p1_edge: Vector2i = Vector2i(anc_herb.x - 4, anc_herb.y)
	p1.set_pos(anc_p1_edge.x, anc_p1_edge.y)
	p1.move_input_dir = GOBomberBase.DIR_RIGHT
	p1.action_state_ticks = 0
	p1.move_in_direction(GOBomberBase.DIR_RIGHT, 6)
	mc.step_tick()

	_check(p1.get_grid_cell() == Vector2i(2, 1), "P1 steps into Herb00", failures)
	_check(mc.should_fade_passable_at(2, 1), "Herb00 fades to translucent when P1 stands inside", failures)
	_check(not bot.overlay_hidden, "Bot inside Herb00 becomes revealed once P1 enters same cell", failures)
	_check(ctx.drain_sounds().has(AssetEnums.ESoundId.SOUND_HEDGEHOG_STRUGGLE), "Stepping into Herb00 emits bush sound 63", failures)

	# Move P1 into ArmyTent01 from above (row 0 -> row 1, col 3).
	var anc_above_tent: Vector2i = TileGrid.grid_to_pixel_anchor(3, 0)
	p1.set_pos(anc_above_tent.x, anc_above_tent.y + 18)
	p1.move_input_dir = -1
	p1.move_in_direction(GOBomberBase.DIR_DOWN, 6)
	mc.step_tick()
	_check(p1.get_grid_cell() == Vector2i(3, 1), "P1 enters ArmyTent01 through open TOP door", failures)
	_check(ctx.drain_sounds().has(GOTilePassable.SFX_PASS_TENT), "Entering ArmyTent01 emits tent sound 158", failures)


func _test_bombproof_and_tent_direction_gating(failures: Array[String]) -> void:
	var ctx: AppContext = _setup_ctx_with_xml()
	var grid: Array = _make_empty_grid(7, 7)
	# BombProof01 at (3, 3): pass_in=[0,0,0,1], pass_out=[0,0,0,1], blast=[0,0,0,1] (only bottom face open)
	grid[3][3]["object"] = 32
	var map_data: Dictionary = {
		"cols": 7,
		"rows": 7,
		"spawns": [[3, 4], [5, 5]],
		"grid": grid,
	}
	var mc: MatchController = MatchController.new(ctx)
	mc.load_map(map_data, _base_id_to_name(), "BunkerTest", 1, 11)
	var p1: GOBomber = mc.bombers[0]
	p1.action_state_ticks = 0

	# Walking UP from (3,4) into (3,3) enters bottom face -> allowed!
	var start_pos: Vector2i = TileGrid.grid_to_pixel_anchor(3, 4)
	p1.set_pos(start_pos.x, start_pos.y)
	for _i in range(12):
		p1.move_in_direction(GOBomberBase.DIR_UP, 5)
	_check(p1.get_grid_cell() == Vector2i(3, 3), "Bomber enters BombProof01 from open bottom face", failures)

	# Inside BombProof01 (3,3): cannot exit LEFT, UP, or RIGHT.
	_check(not mc._can_bomber_cross_tile(3, 3, 2, 3, GOBomberBase.DIR_LEFT, 0), "BombProof01 blocks exit LEFT", failures)
	_check(not mc._can_bomber_cross_tile(3, 3, 3, 2, GOBomberBase.DIR_UP, 0), "BombProof01 blocks exit UP", failures)
	_check(not mc._can_bomber_cross_tile(3, 3, 4, 3, GOBomberBase.DIR_RIGHT, 0), "BombProof01 blocks exit RIGHT", failures)
	_check(mc._can_bomber_cross_tile(3, 3, 3, 4, GOBomberBase.DIR_DOWN, 0), "BombProof01 allows exit DOWN", failures)

	# Closed top/side entry into BombProof01 must also be blocked.
	_check(not mc._can_bomber_cross_tile(3, 2, 3, 3, GOBomberBase.DIR_DOWN, 0), "BombProof01 blocks entry from TOP", failures)
	_check(not mc._can_bomber_cross_tile(2, 3, 3, 3, GOBomberBase.DIR_RIGHT, 0), "BombProof01 blocks entry from LEFT", failures)

	# Bomb above BombProof01 at (3, 2) with power 3 must NOT pierce through top wall into (3, 3) or (3, 4).
	p1.set_pos(TileGrid.grid_to_pixel_anchor(3, 2).x, TileGrid.grid_to_pixel_anchor(3, 2).y)
	mc.bomber_stats[0]["bomb_power"] = 3
	_check(mc.try_place_bomb(0), "Bomb placed above BombProof01", failures)
	mc.bombs[0].detonation_pending = true
	mc._step_bombs()
	_check(mc._has_blast_at_cell(3, 2), "Blast hits origin cell (3,2)", failures)
	_check(not mc._has_blast_at_cell(3, 3), "BombProof01 closed top wall blocks blast from entering", failures)
	_check(not mc._has_blast_at_cell(3, 4), "BombProof01 stops blast ray from reaching behind bunker", failures)


func _test_pin_ground_and_pin_pillar(failures: Array[String]) -> void:
	var ctx: AppContext = _setup_ctx_with_xml()
	var grid: Array = _make_empty_grid(7, 7)
	grid[2][2]["ground"] = 2 # PinGround01 at (2, 2)
	grid[2][2]["object"] = 20 # Covered initially by BoxGray!
	grid[1][4]["object"] = 11 # PinPillar02 at (4, 1) -> pin=[0,1,0,0] -> DOWN (4, 2)
	var map_data: Dictionary = {
		"cols": 7,
		"rows": 7,
		"spawns": [[2, 2], [4, 2]],
		"grid": grid,
	}
	# Use custom spawns avoiding auto-destroying box at (2,2) by placing P1 at (1,2) first.
	map_data["spawns"] = [[1, 2], [4, 2]]
	var mc: MatchController = MatchController.new(ctx)
	mc.load_map(map_data, _base_id_to_name(), "SpikeTest", 1, 12)

	var pg: Dictionary = mc.get_spike_visual_info(2, 2, "pin_ground")
	var pp: Dictionary = mc.get_spike_visual_info(4, 1, "pin_pillar")
	_check(not pg.is_empty() and not pp.is_empty(), "Registered PinGround01 and PinPillar02 hazards", failures)
	_check(mc.get_spike_hazard_cells(pg).is_empty(), "Covered PinGround01 exposes no hazard cells while box sits on it", failures)
	_check(mc.get_spike_hazard_cells(pp) == [Vector2i(4, 2)], "PinPillar02 targets only neighbor DOWN (4,2)", failures)

	# Destroy box covering PinGround01 and fast-forward to active spike frames.
	mc.tile_grid.destroy_box(2, 2)
	_check(mc.get_spike_hazard_cells(pg) == [Vector2i(2, 2)], "Uncovered PinGround01 targets (2,2)", failures)

	var p1: GOBomber = mc.bombers[0]
	var bot: GOBomber = mc.bombers[1]
	p1.set_pos(TileGrid.grid_to_pixel_anchor(2, 2).x, TileGrid.grid_to_pixel_anchor(2, 2).y)
	p1.action_state_ticks = 0
	p1.invuln_timer = 0
	bot.invuln_timer = 0
	bot.action_state_ticks = 0

	# Step 49 ticks -> PinPillar02 activates at tick 33, PinGround01 hits tick 50 next!
	pg["cycle_tick"] = 48
	pp["cycle_tick"] = 31
	mc.step_tick()
	_check(not p1.is_trapped and not bot.is_trapped, "Spikes remain retracted before threshold tick", failures)

	mc.step_tick()
	_check(mc.is_spike_hazard_active(pg), "PinGround01 becomes active at tick 50", failures)
	_check(mc.is_spike_hazard_active(pp), "PinPillar02 becomes active at tick 33", failures)
	_check(not p1.is_trapped and not p1.is_dead, "Active PinGround01 does not trap standing P1", failures)
	_check(not bot.is_trapped and not bot.is_dead, "Active PinPillar02 does not trap standing bot in neighbor (4,2)", failures)

	# A trapped bomber in a water bubble pops immediately on active spike tiles.
	mc._trap_bomber_in_bubble(0)
	mc._trap_bomber_in_bubble(1)
	ctx.drain_sounds()
	pg["cycle_tick"] = 50
	pp["cycle_tick"] = 33
	mc._step_spike_hazards()
	_check(p1.is_dead and bot.is_dead, "Active PinGround01 and PinPillar02 pop trapped bombers", failures)
	_check(ctx.drain_sounds().has(137), "Spike popping trapped bubble emits Wave/Itm_SJNeedle1 sound 137", failures)


func _test_hole_chain_explosion(failures: Array[String]) -> void:
	var ctx: AppContext = _setup_ctx_with_xml()
	var grid: Array = _make_empty_grid(7, 7)
	grid[1][2]["ground"] = 3 # Hole00 at (2, 1)
	grid[5][5]["ground"] = 3 # Paired Hole00 at (5, 5)
	grid[5][4]["object"] = 20 # BoxGray adjacent to paired hole (4, 5)
	var map_data: Dictionary = {
		"cols": 7,
		"rows": 7,
		"spawns": [[1, 1], [1, 5]],
		"grid": grid,
	}
	var mc: MatchController = MatchController.new(ctx)
	mc.load_map(map_data, _base_id_to_name(), "HoleTest", 1, 13)
	_check(mc.hole_cells.size() == 2, "Detected both Hole00 ground cells", failures)

	var p1: GOBomber = mc.bombers[0]
	p1.action_state_ticks = 0
	mc.bomber_stats[0]["bomb_power"] = 2
	_check(mc.try_place_bomb(0), "Placed bomb next to Hole00", failures)
	mc.bombs[0].detonation_pending = true
	mc._step_bombs()

	_check(mc._has_blast_at_cell(2, 1), "Primary bomb blast reaches Hole00 at (2,1)", failures)
	_check(mc._has_blast_at_cell(5, 5), "Hole00 chains water blast to paired Hole00 at (5,5)", failures)
	_check(mc._has_blast_at_cell(5, 4), "Chained Hole00 radiates 1-tile blast to adjacent open cell (5,4)", failures)
	_check(not mc._has_blast_at_cell(4, 5), "Destroyed BoxGray cell (4,5) does not spawn GOFlame on top of box", failures)
	_check(not mc.tile_grid.is_box_blocked(4, 5), "Chained Hole00 blast destroys adjacent BoxGray", failures)


func _test_ice_conveyor_teleport_and_dynamic_map(failures: Array[String]) -> void:
	var ctx: AppContext = _setup_ctx_with_xml()
	var grid: Array = _make_empty_grid(9, 7)
	# Ice runway along row 2: cols 2, 3, 4; static wall at col 5
	for c in [2, 3, 4]:
		grid[2][c]["ground"] = 4 # Ice00
	grid[2][5]["object"] = 10 # Static wall
	# Conveyor right at (2, 4)
	grid[4][2]["object"] = 35 # Pass_Right
	var map_data: Dictionary = {
		"cols": 9,
		"rows": 7,
		"spawns": [[2, 2], [7, 5]],
		"grid": grid,
		"teleports": [
			{"from": [1, 5], "to": [6, 5], "bidirectional": true},
		],
	}
	var mc: MatchController = MatchController.new(ctx)
	mc.load_map(map_data, _base_id_to_name(), "FloorSpecialTest", 1, 14)

	# 1. Ice floor sliding
	var p1: GOBomber = mc.bombers[0]
	p1.action_state_ticks = 0
	mc.bomber_stats[0]["ice_last_dir"] = GOBomberBase.DIR_RIGHT
	var x_before_ice: int = p1.pos_x
	mc._prepare_special_floor_movement(0)
	_check(p1.is_ice_sliding and p1.pos_x > x_before_ice, "Idle bomber on Ice00 slides automatically in last direction", failures)
	mc._update_bomber_visual_state(p1)
	_check(p1.state == GOBomber.STATE_SLIDE_BASE + GOBomberBase.DIR_RIGHT, "Ice sliding sets STATE_SLIDE_BASE pose", failures)

	# 2. Conveyor Pass_Right
	p1.set_pos(TileGrid.grid_to_pixel_anchor(2, 4).x, TileGrid.grid_to_pixel_anchor(2, 4).y)
	p1.move_input_dir = -1
	var x_before_conv: int = p1.pos_x
	mc._prepare_special_floor_movement(0)
	_check(p1.pos_x == x_before_conv + 2, "Pass_Right conveyor pushes bomber +2 px east", failures)

	# 3. Teleport link with cooldown guard
	p1.set_pos(TileGrid.grid_to_pixel_anchor(1, 5).x, TileGrid.grid_to_pixel_anchor(1, 5).y)
	mc._check_teleport_for_bomber(0)
	_check(p1.get_grid_cell() == Vector2i(6, 5), "Teleport warps bomber from (1,5) to (6,5)", failures)
	_check(int(mc.bomber_stats[0]["teleport_cooldown"]) > 0, "Teleport applies cooldown to prevent ping-pong loop", failures)
	mc._check_teleport_for_bomber(0)
	_check(p1.get_grid_cell() == Vector2i(6, 5), "Cooldown prevents instant teleport bounce-back", failures)

	# 4. DynamicMapMan integration when enabled
	var act := MapActionWait.new(1)
	act.wait_duration_ms = 60
	ctx.dynamic_map_man.add_action(act)
	ctx.dynamic_map_man.running = true
	mc.step_tick()
	_check(ctx.dynamic_map_man.elapsed_ms > 0 and act.elapsed_ms > 0, "MatchController.step_tick advances DynamicMapMan", failures)


func _test_box_lifecycle_passable_layering_and_tile_animations(failures: Array[String]) -> void:
	var ctx: AppContext = _setup_ctx_with_xml()
	var id_to_name: Dictionary = _base_id_to_name()
	id_to_name[5] = "Tile00_Ground/WaterAnim00"
	id_to_name[12] = "Tile00_Static/TorchAnim00"
	id_to_name[21] = "Tile00_Box/ToughBox"
	ctx.tile_info_by_name[id_to_name[5]] = {
		"tile_type": MapEnums.ETileType.TILE_GROUND,
		"states": [{"frames": [{"delay": 2}, {"delay": 2}]}],
	}
	ctx.tile_info_by_name[id_to_name[12]] = {
		"tile_type": MapEnums.ETileType.TILE_STATIC,
		"states": [{"frames": [{"delay": 2}, {"delay": 2}]}],
	}
	ctx.tile_info_by_name[id_to_name[21]] = {
		"tile_type": MapEnums.ETileType.TILE_BOX,
		"hp": 2,
		"states": [
			{"frames": [{"delay": 2}, {"delay": 2}]}, # state 0: break (4 ticks)
			{"frames": [{"delay": 1}]}, # state 1: intact
			{"frames": [{"delay": 1}]}, # state 2: hit1
			{"frames": [{"delay": 1}]}, # state 3: damaged
			{"frames": [{"delay": 1}]}, # state 4: hit2
		],
	}

	var grid: Array = _make_empty_grid(9, 7)
	grid[1][2]["ground"] = 5 # Animated ground
	grid[1][4]["object"] = 12 # Animated static
	grid[2][2]["object"] = 21 # Multi-hit fixed box (hp=2)
	grid[4][2]["object"] = 35 # Flat floor passable: Pass_Right
	grid[4][4]["object"] = 30 # Opaque cover passable: Herb00
	grid[3][3]["object"] = 20 # Movable box at (3,3)
	grid[3][3]["movable"] = true
	var map_data: Dictionary = {
		"cols": 9,
		"rows": 7,
		"spawns": [[1, 1], [7, 5]],
		"grid": grid,
		"decorators": [
			{
				"template": "Tile00_Deco/Sparkle",
				"col": 5,
				"row": 5,
				"states": [{"frames": [{"delay": 2}, {"delay": 2}]}],
			},
		],
		"item_drop_rate": 0,
	}
	var mc: MatchController = MatchController.new(ctx)
	mc.load_map(map_data, id_to_name, "TileStep2Test", 1, 55)

	# 1. Fixed box initialized in state 1 with damage_count=2
	var fb: GOTileBoxFixed = mc.fixed_boxes.get(Vector2i(2, 2), null) as GOTileBoxFixed
	_check(fb != null and fb.state == 1 and fb.damage_count == 2, "GOTileBoxFixed spawns intact in state 1 with hp=2", failures)

	# 2. Verify GameStageView passable layering (flat z=-50, opaque cover row-sorted at r*40+39 in _entity_layer) & _box_views
	var gsv := GameStageView.new()
	gsv._ready()
	gsv.bind_match(mc, null)
	var flat_node: Node2D = gsv._object_sprites.get(Vector2i(2, 4), null) as Node2D
	var cover_node: Node2D = gsv._object_sprites.get(Vector2i(4, 4), null) as Node2D
	_check(flat_node != null and flat_node.get_parent() == gsv._entity_layer and flat_node.z_index == -50, "Flat floor GOTilePassable renders below entities at z_index=-50", failures)
	_check(cover_node != null and cover_node.get_parent() == gsv._entity_layer and cover_node.z_index == 4 * 40 + 39, "Opaque cover GOTilePassable row-sorts in _entity_layer at r*40+39", failures)
	_check(not gsv._object_sprites.has(Vector2i(2, 2)) and gsv._box_views.has(fb.get_instance_id()), "GameStageView tracks boxes in _box_views instead of _object_sprites", failures)

	# 3. Animated ground, static, and decorator tiles step cleanly across ticks
	var gt: GOTileGround = mc.ground_tiles.get(Vector2i(2, 1), null) as GOTileGround
	var st_tile: GOTileStatic = mc.static_tiles.get(Vector2i(4, 1), null) as GOTileStatic
	var dt: GOTileDecorator = mc.decorator_tiles[0] if not mc.decorator_tiles.is_empty() else null
	_check(gt != null and gt.anim_index == 0, "GOTileGround starts at frame 0", failures)
	_check(st_tile != null and st_tile.anim_index == 0, "GOTileStatic starts at frame 0", failures)
	_check(dt != null and dt.anim_index == 0, "GOTileDecorator starts at frame 0", failures)
	mc.step_tick()
	mc.step_tick()
	gsv.sync_from_sim(0)
	_check(gt.anim_index == 1 and st_tile.anim_index == 1 and dt.anim_index == 1, "Animated ground, static, and decorator tiles advance frames on sim ticks", failures)

	# 4. First bomb hit on 2-HP fixed box decrements damage_count to 1, sets break_timer=14, keeps box intact
	mc.bombers[0].clamp_pos_and_set_bound(TileGrid.grid_to_pixel_anchor(2, 1).x, TileGrid.grid_to_pixel_anchor(2, 1).y, mc.tile_grid.rows)
	mc.bombers[0].action_state_ticks = 0
	mc.bombers[0].invuln_timer = 10
	_check(mc.try_place_bomb(0), "Placed bomb above multi-hit box", failures)
	mc.bombs[0].detonation_pending = true
	mc._step_bombs()
	_check(fb.damage_count == 1 and fb.break_timer == 14 and mc.tile_grid.is_box_blocked(2, 2), "First hit on 2-HP box sets break_timer=14 and preserves TILE_BOX", failures)
	_check(not mc._has_blast_at_cell(2, 2) and mc.flames.all(func(fl: GOFlame) -> bool: return fl.grid_col != 2 or fl.grid_row != 2), "Blast stops at hit box without spawning GOFlame on top of box cell", failures)

	# Second bomb hit breaks the box, clears TileGrid, transitions fb to state=0 break animation while still valid
	mc.bombers[0].invuln_timer = 10
	_check(mc.try_place_bomb(0), "Placed second bomb above multi-hit box", failures)
	mc.bombs[0].detonation_pending = true
	mc._step_bombs()
	gsv.sync_from_sim(0)
	_check(fb.broken and not mc.tile_grid.is_box_blocked(2, 2) and fb.state == 0 and fb.is_valid, "Second hit clears TileGrid and starts GOTileBoxFixed state 0 break anim", failures)
	var fb_view: GameObjectView = gsv._box_views.get(fb.get_instance_id(), null) as GameObjectView
	_check(fb_view != null and fb_view.visible, "GameObjectView stays visible during state 0 break animation", failures)
	for _bt in range(4):
		mc.step_tick()
	gsv.sync_from_sim(0)
	_check(not fb.is_valid and not gsv._box_views.has(fb.get_instance_id()), "GOTileBoxFixed invalidates and GameObjectView frees after state 0 break anim ends", failures)

	# 5. GOTileMoveAbleBox passable occlusion (sub_5C0C2E)
	var mb: GOTileMoveAbleBox = mc.movable_boxes.get(Vector2i(3, 3), null) as GOTileMoveAbleBox
	_check(mb != null and not mb.is_occluded_by_passable(), "Movable box on ground tile is not occluded", failures)
	mb.target_col = 4
	mb.target_row = 4 # Herb00 passable tile cell
	gsv.sync_from_sim(0)
	var mb_view: GameObjectView = gsv._box_views.get(mb.get_instance_id(), null) as GameObjectView
	_check(mb.is_occluded_by_passable() and mb_view != null and not mb_view.visible, "Movable box under valid passable tile is occluded per sub_5C0C2E", failures)
	gsv.free()


func _test_camp_tile16_special_tiles(failures: Array[String]) -> void:
	var ctx: AppContext = _setup_ctx_with_xml()
	var wave_63: String = ctx.sound_man.get_wave_path(63)
	var wave_137: String = ctx.sound_man.get_wave_path(137)
	_check(wave_63 == "Wave/Obj_Herb", "Wave 63 maps to Wave/Obj_Herb", failures)
	_check(wave_137 == "Wave/Itm_SJNeedle1", "Wave 137 maps to Wave/Itm_SJNeedle1", failures)

	var grid: Array = _make_empty_grid(9, 7, 6)
	for r in range(7):
		for c in range(9):
			grid[r][c]["ground"] = 6 + ((r + c) % 4) # Tile16_Ground/Army01..04
	grid[1][1]["object"] = 36 # Herb01 (dw6=0, blast_pass_mask=[0,0,0,0])
	grid[1][3]["object"] = 31 # ArmyTent01
	grid[2][7]["object"] = 32 # BombProof01
	grid[3][3]["object"] = 33 # Line01
	grid[5][7]["object"] = 34 # PinTile01
	grid[5][1]["ground"] = 2 # PinGround01
	grid[4][5]["object"] = 13 # PinPillar01 -> targets neighbors
	grid[5][3]["object"] = 22 # StrongBox01 (5 HP, movable)
	grid[1][5]["object"] = 23 # PinBlock01 (255 HP, indestructible)

	var map_data: Dictionary = {
		"cols": 9,
		"rows": 7,
		"spawns": [[1, 2], [7, 1]],
		"grid": grid,
	}
	var mc: MatchController = MatchController.new(ctx)
	mc.load_map(map_data, _base_id_to_name(), "CampTile16", 1, 77)
	var p1: GOBomber = mc.bombers[0]
	var bot: GOBomber = mc.bombers[1]
	p1.action_state_ticks = 0
	bot.action_state_ticks = 0
	mc.bomber_stats[0]["bomb_power"] = 3

	# 1. Herb01: dw6=0 hides layers when outside, emits SFX 63 on step, allows blast in all 4 dirs despite blast_pass_mask=[0,0,0,0], and is destroyed by blast (ca_part1.c:665774/665965)
	ctx.drain_sounds()
	var herb_pt: GOTilePassable = mc.passable_tiles.get(Vector2i(1, 1), null) as GOTilePassable
	_check(herb_pt != null and not herb_pt.blast_gate, "Camp Herb01 decodes dw6=0 (blast_gate=false)", failures)
	p1.set_pos(TileGrid.grid_to_pixel_anchor(2, 3).x, TileGrid.grid_to_pixel_anchor(2, 3).y)
	_check(mc.is_flame_hidden_at(1, 1) and mc.is_bomb_hidden_at(1, 1) and mc.is_item_hidden_at(1, 1) and mc.is_cell_hidden_from_local_viewer(1, 1), "Herb01 hides flame/bomb/item/bomber when viewer is outside", failures)
	mc.bombers[0].set_pos(TileGrid.grid_to_pixel_anchor(0, 1).x + 36, TileGrid.grid_to_pixel_anchor(0, 1).y)
	p1.prev_cell_x = 0
	p1.prev_cell_y = 1
	p1.move_in_direction(GOBomberBase.DIR_RIGHT, 6)
	mc.step_tick()
	_check(ctx.drain_sounds().has(63), "Stepping into Camp Herb01 emits SFX 63", failures)
	p1.set_pos(TileGrid.grid_to_pixel_anchor(1, 1).x, TileGrid.grid_to_pixel_anchor(1, 1).y)
	mc.try_place_bomb(0)
	mc.bombs[0].detonation_pending = true
	p1.invuln_timer = 10
	mc._step_bombs()
	_check(mc._has_blast_at_cell(0, 1) and mc._has_blast_at_cell(2, 1) and mc._has_blast_at_cell(1, 0) and mc._has_blast_at_cell(1, 2), "Herb01 dw6=0 lets flames pass in all 4 directions", failures)
	_check(not mc.passable_tiles.has(Vector2i(1, 1)) and mc.tile_grid.get_tile_type(1, 1) == MapEnums.ETileType.TILE_GROUND, "Herb01 dw6=0 is destroyed by bomb blast", failures)
	mc.flames.clear()

	# 2. ArmyTent01: blocks LEFT/RIGHT walk & blast, allows UP/DOWN
	_check(not mc._can_bomber_cross_tile(2, 1, 3, 1, GOBomberBase.DIR_RIGHT, 0), "ArmyTent01 blocks LEFT/RIGHT walk", failures)
	_check(mc._can_bomber_cross_tile(3, 0, 3, 1, GOBomberBase.DIR_DOWN, 0), "ArmyTent01 allows TOP/DOWN walk", failures)
	p1.set_pos(TileGrid.grid_to_pixel_anchor(2, 1).x, TileGrid.grid_to_pixel_anchor(2, 1).y)
	p1.invuln_timer = 10
	mc.try_place_bomb(0)
	mc.bombs[0].detonation_pending = true
	mc._step_bombs()
	_check(not mc._has_blast_at_cell(3, 1), "ArmyTent01 blocks horizontal flame entry", failures)
	mc.flames.clear()

	# 3. Line01 (Police Line): allows LEFT/RIGHT crossing when cell beyond is walkable, blocks UP/DOWN and bomb placement
	p1.set_pos(TileGrid.grid_to_pixel_anchor(2, 3).x, TileGrid.grid_to_pixel_anchor(2, 3).y)
	_check(mc._can_bomber_cross_tile(2, 3, 3, 3, GOBomberBase.DIR_RIGHT, 0), "Line01 allows crossing RIGHT when (4,3) is open", failures)
	_check(not mc._can_bomber_cross_tile(3, 2, 3, 3, GOBomberBase.DIR_DOWN, 0), "Line01 blocks crossing DOWN", failures)
	for _step_i in range(18):
		p1.move_in_direction(GOBomberBase.DIR_RIGHT, 5)
	_check(p1.get_grid_cell() == Vector2i(4, 3), "Bomber walks cleanly across Line01 from (2,3) to (4,3)", failures)
	# Placing a bomb on Line01 is disallowed
	p1.set_pos(TileGrid.grid_to_pixel_anchor(3, 3).x, TileGrid.grid_to_pixel_anchor(3, 3).y)
	_check(not mc.try_place_bomb(0), "Cannot place bomb on Line01 (pass_in=[0,0,0,0])", failures)
	# Per-layer TileInfo+16..19 visibility on Line01 vs ArmyTent01/Herb01 (viewer outside at (2,3))
	p1.set_pos(TileGrid.grid_to_pixel_anchor(2, 3).x, TileGrid.grid_to_pixel_anchor(2, 3).y)
	_check(not mc.is_flame_hidden_at(3, 3) and mc.is_bomb_hidden_at(3, 3) and mc.is_item_hidden_at(3, 3) and not mc.is_cell_hidden_from_local_viewer(3, 3), "Line01 uses TileInfo+16..19 per-layer visibility independently", failures)
	_check(mc.is_flame_hidden_at(3, 1) and mc.is_bomb_hidden_at(3, 1) and mc.is_item_hidden_at(3, 1) and mc.is_cell_hidden_from_local_viewer(3, 1), "ArmyTent01 hides flame/bomb/item/bomber when viewer is outside", failures)
	# Kicked bomb cannot enter Line01 (sub_58F9A6 requires pass_in && pass_out)
	var kick_probe := GOBomb.new()
	kick_probe.grid_col = 2
	kick_probe.grid_row = 3
	kick_probe.kick_dir = GOBomberBase.DIR_RIGHT
	kick_probe.slide_state = GOBomb.SLIDE_KICK
	_check(mc._is_cell_blocked_for_sliding_bomb(3, 3, kick_probe), "Kicked bomb is blocked from entering Line01 (pass_in=[0,0,0,0])", failures)
	# Blocking (4,3) beyond Line01 prevents crossing from (2,3) into (3,3)
	mc.tile_grid.set_cell(4, 3, MapEnums.ETileType.TILE_STATIC, 10, 6, false, "Tile00_Static/HouseBlue", "Tile16_Ground/Army01")
	_check(not mc._can_bomber_cross_tile(2, 3, 3, 3, GOBomberBase.DIR_RIGHT, 0), "Line01 blocks crossing RIGHT when cell beyond is static-blocked", failures)

	# 4. BombProof01 at (7,2): only bottom opening allows entry & flames
	_check(mc._can_bomber_cross_tile(7, 3, 7, 2, GOBomberBase.DIR_UP, 0), "BombProof01 allows entry UP from bottom", failures)
	_check(not mc._can_bomber_cross_tile(7, 1, 7, 2, GOBomberBase.DIR_DOWN, 0), "BombProof01 blocks entry DOWN from top", failures)

	# 5. PinTile01 ignores standing bomber, pops trapped bubble & emits SFX 137; PinGround01 pops stationary bomb on activation
	ctx.drain_sounds()
	bot.invuln_timer = 0
	bot.move_input_dir = -1
	# Place bot at (6, 5) with right hitbox edge extending into PinTile01 at (7, 5)
	bot.set_pos(6 * TileGrid.TILE_SIZE + 12, 5 * TileGrid.TILE_SIZE + 39)
	_check(bot.get_grid_cell() == Vector2i(6, 5), "Bot center cell is still (6,5)", failures)
	p1.set_pos(TileGrid.grid_to_pixel_anchor(1, 5).x, TileGrid.grid_to_pixel_anchor(1, 5).y)
	p1.invuln_timer = 10
	mc.bomber_stats[0]["bomb_power"] = 1
	_check(mc.try_place_bomb(0), "Placed bomb on retracted PinGround01 at (1,5)", failures)
	var pg: Dictionary = mc.get_spike_visual_info(1, 5, "pin_ground")
	pg["cycle_tick"] = 49
	mc.step_tick()
	_check(not bot.is_trapped and not bot.is_dead, "Partial hitbox overlap with PinTile01 does not trap standing bomber", failures)
	_check(mc._has_blast_at_cell(1, 5) and mc.bombs.is_empty(), "Active PinGround01 detonates stationary bomb on spike cell", failures)
	mc._trap_bomber_in_bubble(1)
	ctx.drain_sounds()
	mc._step_spike_hazards()
	_check(bot.is_dead, "Partial hitbox overlap with PinTile01 pops trapped bomber", failures)
	_check(ctx.drain_sounds().has(137), "Spike trap emits Wave/Itm_SJNeedle1 sound 137", failures)
	var pp1: Dictionary = mc.get_spike_visual_info(5, 4, "pin_pillar")
	_check(not pp1.is_empty() and mc.get_spike_hazard_cells(pp1).size() == 4, "PinPillar01 targets all 4 adjacent open cells", failures)

	# 6. StrongBox01 requires 5 hits to break and PinBlock01 (damage_count=255) is indestructible
	var strong_box: GOTileMoveAbleBox = mc.movable_boxes.get(Vector2i(3, 5), null) as GOTileMoveAbleBox
	_check(strong_box != null and strong_box.damage_count == 5, "StrongBox01 spawns with damage_count=5", failures)
	for hit_i in range(4):
		_check(not mc._hit_box_at_cell(3, 5), "StrongBox01 survives hit %d/5" % (hit_i + 1), failures)
		_check(mc.tile_grid.is_box_blocked(3, 5), "StrongBox01 remains blocked after hit %d/5" % (hit_i + 1), failures)
	_check(mc._hit_box_at_cell(3, 5) and not mc.tile_grid.is_box_blocked(3, 5), "StrongBox01 breaks on 5th hit", failures)

	var pin_block: GOTileBoxFixed = mc.fixed_boxes.get(Vector2i(5, 1), null) as GOTileBoxFixed
	_check(pin_block != null and pin_block.damage_count == 255 and pin_block.is_max_damage(), "PinBlock01 spawns with damage_count=255 (indestructible)", failures)
	_check(not mc._hit_box_at_cell(5, 1) and mc.tile_grid.is_box_blocked(5, 1) and pin_block.damage_count == 255, "PinBlock01 does not break or lose HP when hit", failures)


func _test_tile_collision_events(failures: Array[String]) -> void:
	var ctx: AppContext = _setup_ctx_with_xml()
	var id_to_name: Dictionary = _base_id_to_name()
	id_to_name[14] = "Tile00_Static/ReactiveTree00"
	ctx.tile_info_by_name[id_to_name[14]] = {
		"tile_type": MapEnums.ETileType.TILE_STATIC,
		"states": [
			{"frames": [{"delay": 2}]}, # state 0: idle
			{"frames": [{"delay": 2}]}, # state 1: variant
			{"frames": [{"delay": 2}, {"delay": 2}]}, # state 2: periodic idle
			{"frames": [{"delay": 3}, {"delay": 3}]}, # state 3: reactive proximity/blast
		],
	}

	var grid: Array = _make_empty_grid(9, 7)
	grid[2][2]["object"] = 36 # Herb01 at (2, 2)
	grid[2][4]["object"] = 31 # ArmyTent01 at (4, 2) (left/right closed)
	grid[5][5]["object"] = 14 # ReactiveTree00 at (5, 5) (4 states -> GOTileStaticReactive)
	var map_data: Dictionary = {
		"cols": 9,
		"rows": 7,
		"spawns": [[1, 2]],
		"grid": grid,
		"item_drop_rate": 0,
	}
	var mc: MatchController = MatchController.new(ctx)
	mc.load_map(map_data, id_to_name, "TileCollisionEventsTest", 0, 99)
	var p1: GOBomber = mc.bombers[0]
	p1.action_state_ticks = 0

	# (a) Kicked bomb sliding through Herb01 shakes it (state == 1) and emits SFX 63,
	#     and is blocked by the closed side of ArmyTent01 at (4, 2).
	var herb: GOTilePassable = mc.passable_tiles.get(Vector2i(2, 2), null) as GOTilePassable
	_check(herb != null and herb.state == 0, "Herb01 starts idle in state 0", failures)
	p1.set_pos(TileGrid.grid_to_pixel_anchor(1, 2).x, TileGrid.grid_to_pixel_anchor(1, 2).y)
	_check(mc.try_place_bomb(0), "Placed bomb left of Herb01 for kick test", failures)
	p1.set_pos(TileGrid.grid_to_pixel_anchor(1, 4).x, TileGrid.grid_to_pixel_anchor(1, 4).y)
	var kicked_bomb: GOBomb = mc.bombs[0]
	ctx.drain_sounds()
	kicked_bomb.start_kick_slide(GOBomberBase.DIR_RIGHT)
	mc._step_bombs()
	_check(kicked_bomb.grid_col == 2 and kicked_bomb.grid_row == 2, "Kicked bomb slides into Herb01 cell (2,2)", failures)
	_check(herb.state == 2, "Kicked bomb sliding horizontally through Herb01 shakes it (state == 2)", failures)
	_check(ctx.drain_sounds().has(63), "Kicked bomb sliding into Herb01 emits SFX 63", failures)
	for _slide_tick in range(12):
		if not mc.bomb_fuses.is_empty():
			mc.bomb_fuses[0] = 90
		mc._step_bombs()
	_check(
		kicked_bomb.grid_col == 3 and kicked_bomb.grid_row == 2 and kicked_bomb.slide_state == GOBomb.SLIDE_LANDED and kicked_bomb.slide_blocked,
		"Kicked bomb is blocked by closed left side of ArmyTent01 at (4,2) and stops at (3,2)",
		failures
	)
	mc.bombs.clear()
	mc.bomb_fuses.clear()

	# (b) Vertical bomb flame sweeping through ArmyTent01 (dw6=1) keeps it intact and shakes it (state == 1);
	#     bomb flame hitting Herb01 (dw6=0) destroys it per ca_part1.c:665774/665965.
	var tent: GOTilePassable = mc.passable_tiles.get(Vector2i(4, 2), null) as GOTilePassable
	_check(tent != null and tent.blast_gate, "ArmyTent01 decodes dw6=1 (blast_gate=true)", failures)
	tent.set_state_and_reset(0)
	mc.bomber_stats[0]["bomb_power"] = 2
	p1.set_pos(TileGrid.grid_to_pixel_anchor(4, 3).x, TileGrid.grid_to_pixel_anchor(4, 3).y)
	p1.invuln_timer = 10
	_check(mc.try_place_bomb(0), "Placed bomb below ArmyTent01 for vertical flame shake test", failures)
	mc.bombs[0].detonation_pending = true
	mc._step_bombs()
	_check(mc._has_blast_at_cell(4, 2) and mc.passable_tiles.has(Vector2i(4, 2)) and tent.state == 1, "Vertical bomb flame shakes indestructible ArmyTent01 (state == 1)", failures)

	mc.blasts.clear()
	mc.flames.clear()
	p1.set_pos(TileGrid.grid_to_pixel_anchor(2, 3).x, TileGrid.grid_to_pixel_anchor(2, 3).y)
	p1.invuln_timer = 10
	_check(mc.try_place_bomb(0), "Placed bomb below Herb01 for destruction test", failures)
	mc.bombs[0].detonation_pending = true
	mc._step_bombs()
	_check(mc._has_blast_at_cell(2, 2) and not mc.passable_tiles.has(Vector2i(2, 2)) and not herb.is_valid, "Bomb flame destroys Herb01 (dw6=0)", failures)

	# (c) GOTileStaticReactive enters state 3 on bomber proximity and on bomb blast.
	var reactive_st: GOTileStaticReactive = mc.static_tiles.get(Vector2i(5, 5), null) as GOTileStaticReactive
	_check(reactive_st != null and reactive_st.state == 0, "4-state TILE_STATIC instantiates as GOTileStaticReactive in state 0", failures)
	mc._step_box_and_tile_objects()
	_check(reactive_st != null and reactive_st.state == 0, "GOTileStaticReactive stays idle when bomber is far", failures)
	p1.set_pos(TileGrid.grid_to_pixel_anchor(4, 5).x, TileGrid.grid_to_pixel_anchor(4, 5).y)
	mc._step_box_and_tile_objects()
	_check(reactive_st != null and reactive_st.state == 3, "GOTileStaticReactive enters state 3 on bomber proximity", failures)

	reactive_st.set_state_and_reset(0)
	mc.blasts.clear()
	mc.flames.clear()
	p1.invuln_timer = 10
	_check(mc.try_place_bomb(0), "Placed bomb adjacent to GOTileStaticReactive", failures)
	mc.bombs[0].detonation_pending = true
	mc._step_bombs()
	_check(reactive_st.state == 3, "GOTileStaticReactive enters state 3 when hit by bomb blast", failures)


func _test_ground_blocked_object_prop_collision(failures: Array[String]) -> void:
	var ctx: AppContext = AppContext.new()
	# Backslash path and trailing whitespace in XML should normalize and match forward-slash lookup.
	var prop_xml: String = "<TileInfo>" \
		+ '<Tile Name="Tile00_Ground/Grass00" Data="0000000001000000010000000000000000000000ffffffff0000000000000000000000000000000000cc00000000000000000000" />' \
		+ '<Tile Name="Tile00_Box/BoxGray" Data="02000000000000000100000000000000000000000000000000000000000000000000000000000000000000000000000000000000" />' \
		+ '<Tile Name="Tile14_Ground\\FlagPole01 " Data="0000000001000000010000000000000000000000000000000100000000000000000000000000000000cc00000000000000000000" />' \
		+ "</TileInfo>"
	ctx.load_tile_info_xml(prop_xml)
	var id_to_name: Dictionary = _base_id_to_name()
	id_to_name[50] = "Tile14_Ground/FlagPole01"
	var norm_info: Dictionary = ctx.tile_info_by_name.get("Tile14_Ground/FlagPole01", {})
	_check(bool(norm_info.get("ground_blocked", false)), "Backslash/whitespace TileInfo name normalizes and preserves ground_blocked", failures)

	var grid: Array = _make_empty_grid(9, 7)
	grid[2][3]["object"] = 50 # Ground-blocked decorative object at (3,2)
	grid[2][2]["object"] = 20 # Movable box at (2,2), left of blocked prop
	grid[2][2]["movable"] = true
	var map_data: Dictionary = {
		"cols": 9,
		"rows": 7,
		"spawns": [[1, 2], [7, 5]],
		"grid": grid,
		"item_drop_rate": 0,
	}
	var mc: MatchController = MatchController.new(ctx)
	mc.load_map(map_data, id_to_name, "BlockedPropTest", 1, 77)

	# 1. TileGrid flags and MatchController bomb placement
	_check(mc.tile_grid.is_ground_blocked(3, 2) and mc.tile_grid.is_solid_blocked(3, 2), "Blocked prop object sets is_ground_blocked and is_solid_blocked", failures)
	var p1: GOBomber = mc.bombers[0]
	p1.clamp_pos_and_set_bound(TileGrid.grid_to_pixel_anchor(3, 2).x, TileGrid.grid_to_pixel_anchor(3, 2).y, mc.tile_grid.rows)
	p1.action_state_ticks = 0
	_check(not mc.try_place_bomb(0), "Cannot place bomb on ground-blocked object tile", failures)

	# 2. Corner-slide push suppression and actual push box reject blocked destination
	p1.clamp_pos_and_set_bound(TileGrid.grid_to_pixel_anchor(1, 2).x, TileGrid.grid_to_pixel_anchor(1, 2).y, mc.tile_grid.rows)
	p1.move_input_dir = GOBomber.DIR_RIGHT
	_check(not p1._should_suppress_corner_slide_for_push(GOBomber.DIR_RIGHT), "Corner-slide push suppression rejects ground-blocked destination", failures)
	for _pt in range(MatchController.PUSH_BOX_HOLD_TICKS + 1):
		mc._try_kick_or_push_for_bomber(0)
	_check(mc.tile_grid.is_box_blocked(2, 2) and mc.movable_boxes.has(Vector2i(2, 2)), "Movable box remains at (2,2) after blocked push attempt", failures)

	# 3. Bomb blast ray stops before ground-blocked object tile
	mc.bomber_stats[0]["bomb_power"] = 3
	p1.move_input_dir = -1
	p1.clamp_pos_and_set_bound(TileGrid.grid_to_pixel_anchor(3, 4).x, TileGrid.grid_to_pixel_anchor(3, 4).y, mc.tile_grid.rows)
	p1.invuln_timer = 10
	_check(mc.try_place_bomb(0), "Placed bomb below ground-blocked object tile for blast ray test", failures)
	mc.bombs[0].detonation_pending = true
	mc._step_bombs()
	_check(mc._has_blast_at_cell(3, 3), "Blast reaches cell (3,3) adjacent to blocked prop", failures)
	_check(not mc._has_blast_at_cell(3, 2) and not mc._has_blast_at_cell(3, 1), "Blast stops before ground-blocked object tile (3,2) and does not pierce to (3,1)", failures)


func _test_spike_hazards_detonate_all_bomb_states(failures: Array[String]) -> void:
	var ctx: AppContext = _setup_ctx_with_xml()
	var grid: Array = _make_empty_grid(9, 7)
	grid[1][3]["object"] = 34 # PinTile01 at (3,1) - always active
	grid[3][4]["ground"] = 2 # PinGround01 at (4,3) - cyclic
	grid[4][6]["object"] = 11 # PinPillar02 at (6,4) -> pin DOWN (6,5)
	var map_data: Dictionary = {
		"cols": 9,
		"rows": 7,
		"spawns": [[1, 1], [1, 5]],
		"grid": grid,
		"item_drop_rate": 0,
	}
	var mc: MatchController = MatchController.new(ctx)
	mc.load_map(map_data, _base_id_to_name(), "SpikeBombStatesTest", 1, 88)
	var p1: GOBomber = mc.bombers[0]
	p1.invuln_timer = 100
	mc.bomber_stats[0]["bomb_power"] = 1
	mc.bomber_stats[0]["max_bombs"] = 4

	# 1. Stationary bomb placed on always-active PinTile01 detonates on _step_bombs()
	p1.set_pos(TileGrid.grid_to_pixel_anchor(3, 1).x, TileGrid.grid_to_pixel_anchor(3, 1).y)
	p1.action_state_ticks = 0
	_check(mc.try_place_bomb(0), "Placed stationary bomb on PinTile01 at (3,1)", failures)
	mc._step_bombs()
	_check(mc._has_blast_at_cell(3, 1) and mc.bombs.is_empty(), "PinTile01 detonates stationary bomb immediately", failures)
	mc.blasts.clear()
	mc.flames.clear()

	# 2. Kicked bomb (SLIDE_KICK) sliding into PinTile01 detonates right at (3,1)
	p1.set_pos(TileGrid.grid_to_pixel_anchor(1, 1).x, TileGrid.grid_to_pixel_anchor(1, 1).y)
	_check(mc.try_place_bomb(0), "Placed bomb at (1,1) to kick into PinTile01", failures)
	var kicked: GOBomb = mc.bombs[0]
	kicked.start_kick_slide(GOBomberBase.DIR_RIGHT)
	for _t in range(15):
		if mc.bombs.is_empty():
			break
		mc.bomb_fuses[0] = 90
		mc._step_bombs()
	_check(mc.bombs.is_empty() and mc._has_blast_at_cell(3, 1), "Kicked bomb sliding into PinTile01 detonates at (3,1)", failures)
	mc.blasts.clear()
	mc.flames.clear()

	# 3. Flying thrown bomb (SLIDE_THROW_NORMAL) passing over PinTile01 detonates mid-flight at (3,1)
	p1.set_pos(TileGrid.grid_to_pixel_anchor(0, 1).x, TileGrid.grid_to_pixel_anchor(0, 1).y)
	_check(mc.try_place_bomb(0), "Placed bomb at (0,1) to throw over PinTile01", failures)
	var thrown: GOBomb = mc.bombs[0]
	thrown.start_throw(GOBomberBase.DIR_RIGHT, false, 0, 1)
	for _t in range(25):
		if mc.bombs.is_empty():
			break
		mc.bomb_fuses[0] = 90
		mc._step_bombs()
	_check(mc.bombs.is_empty() and mc._has_blast_at_cell(3, 1), "Flying thrown bomb over PinTile01 detonates at (3,1)", failures)
	mc.blasts.clear()
	mc.flames.clear()

	# 4. Retracted PinGround01 does NOT detonate kicked bomb; active PinGround01 DOES detonate kicked bomb
	var pg: Dictionary = mc.get_spike_visual_info(4, 3, "pin_ground")
	pg["cycle_tick"] = 0
	p1.set_pos(TileGrid.grid_to_pixel_anchor(3, 3).x, TileGrid.grid_to_pixel_anchor(3, 3).y)
	_check(mc.try_place_bomb(0), "Placed bomb at (3,3) to kick over retracted PinGround01", failures)
	var pg_bomb_safe: GOBomb = mc.bombs[0]
	pg_bomb_safe.start_kick_slide(GOBomberBase.DIR_RIGHT)
	for _t in range(10):
		mc.bomb_fuses[0] = 90
		mc._step_bombs()
	_check(not mc.bombs.is_empty(), "Retracted PinGround01 does not detonate kicked bomb", failures)
	mc.bombs.clear()
	mc.bomb_fuses.clear()

	pg["cycle_tick"] = 50
	_check(mc.try_place_bomb(0), "Placed bomb at (3,3) to kick into active PinGround01", failures)
	var pg_bomb_hit: GOBomb = mc.bombs[0]
	pg_bomb_hit.start_kick_slide(GOBomberBase.DIR_RIGHT)
	for _t in range(10):
		if mc.bombs.is_empty():
			break
		mc.bomb_fuses[0] = 90
		mc._step_bombs()
	_check(mc.bombs.is_empty() and mc._has_blast_at_cell(4, 3), "Active PinGround01 detonates kicked bomb at (4,3)", failures)
	mc.blasts.clear()
	mc.flames.clear()

	# 5. Active PinPillar02 neighbor cell (6,5) detonates flying bomb
	var pp: Dictionary = mc.get_spike_visual_info(6, 4, "pin_pillar")
	pp["cycle_tick"] = 33
	p1.set_pos(TileGrid.grid_to_pixel_anchor(3, 5).x, TileGrid.grid_to_pixel_anchor(3, 5).y)
	_check(mc.try_place_bomb(0), "Placed bomb at (3,5) to throw through active PinPillar02 spike cell (6,5)", failures)
	var pp_bomb: GOBomb = mc.bombs[0]
	pp_bomb.start_throw(GOBomberBase.DIR_RIGHT, false, 3, 5)
	for _t in range(25):
		if mc.bombs.is_empty():
			break
		mc.bomb_fuses[0] = 90
		mc._step_bombs()
	_check(mc.bombs.is_empty() and mc._has_blast_at_cell(6, 5), "Active PinPillar02 detonates flying bomb at (6,5)", failures)
	mc.blasts.clear()
	mc.flames.clear()

	# 6. is_thrown_arc bomb passing over PinTile01 at (3,1) detonates at (3,1), not destination (5,1)
	p1.set_pos(TileGrid.grid_to_pixel_anchor(1, 1).x, TileGrid.grid_to_pixel_anchor(1, 1).y)
	_check(mc.try_place_bomb(0), "Placed bomb at (1,1) for is_thrown_arc spike test", failures)
	var arc_bomb: GOBomb = mc.bombs[0]
	var start_anc: Vector2i = TileGrid.grid_to_pixel_anchor(1, 1)
	arc_bomb.grid_col = 5
	arc_bomb.grid_row = 1
	arc_bomb.throw_start_x = start_anc.x
	arc_bomb.throw_start_y = start_anc.y
	arc_bomb.pos_x = start_anc.x
	arc_bomb.pos_y = start_anc.y
	arc_bomb.is_thrown_arc = 1
	arc_bomb.throw_step = 0
	for _t in range(20):
		if mc.bombs.is_empty():
			break
		mc.bomb_fuses[0] = 90
		mc._step_bombs()
	_check(mc.bombs.is_empty() and mc._has_blast_at_cell(3, 1), "is_thrown_arc bomb detonates at PinTile01 (3,1) instead of destination (5,1)", failures)
	mc.blasts.clear()
	mc.flames.clear()

	# 7. Item/PushpinGround (TRAP_PUSHPIN_POP) ignores standing bomber and detonates bomb (sub_58F957 / sub_89B623)
	var pin_obj := GOObstacleTrap.new()
	pin_obj.bind_template("Item/PushpinGround", -1, [{"frames": [{"delay": 1}]}])
	pin_obj.place_at(2, 2)
	mc.active_traps.append({
		"obj": pin_obj,
		"owner": 0,
		"subtype": ActiveItemMan.TRAP_PUSHPIN_POP,
		"col": 2,
		"row": 2,
		"grace_ticks": 0,
		"ttl_ticks": 900,
		"destroying": false,
	})
	var bot2: GOBomber = mc.bombers[1]
	bot2.invuln_timer = 0
	bot2.set_pos(TileGrid.grid_to_pixel_anchor(2, 2).x, TileGrid.grid_to_pixel_anchor(2, 2).y)
	mc._step_active_items()
	_check(not bot2.is_trapped and not bot2.is_dead and mc.active_traps.size() == 1, "PushpinGround ignores standing bomber and stays armed", failures)
	bot2.set_pos(TileGrid.grid_to_pixel_anchor(7, 5).x, TileGrid.grid_to_pixel_anchor(7, 5).y)
	p1.set_pos(TileGrid.grid_to_pixel_anchor(2, 2).x, TileGrid.grid_to_pixel_anchor(2, 2).y)
	ctx.drain_sounds()
	_check(mc.try_place_bomb(0), "Placed bomb on PushpinGround at (2,2)", failures)
	mc._step_bombs()
	_check(mc.bombs.is_empty() and mc._has_blast_at_cell(2, 2) and mc.active_traps.is_empty(), "PushpinGround detonates bomb at (2,2) and is consumed", failures)
	_check(ctx.drain_sounds().has(137), "PushpinGround detonation emits Wave/Itm_SJNeedle1 sound 137", failures)


func _test_audited_tile_behaviors(failures: Array[String]) -> void:
	var ctx: AppContext = _setup_ctx_with_xml()
	var id_to_name: Dictionary = _base_id_to_name()

	ctx.tile_info_by_name["Tile16_Ground/LapGround01"] = {
		"tile_type": MapEnums.ETileType.TILE_GROUND,
		"is_lap_ground": true,
		"extra_s16": 0,
	}
	id_to_name[51] = "Tile16_Ground/LapGround01"

	ctx.tile_info_by_name["Tile16_Ground/CustomSpike"] = {
		"tile_type": MapEnums.ETileType.TILE_GROUND,
		"extra_s16": 10012,
		"pin_dir_mask": PackedByteArray([1, 1, 0, 0]),
	}
	id_to_name[52] = "Tile16_Ground/CustomSpike"

	ctx.tile_info_by_name["Tile15_Static/Territory03"] = {
		"tile_type": MapEnums.ETileType.TILE_STATIC,
		"static_attr_16": 10103,
	}
	id_to_name[53] = "Tile15_Static/Territory03"

	ctx.tile_info_by_name["Tile00_Box/NoDropBox"] = {
		"tile_type": MapEnums.ETileType.TILE_BOX,
		"damage_count": 1,
		"drop_trigger_flag": 0,
	}
	id_to_name[54] = "Tile00_Box/NoDropBox"

	ctx.tile_info_by_name["Tile00_Passable/Bush01"] = {
		"tile_type": MapEnums.ETileType.TILE_PASSABLE,
		"tile_sub_type": 1,
		"pass_in_mask": PackedByteArray([1, 1, 1, 1]),
		"pass_out_mask": PackedByteArray([1, 1, 1, 1]),
		"blast_pass_mask": PackedByteArray([1, 1, 1, 1]),
		"dw6": 1,
	}
	id_to_name[55] = "Tile00_Passable/Bush01"

	ctx.tile_info_by_name["Tile00_Ground/Water01"] = {
		"tile_type": MapEnums.ETileType.TILE_GROUND,
		"is_water_ground": true,
	}
	id_to_name[56] = "Tile00_Ground/Water01"

	var grid: Array = _make_empty_grid(7, 7)
	grid[3][3]["ground"] = 51 # LapGround01 at (3,3)
	grid[4][2]["ground"] = 52 # CustomSpike at (2,4)
	grid[3][1]["object"] = 53 # Territory03 at (1,3)
	grid[3][4]["object"] = 54 # NoDropBox at (4,3)
	grid[2][3]["object"] = 55 # Bush01 at (3,2)
	grid[5][5]["ground"] = 56 # Water01 at (5,5)

	var map_data: Dictionary = {
		"cols": 7,
		"rows": 7,
		"spawns": [[1, 1], [5, 5]],
		"grid": grid,
	}
	var mc: MatchController = MatchController.new(ctx)
	mc.load_map(map_data, id_to_name, "AuditTestMap", 1, 12)

	# 1. GOTileLap instantiation and slot trigger (sub_5C04D9)
	var lap_tile: Variant = mc.ground_tiles.get(Vector2i(3, 3), null)
	_check(lap_tile is GOTileLap, "is_lap_ground instantiates GOTileLap in ground_tiles", failures)
	_check(mc.tile_grid.is_lap_ground_tile(3, 3), "TileGrid.is_lap_ground_tile is true for LapGround01", failures)
	var p1: GOBomber = mc.bombers[0]
	p1.set_pos(TileGrid.grid_to_pixel_anchor(3, 3).x, TileGrid.grid_to_pixel_anchor(3, 3).y)
	mc._prepare_special_floor_movement(0)
	var lap_obj: GOTileLap = lap_tile as GOTileLap
	_check(lap_obj != null and lap_obj.lap_mask == 1 and lap_obj.slot_count_0 == 1, "Stepping on GOTileLap triggers slot 0 (lap_mask=1, slot_count_0=1)", failures)

	# 2. Pin ground detection via extra_s16 >= 10000 (sub_71F913 / sub_71F938)
	var custom_spike: Dictionary = mc.get_spike_visual_info(2, 4, "pin_ground")
	_check(not custom_spike.is_empty(), "extra_s16 >= 10000 registers as pin_ground hazard", failures)
	_check(custom_spike.get("pin_dir_mask", PackedByteArray()) == PackedByteArray([1, 1, 0, 0]), "Custom pin_ground loads pin_dir_mask [1,1,0,0]", failures)

	# 3. Water ground query (sub_5BFE05)
	_check(mc.tile_grid.is_water_ground_tile(5, 5), "TileGrid.is_water_ground_tile is true for Water01", failures)

	# 4. Passable tile_sub_type == 1 bush sound 389 (sub_7D5E4B)
	ctx.drain_sounds()
	p1.set_pos(TileGrid.grid_to_pixel_anchor(3, 2).x, TileGrid.grid_to_pixel_anchor(3, 2).y)
	mc._prepare_special_floor_movement(0)
	_check(ctx.drain_sounds().has(389), "Entering passable tile_sub_type == 1 emits bush sound 389", failures)

	# 5. Box drop_trigger_flag == 0 suppresses random drop (sub_5BF5BD)
	mc.weighted_drops = [{"code": 1, "name": "Item/Bomb", "weight": 32767}]
	mc.weighted_drops_total = 32767
	p1.set_pos(TileGrid.grid_to_pixel_anchor(3, 3).x, TileGrid.grid_to_pixel_anchor(3, 3).y)
	_check(mc.try_place_bomb(0), "Placed bomb at (3,3) next to NoDropBox at (4,3)", failures)
	var placed_bomb: GOBomb = mc.bombs[0]
	placed_bomb.fuse_timer = 1
	mc._step_bombs()
	_check(mc.tile_grid.get_tile_type(4, 3) != MapEnums.ETileType.TILE_BOX, "Bomb blast broke NoDropBox at (4,3)", failures)
	_check(mc.field_items.is_empty(), "NoDropBox with drop_trigger_flag == 0 did not drop random item", failures)

	# 6. Static tile territory transformation to Tile15_Static/Aft%02d (sub_7453F6 / ca_part1.c:681728)
	var st_obj: GOTileStatic = mc.static_tiles.get(Vector2i(1, 3), null) as GOTileStatic
	_check(st_obj != null and st_obj.get_attr_16() == 10103, "GOTileStatic stored static_attr_16 == 10103", failures)
	p1.set_pos(TileGrid.grid_to_pixel_anchor(2, 3).x, TileGrid.grid_to_pixel_anchor(2, 3).y)
	_check(mc.try_place_bomb(0), "Placed bomb at (2,3) next to Territory03 at (1,3)", failures)
	var bomb2: GOBomb = mc.bombs[0]
	bomb2.fuse_timer = 1
	mc._step_bombs()
	_check(st_obj.template_name == "Tile15_Static/Aft03", "Flame hitting static tile with attr 10103 transforms template to Tile15_Static/Aft03", failures)

