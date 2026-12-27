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
		+ '<Tile Name="Tile30_Box/PinBlock01" Data="02000000ff0000000100000001000000000000000000000000000000000000000000000000000000000000003a061c01b877da00" />' \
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
		+ '<Tile Name="Tile18_Ground/Hole00" Data="0000000001000000010000000000000000000000ffffffff00000000010000000000000000000000000000000000000000000000" />' \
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
	_test_remaining_tile_info_cases(failures)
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
	_check(bool(pb.get("movable", false)), "PinBlock01 decodes movable == true", failures)

	var hole_info: Dictionary = ctx.tile_info_by_name.get("Tile18_Ground/Hole00", {})
	_check(bool(hole_info.get("is_hole_ground", false)), "Hole00 decodes is_hole_ground == true (CTileInfo+28)", failures)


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
	grid[2][2]["object"] = 20 # Covered initially by BoxGray
	grid[2][4]["object"] = 11 # PinPillar02 at (4, 2) -> b20=[0,1,0,0] (UP face only -> pops bomb kicked DOWN)
	var map_data: Dictionary = {
		"cols": 7,
		"rows": 7,
		"spawns": [[1, 2], [4, 1]],
		"grid": grid,
	}
	var mc: MatchController = MatchController.new(ctx)
	mc.load_map(map_data, _base_id_to_name(), "SpikeTest", 1, 12)

	var pg: Dictionary = mc.get_spike_visual_info(2, 2, "pin_ground")
	var pp: Dictionary = mc.get_spike_visual_info(4, 2, "pin_pillar")
	_check(not pg.is_empty() and not pp.is_empty(), "Registered PinGround01 and PinPillar02 metadata", failures)
	_check(mc.static_tiles.has(Vector2i(4, 2)), "PinPillar02 also instantiates GOTileStatic in static_tiles", failures)
	_check(mc.tile_grid.has_cell_pin_dir(2, 2, -1), "PinGround01 sets C 5-bit center pin 0x10", failures)
	_check(mc.tile_grid.has_cell_pin_dir(4, 2, GOBomberBase.DIR_UP), "PinPillar02 b20=[0,1,0,0] passes dir=1 (UP) to sub_72964B -> bit 0x08", failures)
	_check(
		not mc.tile_grid.has_cell_pin_dir(4, 2, GOBomberBase.DIR_DOWN)
		and not mc.tile_grid.has_cell_pin_dir(4, 2, GOBomberBase.DIR_LEFT)
		and not mc.tile_grid.has_cell_pin_dir(4, 2, GOBomberBase.DIR_RIGHT),
		"PinPillar02 has no pins for dir LEFT/RIGHT/DOWN",
		failures
	)
	_check(mc.get_spike_hazard_cells(pg).is_empty(), "Covered PinGround01 exposes no active hazard cells while box sits on it", failures)
	_check(mc.get_spike_hazard_cells(pp) == [Vector2i(4, 3)], "PinPillar02 dir=1 (UP) targets adjacent cell below (4,3)", failures)

	# Destroy box covering PinGround01 -> immediately active (no fabricated cycle timer in ca.exe).
	mc.tile_grid.destroy_box(2, 2)
	_check(mc.is_spike_hazard_active(pg) and mc.get_spike_hazard_cells(pg) == [Vector2i(2, 2)], "Uncovered PinGround01 is immediately active at (2,2)", failures)

	var p1: GOBomber = mc.bombers[0]
	var bot: GOBomber = mc.bombers[1]
	p1.set_pos(TileGrid.grid_to_pixel_anchor(2, 2).x, TileGrid.grid_to_pixel_anchor(2, 2).y)
	p1.action_state_ticks = 0
	p1.invuln_timer = 0
	bot.invuln_timer = 0
	bot.action_state_ticks = 0
	mc.step_tick()
	_check(not p1.is_trapped and not p1.is_dead, "PinGround01 does not harm standing bomber", failures)
	_check(not bot.is_trapped and not bot.is_dead, "PinPillar02 does not harm standing bomber", failures)

	# In ca.exe, pin tiles NEVER pop trapped bombers (only bombs).
	mc._trap_bomber_in_bubble(0)
	mc._trap_bomber_in_bubble(1)
	ctx.drain_sounds()
	mc._step_spike_hazards()
	_check(not p1.is_dead and not bot.is_dead, "PinGround01 and PinPillar02 never pop trapped bombers (ca.exe C parity)", failures)
	_check(not ctx.drain_sounds().has(137), "Pin tiles do not emit needle sound 137 on trapped bombers", failures)

	# Adjacent kick UP into PinPillar02 bit 0x08 (from (4,4) into bomb at (4,3) against (4,2)) detonates immediately (ca_part1.c:357873/625164).
	p1.is_trapped = false
	p1.invuln_timer = 50
	bot.is_trapped = false
	bot.set_pos(TileGrid.grid_to_pixel_anchor(6, 6).x, TileGrid.grid_to_pixel_anchor(6, 6).y)
	mc.bomber_stats[0]["can_kick"] = true
	p1.set_pos(TileGrid.grid_to_pixel_anchor(4, 3).x, TileGrid.grid_to_pixel_anchor(4, 3).y)
	_check(mc.try_place_bomb(0), "Placed bomb at (4,3) below PinPillar02 at (4,2)", failures)
	p1.set_pos(TileGrid.grid_to_pixel_anchor(4, 4).x, TileGrid.grid_to_pixel_anchor(4, 4).y)
	p1.move_input_dir = GOBomberBase.DIR_UP
	mc._try_kick_or_push_for_bomber(0)
	_check(mc.bombs.size() == 1 and mc.bombs[0].detonation_pending, "Adjacent kick UP into PinPillar02 bit 0x08 flags bomb for immediate detonation", failures)
	mc._step_bombs()
	_check(mc.bombs.is_empty() and mc._has_blast_at_cell(4, 3), "Bomb kicked into PinPillar02 bit 0x08 detonates at (4,3)", failures)


func _test_hole_chain_explosion(failures: Array[String]) -> void:
	var ctx: AppContext = _setup_ctx_with_xml()
	var grid: Array = _make_empty_grid(7, 7)
	grid[1][2]["ground"] = 3 # Hole00 #1 at (2, 1)
	grid[5][5]["ground"] = 3 # Hole00 #2 at (5, 5)
	grid[5][1]["ground"] = 3 # Hole00 #3 at (1, 5) (proves map-wide sub_72D669, not mirror/next pair)
	grid[5][4]["object"] = 20 # BoxGray adjacent to Hole00 #2 at (4, 5)
	var map_data: Dictionary = {
		"cols": 7,
		"rows": 7,
		"spawns": [[1, 1], [6, 1]],
		"grid": grid,
	}
	var mc: MatchController = MatchController.new(ctx)
	mc.load_map(map_data, _base_id_to_name(), "HoleTest", 1, 13)
	_check(mc.hole_cells.size() == 3, "Detected all 3 Hole00 ground cells via is_hole_ground", failures)

	var p1: GOBomber = mc.bombers[0]
	p1.action_state_ticks = 0
	p1.invuln_timer = 100
	mc.bomber_stats[0]["bomb_power"] = 2
	mc.bomber_stats[0]["max_bombs"] = 3

	# 1. Flame merely touching Hole00 at (2,1) from bomb at (1,1) does NOT trigger sub_72D669 (ca_part1.c:664674).
	_check(mc.try_place_bomb(0), "Placed bomb at (1,1) adjacent to Hole00 (2,1)", failures)
	mc.bombs[0].detonation_pending = true
	mc._step_bombs()
	_check(mc._has_blast_at_cell(2, 1), "Primary bomb flame reaches Hole00 at (2,1)", failures)
	_check(not mc._has_blast_at_cell(5, 5) and not mc._has_blast_at_cell(1, 5), "Flame touching Hole00 without bomb exploding on Hole00 does not trigger chain", failures)
	_check(mc.tile_grid.is_box_blocked(4, 5), "BoxGray beside Hole00 #2 remains intact when flame only touches Hole00 #1", failures)
	mc.blasts.clear()
	mc.flames.clear()

	# 2. Bomb exploding directly ON Hole00 (2,1) chains to ALL other unblocked Hole00 cells AND queues bombs sitting on Hole00 cells (ca_part1.c:666560..666609).
	p1.set_pos(TileGrid.grid_to_pixel_anchor(1, 5).x, TileGrid.grid_to_pixel_anchor(1, 5).y)
	_check(mc.try_place_bomb(0), "Placed second bomb on Hole00 #3 at (1,5)", failures)
	p1.set_pos(TileGrid.grid_to_pixel_anchor(2, 1).x, TileGrid.grid_to_pixel_anchor(2, 1).y)
	_check(mc.try_place_bomb(0), "Placed primary bomb directly on Hole00 #1 at (2,1)", failures)
	mc.bombs[1].detonation_pending = true
	mc._step_bombs()

	_check(mc.bombs.is_empty(), "Bomb exploding on Hole00 #1 immediately chain-detonates unexploded bomb on Hole00 #3 (ca_part1.c:666577)", failures)
	_check(mc._has_blast_at_cell(2, 1), "Primary bomb detonates on Hole00 #1 at (2,1)", failures)
	_check(mc._has_blast_at_cell(5, 5), "Hole00 chains water blast to Hole00 #2 at (5,5)", failures)
	_check(mc._has_blast_at_cell(1, 5), "Hole00 chains water blast to Hole00 #3 at (1,5)", failures)
	_check(mc._has_blast_at_cell(5, 4), "Chained Hole00 #2 radiates 1-tile blast to adjacent open cell (5,4)", failures)
	_check(not mc._has_blast_at_cell(4, 5), "Destroyed BoxGray cell (4,5) does not spawn GOFlame on top of box", failures)
	_check(not mc.tile_grid.is_box_blocked(4, 5), "Chained Hole00 #2 blast destroys adjacent BoxGray", failures)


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

	# 3. Line01 (Camp Fence: b4=[0,0,0,0], b8=[1,0,1,0], b12=[1,1,1,1]):
	#    Blocks bombers in ALL 4 directions (sub_5C0EE2), blocks bomb placement,
	#    allows kicked bombs to slide horizontally THROUGH Line01 when cell beyond is free (sub_72C5BC/sub_72EE99),
	#    blocks vertical bomb kicks, and causes thrown bombs to bounce over it (sub_58F9A6).
	p1.set_pos(TileGrid.grid_to_pixel_anchor(2, 3).x, TileGrid.grid_to_pixel_anchor(2, 3).y)
	_check(not mc._can_bomber_cross_tile(2, 3, 3, 3, GOBomberBase.DIR_RIGHT, 0), "Line01 blocks bomber crossing RIGHT (b4=[0,0,0,0])", failures)
	_check(not mc._can_bomber_cross_tile(4, 3, 3, 3, GOBomberBase.DIR_LEFT, 0), "Line01 blocks bomber crossing LEFT (b4=[0,0,0,0])", failures)
	_check(not mc._can_bomber_cross_tile(3, 2, 3, 3, GOBomberBase.DIR_DOWN, 0), "Line01 blocks bomber crossing DOWN (b4=[0,0,0,0])", failures)
	_check(not mc._can_bomber_cross_tile(3, 4, 3, 3, GOBomberBase.DIR_UP, 0), "Line01 blocks bomber crossing UP (b4=[0,0,0,0])", failures)
	# Placing a bomb on Line01 is disallowed
	p1.set_pos(TileGrid.grid_to_pixel_anchor(3, 3).x, TileGrid.grid_to_pixel_anchor(3, 3).y)
	_check(not mc.try_place_bomb(0), "Cannot place bomb on Line01 (b4=[0,0,0,0])", failures)
	# Per-layer TileInfo+16..19 visibility on Line01 vs ArmyTent01/Herb01 (viewer outside at (2,3))
	p1.set_pos(TileGrid.grid_to_pixel_anchor(2, 3).x, TileGrid.grid_to_pixel_anchor(2, 3).y)
	_check(not mc.is_flame_hidden_at(3, 3) and mc.is_bomb_hidden_at(3, 3) and mc.is_item_hidden_at(3, 3) and not mc.is_cell_hidden_from_local_viewer(3, 3), "Line01 uses TileInfo+16..19 per-layer visibility independently", failures)
	_check(mc.is_flame_hidden_at(3, 1) and mc.is_bomb_hidden_at(3, 1) and mc.is_item_hidden_at(3, 1) and mc.is_cell_hidden_from_local_viewer(3, 1), "ArmyTent01 hides flame/bomb/item/bomber when viewer is outside", failures)
	# Kicked bomb passes horizontally through Line01 when (4,3) beyond is free, blocked vertically and blocked if (4,3) is occupied/solid.
	var kick_probe := GOBomb.new()
	kick_probe.grid_col = 2
	kick_probe.grid_row = 3
	kick_probe.kick_dir = GOBomberBase.DIR_RIGHT
	kick_probe.slide_state = GOBomb.SLIDE_KICK
	_check(not mc._is_cell_blocked_for_sliding_bomb(3, 3, kick_probe), "Kicked bomb passes horizontally through Line01 when (4,3) is open (b8=[1,0,1,0])", failures)
	kick_probe.grid_col = 3
	kick_probe.grid_row = 2
	kick_probe.kick_dir = GOBomberBase.DIR_DOWN
	_check(mc._is_cell_blocked_for_sliding_bomb(3, 3, kick_probe), "Kicked bomb is blocked vertically by Line01 (b8[1]==0)", failures)
	var throw_probe := GOBomb.new()
	throw_probe.throw_dir = GOBomberBase.DIR_RIGHT
	throw_probe.slide_state = GOBomb.SLIDE_THROW_NORMAL
	_check(mc._is_cell_blocked_for_sliding_bomb(3, 3, throw_probe), "Thrown bomb cannot land on Line01 and bounces over (sub_58F9A6 requires b8 && b4)", failures)
	# Blocking (4,3) beyond Line01 stops horizontal kicked bomb BEFORE entering Line01 so it never rests on Line01
	mc.tile_grid.set_cell(4, 3, MapEnums.ETileType.TILE_STATIC, 10, 6, false, "Tile00_Static/HouseBlue", "Tile16_Ground/Army01")
	kick_probe.grid_col = 2
	kick_probe.grid_row = 3
	kick_probe.kick_dir = GOBomberBase.DIR_RIGHT
	_check(mc._is_cell_blocked_for_sliding_bomb(3, 3, kick_probe), "Kicked bomb cannot enter Line01 when cell beyond (4,3) is static-blocked", failures)

	# 4. BombProof01 at (7,2): only bottom opening allows entry & flames
	_check(mc._can_bomber_cross_tile(7, 3, 7, 2, GOBomberBase.DIR_UP, 0), "BombProof01 allows entry UP from bottom", failures)
	_check(not mc._can_bomber_cross_tile(7, 1, 7, 2, GOBomberBase.DIR_DOWN, 0), "BombProof01 blocks entry DOWN from top", failures)

	# 5. PinTile01 and PinGround01 ignore standing & trapped bombers, and immediately detonate bombs (no cycle timers).
	ctx.drain_sounds()
	bot.invuln_timer = 0
	bot.move_input_dir = -1
	bot.set_pos(6 * TileGrid.TILE_SIZE + 12, 5 * TileGrid.TILE_SIZE + 39)
	_check(bot.get_grid_cell() == Vector2i(6, 5), "Bot center cell is still (6,5)", failures)
	p1.set_pos(TileGrid.grid_to_pixel_anchor(1, 5).x, TileGrid.grid_to_pixel_anchor(1, 5).y)
	p1.invuln_timer = 10
	mc.bomber_stats[0]["bomb_power"] = 1
	_check(mc.try_place_bomb(0), "Placed bomb on uncovered PinGround01 at (1,5)", failures)
	mc.step_tick()
	_check(not bot.is_trapped and not bot.is_dead, "PinTile01 does not trap standing bomber", failures)
	_check(mc._has_blast_at_cell(1, 5) and mc.bombs.is_empty(), "Uncovered PinGround01 immediately detonates stationary bomb on cell", failures)
	mc._trap_bomber_in_bubble(1)
	ctx.drain_sounds()
	mc._step_spike_hazards()
	_check(not bot.is_dead, "PinTile01 does not pop trapped bomber (ca.exe C parity)", failures)
	_check(not ctx.drain_sounds().has(137), "PinTile01 does not emit needle sound 137 on trapped bomber", failures)
	var pp1: Dictionary = mc.get_spike_visual_info(5, 4, "pin_pillar")
	_check(not pp1.is_empty() and mc.get_spike_hazard_cells(pp1).size() == 4, "PinPillar01 targets all 4 adjacent open cells", failures)
	for pd in range(4):
		_check(mc.tile_grid.has_cell_pin_dir(5, 4, pd), "PinPillar01 sets C directional pin bit for dir %d" % pd, failures)

	# 6. StrongBox01 requires 5 hits to break and PinBlock01 (damage_count=255) is indestructible
	var strong_box: GOTileMoveAbleBox = mc.movable_boxes.get(Vector2i(3, 5), null) as GOTileMoveAbleBox
	_check(strong_box != null and strong_box.damage_count == 5, "StrongBox01 spawns with damage_count=5", failures)
	for hit_i in range(4):
		_check(not mc._hit_box_at_cell(3, 5), "StrongBox01 survives hit %d/5" % (hit_i + 1), failures)
		_check(mc.tile_grid.is_box_blocked(3, 5), "StrongBox01 remains blocked after hit %d/5" % (hit_i + 1), failures)
	_check(mc._hit_box_at_cell(3, 5) and not mc.tile_grid.is_box_blocked(3, 5), "StrongBox01 breaks on 5th hit", failures)

	var pin_block: GOTileMoveAbleBox = mc.movable_boxes.get(Vector2i(5, 1), null) as GOTileMoveAbleBox
	_check(pin_block != null and pin_block.damage_count == 255 and pin_block.is_max_damage(), "PinBlock01 spawns with damage_count=255 (indestructible)", failures)
	_check(mc.tile_grid.has_cell_pin_dir(5, 1, GOBomberBase.DIR_RIGHT) and not mc.tile_grid.has_cell_pin_dir(5, 1, -1), "PinBlock01 raw[12]=0x01 sets bit 0x01 (DIR_RIGHT) only", failures)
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
	mc._step_bombs()
	var mid_cell: Vector2i = kicked_bomb.get_current_grid_cell()
	_check(mid_cell == Vector2i(2, 2), "Kicked bomb slides into Herb01 cell (2,2) after 2 ticks at C 20px/tick slide speed", failures)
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
	grid[1][3]["object"] = 34 # PinTile01 at (3,1) - center pin (0x10)
	grid[3][4]["ground"] = 2 # PinGround01 at (4,3) - center pin (0x10)
	grid[4][6]["object"] = 11 # PinPillar02 at (6,4) -> b20=[0,1,0,0] (UP face: detonates bomb kicked DOWN into it)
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

	# 1. Stationary bomb placed on PinTile01 detonates immediately on _step_bombs() (sub_58F806).
	p1.set_pos(TileGrid.grid_to_pixel_anchor(3, 1).x, TileGrid.grid_to_pixel_anchor(3, 1).y)
	p1.action_state_ticks = 0
	_check(mc.try_place_bomb(0), "Placed stationary bomb on PinTile01 at (3,1)", failures)
	mc._step_bombs()
	_check(mc._has_blast_at_cell(3, 1) and mc.bombs.is_empty(), "PinTile01 detonates stationary bomb immediately", failures)
	mc.blasts.clear()
	mc.flames.clear()

	# 2. Kicked bomb (SLIDE_KICK) sliding into PinTile01 detonates right at (3,1).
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

	# 3. Airborne thrown bomb (SLIDE_THROW_NORMAL) flies OVER PinTile01 at (3,1) and wraps safely to (1,1) on 9-col grid (6+3+1 = 10 tiles),
	#    while a thrown bomb LANDING on PinTile01 (from (2,1) -> 10 tiles -> (3,1)) detonates on landing.
	p1.set_pos(TileGrid.grid_to_pixel_anchor(0, 1).x, TileGrid.grid_to_pixel_anchor(0, 1).y)
	_check(mc.try_place_bomb(0), "Placed bomb at (0,1) to throw OVER PinTile01 (3,1)", failures)
	var thrown: GOBomb = mc.bombs[0]
	thrown.start_throw(GOBomberBase.DIR_RIGHT, false, 0, 1)
	for _t in range(40):
		if mc.bombs.is_empty():
			break
		mc.bomb_fuses[0] = 90
		mc._step_bombs()
	_check(mc.bombs.size() == 1 and thrown.slide_state == GOBomb.SLIDE_LANDED and thrown.grid_col == 1, "Airborne thrown bomb flies over PinTile01 and wraps safely to (1,1) without detonating mid-flight", failures)
	mc.bombs.clear()
	mc.bomb_fuses.clear()
	p1.set_pos(TileGrid.grid_to_pixel_anchor(2, 1).x, TileGrid.grid_to_pixel_anchor(2, 1).y)
	_check(mc.try_place_bomb(0), "Placed bomb at (2,1) to land ON PinTile01 (3,1) after 10-tile wrap", failures)
	var land_pin_bomb: GOBomb = mc.bombs[0]
	land_pin_bomb.start_throw(GOBomberBase.DIR_RIGHT, false, 2, 1)
	for _t2 in range(42):
		if mc.bombs.is_empty():
			break
		mc.bomb_fuses[0] = 90
		mc._step_bombs()
	_check(mc.bombs.is_empty() and mc._has_blast_at_cell(3, 1), "Thrown bomb landing on PinTile01 at (3,1) detonates on landing", failures)
	mc.blasts.clear()
	mc.flames.clear()

	# 4. Uncovered PinGround01 (always active center pin 0x10) detonates kicked bomb sliding onto (4,3).
	p1.set_pos(TileGrid.grid_to_pixel_anchor(3, 3).x, TileGrid.grid_to_pixel_anchor(3, 3).y)
	_check(mc.try_place_bomb(0), "Placed bomb at (3,3) to kick onto PinGround01 (4,3)", failures)
	var pg_bomb_hit: GOBomb = mc.bombs[0]
	pg_bomb_hit.start_kick_slide(GOBomberBase.DIR_RIGHT)
	for _t in range(10):
		if mc.bombs.is_empty():
			break
		mc.bomb_fuses[0] = 90
		mc._step_bombs()
	_check(mc.bombs.is_empty() and mc._has_blast_at_cell(4, 3), "PinGround01 detonates kicked bomb at (4,3)", failures)
	mc.blasts.clear()
	mc.flames.clear()

	# 5. PinPillar02 at (6,4) (b20=[0,1,0,0] -> sub_7354FD passes dir=1/UP -> bit 0x08):
	#    - Kicked bomb sliding DOWN from (6,1) stops safely at (6,3) against unspiked top side.
	#    - Kicked bomb sliding UP from (6,6) stops at (6,5) against bit 0x08 and DETONATES (ca_part1.c:332949..332960).
	p1.set_pos(TileGrid.grid_to_pixel_anchor(6, 1).x, TileGrid.grid_to_pixel_anchor(6, 1).y)
	_check(mc.try_place_bomb(0), "Placed bomb at (6,1) to kick DOWN into PinPillar02 (6,4)", failures)
	var pp_down_bomb: GOBomb = mc.bombs[0]
	pp_down_bomb.start_kick_slide(GOBomberBase.DIR_DOWN)
	for _t in range(20):
		if mc.bombs.is_empty():
			break
		mc.bomb_fuses[0] = 90
		mc._step_bombs()
	_check(mc.bombs.size() == 1 and pp_down_bomb.grid_col == 6 and pp_down_bomb.grid_row == 3 and pp_down_bomb.slide_state == GOBomb.SLIDE_LANDED, "Kicked bomb sliding DOWN into unspiked PinPillar02 top stops safely at (6,3)", failures)
	mc.bombs.clear()
	mc.bomb_fuses.clear()

	p1.set_pos(TileGrid.grid_to_pixel_anchor(6, 6).x, TileGrid.grid_to_pixel_anchor(6, 6).y)
	_check(mc.try_place_bomb(0), "Placed bomb at (6,6) to kick UP into PinPillar02 (6,4)", failures)
	var pp_up_bomb: GOBomb = mc.bombs[0]
	pp_up_bomb.start_kick_slide(GOBomberBase.DIR_UP)
	for _t in range(15):
		if mc.bombs.is_empty():
			break
		mc.bomb_fuses[0] = 90
		mc._step_bombs()
	_check(mc.bombs.is_empty() and mc._has_blast_at_cell(6, 5), "Kicked bomb sliding UP into PinPillar02 bit 0x08 detonates at (6,5)", failures)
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

	# 2. Pin ground detection via extra_s16 >= 10000 (sub_71F913 -> center pin 0x10)
	var custom_spike: Dictionary = mc.get_spike_visual_info(2, 4, "pin_ground")
	_check(not custom_spike.is_empty() and mc.tile_grid.is_pin_ground_tile(2, 4), "extra_s16 >= 10000 registers as pin_ground hazard", failures)
	_check(mc.tile_grid.has_cell_pin_dir(2, 4, -1), "Custom pin_ground sets C center pin bit 0x10 without misreading flag2 as pin_dir_mask", failures)

	# 3. Water ground query (sub_5BFE05)
	_check(mc.tile_grid.is_water_ground_tile(5, 5), "TileGrid.is_water_ground_tile is true for Water01", failures)

	# 4. Passable tile_sub_type == 1 bush sound 389 (sub_7D5E4B)
	ctx.drain_sounds()
	p1.set_pos(TileGrid.grid_to_pixel_anchor(3, 2).x, TileGrid.grid_to_pixel_anchor(3, 2).y)
	mc._prepare_special_floor_movement(0)
	_check(ctx.drain_sounds().has(389), "Entering passable tile_sub_type == 1 emits bush sound 389", failures)

	# 5. Box drop_trigger_flag == 0 (raw[13] == 0 on 282/284 TILE_BOX entries) still rolls random item drops
	mc.weighted_drops = [{"code": 1, "name": "Item/Bomb", "weight": 32767}]
	mc.weighted_drops_total = 32767
	p1.set_pos(TileGrid.grid_to_pixel_anchor(3, 3).x, TileGrid.grid_to_pixel_anchor(3, 3).y)
	_check(mc.try_place_bomb(0), "Placed bomb at (3,3) next to NoDropBox at (4,3)", failures)
	var placed_bomb: GOBomb = mc.bombs[0]
	placed_bomb.fuse_timer = 1
	mc._step_bombs()
	_check(mc.tile_grid.get_tile_type(4, 3) != MapEnums.ETileType.TILE_BOX, "Bomb blast broke NoDropBox at (4,3)", failures)
	_check(not mc.field_items.is_empty(), "Normal fixed box with drop_trigger_flag == 0 still drops random item", failures)

	# 6. Static tile territory transformation to Tile15_Static/Aft%02d (sub_7453F6 / ca_part1.c:681728)
	var st_obj: GOTileStatic = mc.static_tiles.get(Vector2i(1, 3), null) as GOTileStatic
	_check(st_obj != null and st_obj.get_attr_16() == 10103, "GOTileStatic stored static_attr_16 == 10103", failures)
	p1.set_pos(TileGrid.grid_to_pixel_anchor(2, 3).x, TileGrid.grid_to_pixel_anchor(2, 3).y)
	_check(mc.try_place_bomb(0), "Placed bomb at (2,3) next to Territory03 at (1,3)", failures)
	var bomb2: GOBomb = mc.bombs[0]
	bomb2.fuse_timer = 1
	mc._step_bombs()
	_check(st_obj.template_name == "Tile15_Static/Aft03", "Flame hitting static tile with attr 10103 transforms template to Tile15_Static/Aft03", failures)


func _test_remaining_tile_info_cases(failures: Array[String]) -> void:
	var ctx: AppContext = _setup_ctx_with_xml()
	var id_to_name: Dictionary = _base_id_to_name()

	# 1. Multi-tile TILE_STATIC (2x2 bottom-left anchor) with territory attr 10105 + static_flag_12
	ctx.tile_info_by_name["Tile15_Static/BigHouse2x2"] = {
		"tile_type": MapEnums.ETileType.TILE_STATIC,
		"width_tiles": 2,
		"height_tiles": 2,
		"static_flag_12": 7,
		"static_attr_16": 10105,
	}
	id_to_name[60] = "Tile15_Static/BigHouse2x2"

	# 2. Multi-tile TILE_GROUND (2x2 blocked + 2x2 water ground)
	ctx.tile_info_by_name["Tile00_Ground/BigBlocked2x2"] = {
		"tile_type": MapEnums.ETileType.TILE_GROUND,
		"width_tiles": 2,
		"height_tiles": 2,
		"ground_blocked": true,
	}
	id_to_name[61] = "Tile00_Ground/BigBlocked2x2"

	ctx.tile_info_by_name["Tile00_Ground/BigWater2x2"] = {
		"tile_type": MapEnums.ETileType.TILE_GROUND,
		"width_tiles": 2,
		"height_tiles": 2,
		"is_water_ground": true,
	}
	id_to_name[62] = "Tile00_Ground/BigWater2x2"

	# 3. Ground subclasses: GOTileLap (checkpoints 1 & 2), GOTileGBB (2x2 pad), GOTileEntrance
	ctx.tile_info_by_name["Tile16_Ground/LapCP1"] = {
		"tile_type": MapEnums.ETileType.TILE_GROUND,
		"is_lap_ground": true,
		"extra_s16": 1,
	}
	id_to_name[63] = "Tile16_Ground/LapCP1"

	ctx.tile_info_by_name["Tile16_Ground/LapCP2"] = {
		"tile_type": MapEnums.ETileType.TILE_GROUND,
		"is_lap_ground": true,
		"extra_s16": 2,
	}
	id_to_name[64] = "Tile16_Ground/LapCP2"

	ctx.tile_info_by_name["TileSquare_Ground/SquareGroundGBB01"] = {
		"tile_type": MapEnums.ETileType.TILE_GROUND,
		"width_tiles": 2,
		"height_tiles": 2,
		"extra_s16": 3,
	}
	id_to_name[65] = "TileSquare_Ground/SquareGroundGBB01"

	ctx.tile_info_by_name["TileRPG_Ground/Entrance01"] = {
		"tile_type": MapEnums.ETileType.TILE_GROUND,
	}
	id_to_name[66] = "TileRPG_Ground/Entrance01"

	var grid: Array = _make_empty_grid(11, 9)
	# BigHouse2x2 anchored at bottom-left (2, 3) -> spans cols [2,3] x rows [2,3]
	grid[3][2]["object"] = 60
	# BigBlocked2x2 anchored at bottom-left (0, 8) -> spans cols [0,1] x rows [7,8]
	grid[8][0]["ground"] = 61
	# BigWater2x2 anchored at bottom-left (5, 7) -> spans cols [5,6] x rows [6,7]
	grid[7][5]["ground"] = 62
	# Lap checkpoints: CP1 at (1, 1) and (2, 1); CP2 at (3, 1)
	grid[1][1]["ground"] = 63
	grid[1][2]["ground"] = 63
	grid[1][3]["ground"] = 64
	# SquareGroundGBB01 anchored at (8, 5) -> spans cols [8,9] x rows [4,5]
	grid[5][8]["ground"] = 65
	# Entrance01 at (9, 1)
	grid[1][9]["ground"] = 66
	# ArmyTent01 at (7, 2) (open Left/Right only) and Line01 at (8, 2) (cannot enter from any dir)
	grid[2][7]["object"] = 31
	grid[2][8]["object"] = 33

	var map_data: Dictionary = {
		"cols": 11,
		"rows": 9,
		"spawns": [[0, 0], [6, 6]],
		"grid": grid,
	}
	var mc: MatchController = MatchController.new(ctx)
	mc.load_map(map_data, id_to_name, "RemainingTileInfoMap", 1, 99)

	# A. Multi-tile TILE_STATIC footprint expansion & blast resolution (sub_7291C1)
	_check(mc.tile_grid.is_solid_blocked(2, 3), "2x2 static anchor (2,3) is solid blocked", failures)
	_check(mc.tile_grid.is_solid_blocked(3, 3), "2x2 static right cell (3,3) is solid blocked", failures)
	_check(mc.tile_grid.is_solid_blocked(2, 2), "2x2 static upper-left cell (2,2) is solid blocked", failures)
	_check(mc.tile_grid.is_solid_blocked(3, 2), "2x2 static upper-right cell (3,2) is solid blocked", failures)
	_check(mc.tile_grid.get_static_anchor(3, 2) == Vector2i(2, 3), "Covered cell (3,2) resolves to static anchor (2,3)", failures)
	_check(mc.static_tiles.has(Vector2i(2, 3)) and not mc.static_tiles.has(Vector2i(3, 2)), "Multi-tile static creates only 1 GOTileStatic at anchor without duplicating sprites", failures)
	var big_house: GOTileStatic = mc.static_tiles.get(Vector2i(2, 3), null) as GOTileStatic
	_check(big_house != null and big_house.tile_param_a == 2 and big_house.tile_param_b == 2, "BigHouse2x2 stores width=2, height=2", failures)
	# Blast from (4, 2) hits covered upper-right cell (3, 2) -> transforms anchor (2, 3) to Aft05
	var p1: GOBomber = mc.bombers[0]
	p1.set_pos(TileGrid.grid_to_pixel_anchor(4, 2).x, TileGrid.grid_to_pixel_anchor(4, 2).y)
	_check(mc.try_place_bomb(0), "Placed bomb at (4,2) next to 2x2 static covered cell (3,2)", failures)
	mc.bombs[0].fuse_timer = 1
	mc._step_bombs()
	_check(big_house.template_name == "Tile15_Static/Aft05", "Blast hitting covered cell (3,2) transforms anchor BigHouse2x2 to Tile15_Static/Aft05", failures)

	# B. Multi-tile TILE_GROUND footprint propagation
	_check(mc.tile_grid.is_ground_blocked(0, 8) and mc.tile_grid.is_ground_blocked(1, 7), "2x2 blocked ground propagates ground_blocked across [0..1]x[7..8]", failures)
	_check(mc.tile_grid.is_water_ground_tile(5, 7) and mc.tile_grid.is_water_ground_tile(6, 6), "2x2 water ground propagates is_water_ground across [5..6]x[6..7]", failures)

	# C. Water-ground dive stealth (sub_599864 + sub_5BFE05)
	var enemy: GOBomber = mc.bombers[1]
	enemy.team_color = GameplayEnums.ETeamColor.TEAM_BLUE
	p1.team_color = GameplayEnums.ETeamColor.TEAM_RED
	enemy.set_pos(TileGrid.grid_to_pixel_anchor(6, 6).x, TileGrid.grid_to_pixel_anchor(6, 6).y)
	_check(mc.is_bomber_on_water_ground(1), "Enemy on covered water cell (6,6) detected as on water ground", failures)
	_check(not mc.is_bomber_water_stealth(1) and absf(mc.get_bomber_water_visibility_alpha(1) - 1.0) < 0.001, "Non-diving bomber on water ground is fully visible", failures)
	enemy.buff_timers["dive"] = 30
	_check(mc.is_bomber_water_stealth(1), "Diving unmounted enemy on water ground enters water stealth", failures)
	_check(mc.is_bomber_hidden_from_local_viewer(1) and absf(mc.get_bomber_water_visibility_alpha(1) - 0.0) < 0.001, "Diving enemy on water ground is hidden from local viewer (alpha=0)", failures)
	enemy.is_mounted_ship = true
	_check(not mc.is_bomber_water_stealth(1) and not mc.is_bomber_hidden_from_local_viewer(1), "Mounted diving bomber on water ground is NOT hidden (sub_58D4DA check)", failures)
	enemy.is_mounted_ship = false
	p1.set_pos(TileGrid.grid_to_pixel_anchor(5, 7).x, TileGrid.grid_to_pixel_anchor(5, 7).y)
	p1.buff_timers["dive"] = 30
	_check(mc.is_bomber_water_stealth(0) and not mc.is_bomber_hidden_from_local_viewer(0), "Local/ally diving bomber on water ground stays visible to self/allies", failures)
	_check(absf(mc.get_bomber_water_visibility_alpha(0) - (128.0 / 255.0)) < 0.001, "Local/ally diving bomber on water ground uses 128/255 alpha", failures)
	p1.buff_timers["dive"] = 0

	# D. Ground subclass factory (sub_72E942): GOTileLap checkpoint progression, GOTileGBB, GOTileEntrance
	var cp1_a: GOTileLap = mc.ground_tiles.get(Vector2i(1, 1), null) as GOTileLap
	var cp1_b: GOTileLap = mc.ground_tiles.get(Vector2i(2, 1), null) as GOTileLap
	var cp2: GOTileLap = mc.ground_tiles.get(Vector2i(3, 1), null) as GOTileLap
	_check(cp1_a != null and cp1_b != null and cp2 != null, "GOTileLap instantiated for CP1 and CP2 tiles", failures)
	# Stepping on CP2 out of order should NOT advance progress
	p1.set_pos(TileGrid.grid_to_pixel_anchor(3, 1).x, TileGrid.grid_to_pixel_anchor(3, 1).y)
	mc._prepare_special_floor_movement(0)
	_check(int(mc.bomber_stats[0].get("lap_checkpoint_progress", 0)) == 0, "Stepping on CP2 before CP1 does not advance lap progress", failures)
	# Step on CP1 -> progress=1, cp1_b cleared (state 4), cp2 triggered (lap_mask=1)
	p1.set_pos(TileGrid.grid_to_pixel_anchor(1, 1).x, TileGrid.grid_to_pixel_anchor(1, 1).y)
	mc._prepare_special_floor_movement(0)
	_check(int(mc.bomber_stats[0].get("lap_checkpoint_progress", 0)) == 1, "Stepping on CP1 advances lap_checkpoint_progress to 1", failures)
	_check(cp1_b.get_state() == 4, "Sibling CP1 tile receives clear_slot (state 4)", failures)
	_check(cp2.lap_mask == 1 and cp2.slot_count_0 == 1, "CP2 receives trigger_slot for slot 0 after CP1", failures)
	# Step on CP2 -> completes lap 1, progress resets to 0, CP1 triggered
	p1.set_pos(TileGrid.grid_to_pixel_anchor(3, 1).x, TileGrid.grid_to_pixel_anchor(3, 1).y)
	mc._prepare_special_floor_movement(0)
	_check(int(mc.bomber_stats[0].get("laps_completed", 0)) == 1 and int(mc.bomber_stats[0].get("lap_checkpoint_progress", -1)) == 0, "Stepping on final CP2 completes lap 1 and resets progress to 0", failures)
	_check(cp1_a.lap_mask == 1 and cp1_b.lap_mask == 1, "Lap wrap triggers CP1 tiles for next lap", failures)

	# GOTileGBB multi-tile lookup
	var gbb_anchor: GOTileGBB = mc.get_gbb_tile_at(8, 5)
	var gbb_covered: GOTileGBB = mc.get_gbb_tile_at(9, 4)
	_check(gbb_anchor != null and gbb_anchor == gbb_covered and gbb_anchor.pad_index == 3 and gbb_anchor.get_gbb_active_flag() == 1, "SquareGroundGBB01 instantiates GOTileGBB (pad_index=3) and resolves across 2x2 footprint", failures)

	# GOTileEntrance activation on monster clear (sub_5BF0C6)
	var ent: GOTileEntrance = mc.ground_tiles.get(Vector2i(9, 1), null) as GOTileEntrance
	_check(ent != null and ent.get_state() == 0, "Entrance01 instantiates GOTileEntrance in closed state 0", failures)
	var mon := GONpcObject.new(1, "TestSlime", 1, 2.0, false)
	mc.spawn_monster_encounter(mon, 7, 1)
	_check(ent.get_state() == 0, "Entrance01 remains closed while monster is alive", failures)
	mon.take_damage(1)
	mc._step_monsters()
	_check(ent.get_state() == 1, "Entrance01 activates to state 1 when all PvE monsters are defeated", failures)

	# E. PvE Monster TILE_PASSABLE directional gating (sub_95E8C8)
	var strat := NpcCollideStrategy.new()
	_check(not strat.can_move_between_cells(mc.tile_grid, 7, 1, 7, 2, GOBomberBase.DIR_DOWN, false, mc.passable_tiles), "Monster blocked from entering ArmyTent01 from TOP (DIR_DOWN)", failures)
	_check(strat.can_move_between_cells(mc.tile_grid, 6, 2, 7, 2, GOBomberBase.DIR_RIGHT, false, mc.passable_tiles), "Monster allowed to enter ArmyTent01 from LEFT (DIR_RIGHT)", failures)
	_check(not strat.can_move_between_cells(mc.tile_grid, 7, 2, 8, 2, GOBomberBase.DIR_RIGHT, false, mc.passable_tiles), "Monster blocked from entering Line01 (pass_in_mask=[0,0,0,0])", failures)

	# F. MapObjToTileInfo.get_tile_info_attr_5ca183 helper
	_check(MapObjToTileInfo.get_tile_info_attr_5ca183(ctx.tile_info_by_name["Tile15_Static/BigHouse2x2"]) == 7, "sub_5CA183 helper returns static_flag_12 for TILE_STATIC", failures)
	_check(MapObjToTileInfo.get_tile_info_attr_5ca183({"tile_type": MapEnums.ETileType.TILE_PASSABLE, "pass_extra_28": 42}) == 42, "sub_5CA183 helper returns pass_extra_28 for TILE_PASSABLE", failures)
	_check(MapObjToTileInfo.get_tile_info_attr_5ca183({"tile_type": MapEnums.ETileType.TILE_GROUND}) == 0, "sub_5CA183 helper returns 0 for other tile types", failures)


