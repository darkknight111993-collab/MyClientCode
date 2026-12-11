# @orig_class: CComponentAddOnSpecialTile
class_name TestComponentAddOnSpecialTile
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_ctor_and_empty_step()
	_test_type1_one_shot_capture()
	_test_type2_dedup_track()
	_test_view_adapter_headless()
	return _failures


func _test_ctor_and_empty_step() -> void:
	var c := ComponentAddOnSpecialTile.new()
	_expect_eq(c.component_id, 5, "ctor.component_id")
	_expect_eq(c.type1_triggered.size(), 8, "ctor.type1_size")
	_expect_eq(c.team_elapsed_ms.size(), 8, "ctor.team_elapsed_ms_size")
	_expect_eq(c.type2_visited_ids.size(), 8, "ctor.type2_size")
	_expect_eq(c.step([], 0).is_empty(), true, "step.empty_returns_empty")


func _test_type1_one_shot_capture() -> void:
	var c := ComponentAddOnSpecialTile.new()
	c.on_init([{"type": 1, "id": 10, "row": 1, "col": 2}])
	var mock_now: Array[int] = [1000]
	var clock := GameClock.new(func() -> int: return mock_now[0])
	clock.start_clock(60000, 0)
	mock_now[0] = 13345 # elapsed_ms = 12345
	var bombers: Array = [{"slot_id": 0, "team": 2, "pos": Vector2i(90, 55)}]

	var pkts1: Array[Dictionary] = c.step(bombers, clock)
	_expect_eq(pkts1.size(), 1, "type1.first_emits_1")
	_expect_eq(pkts1[0].get("opcode", -1), 215, "type1.opcode_215")
	_expect_eq(pkts1[0].get("subcode", -1), 0, "type1.subcode_0")
	_expect_eq(pkts1[0].get("slot_id", -1), 0, "type1.slot_0")
	_expect_eq(pkts1[0].get("elapsed_ms", -1), 12345, "type1.elapsed_ms_12345")
	_expect_eq(c.type1_triggered[0], true, "type1.marks_triggered")
	_expect_eq(c.team_elapsed_ms[2], 12345, "type1.stores_team_elapsed_ms")

	# Second step at same grid cell emits nothing
	var pkts2: Array[Dictionary] = c.step(bombers, 15000)
	_expect_eq(pkts2.size(), 0, "type1.second_emits_0")


func _test_type2_dedup_track() -> void:
	var c := ComponentAddOnSpecialTile.new()
	c.on_init([
		{"type": 2, "id": 7, "row": 1, "col": 2},
		{"type": 2, "id": 8, "row": 1, "col": 3},
	])
	var b := GameObject.new()
	b.set_pos(90, 50) # row=1, col=2

	var pkts1: Array[Dictionary] = c.step([b], 500)
	_expect_eq(pkts1.size(), 1, "type2.first_emits_1")
	_expect_eq(pkts1[0].get("opcode", -1), 215, "type2.opcode_215")
	_expect_eq(pkts1[0].get("subcode", -1), 1, "type2.subcode_1")
	_expect_eq(pkts1[0].get("tile_id", -1), 7, "type2.tile_id_7")
	_expect_eq(pkts1[0].get("grid_row", -1), 1, "type2.grid_row_1")
	_expect_eq(pkts1[0].get("grid_col", -1), 2, "type2.grid_col_2")

	# Repeated step at same tile_id=7 emits nothing
	var pkts2: Array[Dictionary] = c.step([b], 600)
	_expect_eq(pkts2.size(), 0, "type2.dedup_tile7")

	# Entering new tile_id=8 at row=1, col=3 emits once
	b.set_pos(130, 50)
	var pkts3: Array[Dictionary] = c.step([b], 700)
	_expect_eq(pkts3.size(), 1, "type2.new_tile8_emits_1")
	_expect_eq(pkts3[0].get("tile_id", -1), 8, "type2.tile_id_8")
	_expect_eq(pkts3[0].get("grid_row", -1), 1, "type2.grid_row_1_tile8")
	_expect_eq(pkts3[0].get("grid_col", -1), 3, "type2.grid_col_3_tile8")


func _test_view_adapter_headless() -> void:
	var comp := ComponentAddOnSpecialTile.new()
	comp.team_elapsed_ms[0] = 65123 # 01:05.12
	comp.team_elapsed_ms[1] = 3450  # 00:03.45
	_expect_eq(ComponentAddOnSpecialTileView.BADGE_SPRITES[3], "bnbolympic/olympic_Count_Left_Back", "view.badge_left")
	_expect_eq(ComponentAddOnSpecialTileView.BADGE_SPRITES[4], "bnbolympic/olympic_Count_Right_Back", "view.badge_right")

	var view := ComponentAddOnSpecialTileView.new()
	view._ready()
	view.bind(comp, null, ComponentAddOnSpecialTile.OLYMPIC_MODE_A)
	_expect_eq(view.visible, true, "view.visible_mode_131")
	_expect_eq(view._left_label.text, "01:05.12", "view.left_timer_mm_ss_cc")
	_expect_eq(view._right_label.text, "00:03.45", "view.right_timer_mm_ss_cc")

	view.sync_hud(ComponentAddOnSpecialTile.OLYMPIC_MODE_B)
	_expect_eq(view.visible, true, "view.visible_mode_134")

	view.sync_hud(0)
	_expect_eq(view.visible, false, "view.hidden_non_olympic")
	view.free()
