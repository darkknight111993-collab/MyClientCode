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
		+ '<Tile Name="Tile00_Passable/Herb00" Data="0300000001010101010101010101010100000000000000000000000000000000e8cc1d018e374100e8cc1d010000000000000000" />' \
		+ '<Tile Name="Tile16_Passble/ArmyTent01" Data="03000000000100010001000100010001000000000000000001000000000000000a39d27700000000ffffffff0000000000000000" />' \
		+ '<Tile Name="Tile16_Passble/BombProof01" Data="03000000000000010000000100000001000000000000000001000000000000000000e30000000000000000000000000000000000" />' \
		+ '<Tile Name="Tile16_Passble/Line01" Data="03000000000000000100010001010101010000010100000001000000000000000031f8770000000018fb12000000000000000000" />' \
		+ '<Tile Name="Tile16_Passble/PinTile01" Data="03000000010101010101010101010101010101010100000001000000000000000000e30000000000000000000000000000000000" />' \
		+ '<Tile Name="Tile16_Static/PinPillar02" Data="010000000100000001000000000000000000000000010000000000006499f8770000e300f06ae300000000000000000000000000" />' \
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
		10: "Tile00_Static/HouseBlue",
		11: "Tile16_Static/PinPillar02",
		20: "Tile00_Box/BoxGray",
		30: "Tile00_Passable/Herb00",
		31: "Tile16_Passble/ArmyTent01",
		32: "Tile16_Passble/BombProof01",
		33: "Tile16_Passble/Line01",
		34: "Tile16_Passble/PinTile01",
		35: "Tile33_Passble/Pass_Right",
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
	return failures


func _test_tile_info_52_byte_decoding(failures: Array[String]) -> void:
	var ctx: AppContext = _setup_ctx_with_xml()
	var bp: Dictionary = ctx.tile_info_by_name.get("Tile16_Passble/BombProof01", {})
	_check(int(bp.get("tile_type", -1)) == MapEnums.ETileType.TILE_PASSABLE, "BombProof01 decodes as TILE_PASSABLE", failures)
	_check((bp.get("pass_in_mask", PackedByteArray()) as PackedByteArray) == PackedByteArray([0, 0, 0, 1]), "BombProof01 pass_in_mask=[0,0,0,1]", failures)
	_check((bp.get("blast_pass_mask", PackedByteArray()) as PackedByteArray) == PackedByteArray([0, 0, 0, 1]), "BombProof01 blast_pass_mask=[0,0,0,1]", failures)

	var line: Dictionary = ctx.tile_info_by_name.get("Tile16_Passble/Line01", {})
	_check((line.get("pass_in_mask", PackedByteArray()) as PackedByteArray) == PackedByteArray([0, 0, 0, 0]), "Line01 pass_in_mask=[0,0,0,0]", failures)
	_check((line.get("pass_out_mask", PackedByteArray()) as PackedByteArray) == PackedByteArray([1, 0, 1, 0]), "Line01 pass_out_mask=[1,0,1,0]", failures)
	_check((line.get("blast_pass_mask", PackedByteArray()) as PackedByteArray) == PackedByteArray([1, 1, 1, 1]), "Line01 blast_pass_mask=[1,1,1,1]", failures)
	_check(int(line.get("tile_attr_19", 0)) == 1, "Line01 decodes tile_attr_19", failures)

	var pp: Dictionary = ctx.tile_info_by_name.get("Tile16_Static/PinPillar02", {})
	_check(int(pp.get("tile_type", -1)) == MapEnums.ETileType.TILE_STATIC, "PinPillar02 decodes as TILE_STATIC", failures)
	_check((pp.get("pin_dir_mask", PackedByteArray()) as PackedByteArray) == PackedByteArray([0, 1, 0, 0]), "PinPillar02 pin_dir_mask=[0,1,0,0]", failures)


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

	# Step 49 ticks -> PinPillar02 activates at tick 33 (trapping bot at (4,2)), PinGround01 hits tick 50 next!
	pg["cycle_tick"] = 48
	pp["cycle_tick"] = 31
	mc.step_tick()
	_check(not p1.is_trapped and not bot.is_trapped, "Spikes remain retracted before threshold tick", failures)

	mc.step_tick()
	_check(mc.is_spike_hazard_active(pg), "PinGround01 becomes active at tick 50", failures)
	_check(mc.is_spike_hazard_active(pp), "PinPillar02 becomes active at tick 33", failures)
	_check(p1.is_trapped, "Active PinGround01 traps P1 standing on it", failures)
	_check(bot.is_trapped, "Active PinPillar02 traps bot standing in attacked neighbor (4,2)", failures)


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

	# 2. Verify GameStageView passable layering (flat z=-50 in _entity_layer, cover in _overlay_layer) & _box_views
	var gsv := GameStageView.new()
	gsv._ready()
	gsv.bind_match(mc, null)
	var flat_node: Node2D = gsv._object_sprites.get(Vector2i(2, 4), null) as Node2D
	var cover_node: Node2D = gsv._object_sprites.get(Vector2i(4, 4), null) as Node2D
	_check(flat_node != null and flat_node.get_parent() == gsv._entity_layer and flat_node.z_index == -50, "Flat floor GOTilePassable renders below entities at z_index=-50", failures)
	_check(cover_node != null and cover_node.get_parent() == gsv._overlay_layer and cover_node.z_index == 4 * 40 + 39, "Opaque cover GOTilePassable renders above entities in cover layer", failures)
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

