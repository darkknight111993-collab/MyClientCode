extends SceneTree

const GOLDEN_PATH := "res://tests/golden/sub_797f6a.json"


func _init() -> void:
	var f := FileAccess.open(GOLDEN_PATH, FileAccess.READ)
	if f == null:
		push_error("Cannot open golden file: %s" % GOLDEN_PATH)
		quit(2)
		return
	var data = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(data) != TYPE_DICTIONARY:
		push_error("Invalid golden JSON")
		quit(2)
		return

	var failures: int = 0
	var cases: Array = data.get("cases", [])
	for c_var in cases:
		var c: Dictionary = c_var
		var name: String = str(c["name"])
		var inp: Dictionary = c["input"]
		var exp: Dictionary = c["actual"]
		var g_size: Array = inp["grid"]
		var w: int = int(g_size[0])
		var h: int = int(g_size[1])

		var grid := GridMan.new(w, h)
		var tiles_init: Dictionary = inp.get("tiles_init", {})
		for key_var in tiles_init.keys():
			var parts := str(key_var).split(",")
			var pos := Vector2i(int(parts[0]), int(parts[1]))
			var t: Dictionary = tiles_init[key_var]
			grid.set_cell_block(pos, int(t.get("tile_type", 0)), int(t.get("block_hp", 0)))
			if t.has("pass_flags"):
				grid.cell_pass_flags[grid.cell_index(pos.x, pos.y)] = int(t["pass_flags"])

		var bombs_init: Array = inp.get("bombs_init", [])
		for i: int in range(bombs_init.size()):
			var b: Dictionary = bombs_init[i]
			var bx: int = int(b["x"])
			var by: int = int(b["y"])
			grid.active_bombs.append({
				"x": bx,
				"y": by,
				"owner_id": 0,
				"bomb_id": int(b["id"]),
				"explode_tick": 0,
				"power": int(b["power"]),
			})
			grid.bomb_at[grid.cell_index(bx, by)] = i + 1

		for sp_var in inp.get("special_set_xy", []):
			var sp: Array = sp_var
			grid.set_linked_cell(Vector2i(int(sp[0]), int(sp[1])), true)

		var start_arr: Array = inp["start_xy"]
		var out_set: Dictionary = {}
		var blast_tag: int = int(inp["blast_tag"])
		grid.propagate_blast_ray(
			Vector2i(int(start_arr[0]), int(start_arr[1])),
			int(inp["remain_steps"]),
			int(inp["dir"]),
			blast_tag,
			out_set
		)

		var blasted: Array = []
		var rem_blocks: Array = []
		var rem_bombs: Array = []
		for y: int in range(h):
			for x: int in range(w):
				var idx: int = grid.cell_index(x, y)
				if grid.last_blast_tick[idx] == blast_tag:
					blasted.append([x, y])
				var bk: int = grid.block_kind[idx]
				if bk in [1, 2, 3, 4]:
					rem_blocks.append({"xy": [x, y], "tile_type": bk})
				if grid.bomb_at[idx] != 0:
					rem_bombs.append([x, y])

		var out_cells: Array = []
		for v in out_set.keys():
			var p: Vector2i = v as Vector2i
			out_cells.append([p.x, p.y])
		out_cells.sort_custom(func(a: Array, b: Array) -> bool:
			return int(a[1]) < int(b[1]) if int(a[1]) != int(b[1]) else int(a[0]) < int(b[0])
		)

		var ok: bool = true
		var diffs: Array[String] = []
		var exp_blasted: Array = _norm_xy_list(exp["blasted_cells"])
		var exp_out: Array = _norm_xy_list(exp["out_set_cells"])
		var exp_blocks: Array = _norm_blocks(exp["remaining_blocks"])
		var exp_bombs: Array = _norm_xy_list(exp["remaining_bombs"])
		if blasted != exp_blasted:
			ok = false
			diffs.append("blasted_cells exp=%s act=%s" % [str(exp_blasted), str(blasted)])
		if out_cells != exp_out:
			ok = false
			diffs.append("out_set_cells exp=%s act=%s" % [str(exp_out), str(out_cells)])
		if rem_blocks != exp_blocks:
			ok = false
			diffs.append("remaining_blocks exp=%s act=%s" % [str(exp_blocks), str(rem_blocks)])
		if rem_bombs != exp_bombs:
			ok = false
			diffs.append("remaining_bombs exp=%s act=%s" % [str(exp_bombs), str(rem_bombs)])

		if ok:
			print("PASS %s" % name)
		else:
			failures += 1
			print("FAIL %s: %s" % [name, "; ".join(diffs)])

	if failures > 0:
		print("PARITY FAILED: %d/%d cases failed" % [failures, cases.size()])
		quit(1)
	else:
		print("PARITY PASSED: %d/%d cases" % [cases.size(), cases.size()])
		quit(0)


func _norm_xy_list(items: Array) -> Array:
	var out: Array = []
	for p_var in items:
		var p: Array = p_var
		out.append([int(p[0]), int(p[1])])
	return out


func _norm_blocks(items: Array) -> Array:
	var out: Array = []
	for b_var in items:
		var b: Dictionary = b_var
		var p: Array = b["xy"]
		out.append({"xy": [int(p[0]), int(p[1])], "tile_type": int(b["tile_type"])})
	return out
