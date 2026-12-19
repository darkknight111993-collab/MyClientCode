# @orig_class: CAIBattleUtil
# @status: done
class_name AIBattleUtil
extends RefCounted


# @orig_method: 0x00970241 CAIBattleUtil::ManhattanDist
static func manhattan_dist(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)


# @orig_method: 0x0156A641 CAIBattleUtil::DirectionBetween
static func direction_between(from_cell: Vector2i, to_cell: Vector2i) -> int:
	var dx: int = to_cell.x - from_cell.x
	var dy: int = to_cell.y - from_cell.y
	if dx == 0 and dy == 0:
		return -1
	if absi(dx) >= absi(dy):
		return GOBomberBase.DIR_LEFT if dx < 0 else GOBomberBase.DIR_RIGHT
	return GOBomberBase.DIR_UP if dy < 0 else GOBomberBase.DIR_DOWN


static func is_in_blast_line(cell: Vector2i, bomb_cell: Vector2i, power: int, grid: TileGrid = null) -> bool:
	if cell == bomb_cell:
		return true
	if cell.x != bomb_cell.x and cell.y != bomb_cell.y:
		return false
	var dist: int = manhattan_dist(cell, bomb_cell)
	if dist > maxi(power, 1):
		return false
	if grid == null:
		return true
	var step_x: int = signi(cell.x - bomb_cell.x)
	var step_y: int = signi(cell.y - bomb_cell.y)
	for s in range(1, dist):
		var cx: int = bomb_cell.x + step_x * s
		var cy: int = bomb_cell.y + step_y * s
		if grid.is_solid_blocked(cx, cy) or grid.is_box_blocked(cx, cy):
			return false
	return true


static func _collect_bomb_blast_cells(bc: Vector2i, reach: int, grid: TileGrid) -> Array[Vector2i]:
	var cells: Array[Vector2i] = [bc]
	for d in range(4):
		var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[d]
		for s in range(1, reach + 1):
			var nc: int = bc.x + delta.x * s
			var nr: int = bc.y + delta.y * s
			if grid != null and not grid.is_in_bounds(nc, nr):
				break
			if grid != null and grid.is_solid_blocked(nc, nr):
				break
			cells.append(Vector2i(nc, nr))
			if grid != null and grid.is_box_blocked(nc, nr):
				break
	return cells


# @orig_method: 0x0079A241 CGridMan::SimDangerMap / 0x00793DC7 sub_793DC7
static func build_danger_map(
	bombs: Array[GOBomb],
	blasts: Array[Dictionary],
	grid: TileGrid,
	cur_tick: int = 0,
	bomb_fuses: Array = []
) -> Dictionary:
	var threatened: Dictionary = {}
	var fire_end_tick: Dictionary = {}
	var explode_tick: Dictionary = {}
	var bomb_cells: Dictionary = {}

	for bl: Dictionary in blasts:
		var bc := Vector2i(int(bl.get("col", -1)), int(bl.get("row", -1)))
		if bc.x < 0 or bc.y < 0:
			continue
		threatened[bc] = true
		var end_t: int = cur_tick + maxi(int(bl.get("ttl", 1)), 1)
		if not fire_end_tick.has(bc) or end_t > int(fire_end_tick[bc]):
			fire_end_tick[bc] = end_t

	var entries: Array[Dictionary] = []
	for i in range(bombs.size()):
		var bomb: GOBomb = bombs[i]
		if bomb == null or not bomb.is_valid:
			continue
		var bc := Vector2i(bomb.grid_col, bomb.grid_row)
		bomb_cells[bc] = true
		var fuse_rem: int = int(bomb_fuses[i]) if i < bomb_fuses.size() else 90
		if bomb.detonation_pending:
			fuse_rem = 0
		var det_t: int = cur_tick + maxi(fuse_rem, 0)
		if fire_end_tick.has(bc):
			det_t = cur_tick
		var is_moving_bomb: bool = (
			bomb.slide_state != GOBomb.SLIDE_IDLE
			and bomb.slide_state != GOBomb.SLIDE_LANDED
		)
		var ray_cells: Array[Vector2i] = []
		if is_moving_bomb:
			ray_cells.append(bc)
		else:
			ray_cells = _collect_bomb_blast_cells(bc, maxi(bomb.power, 1), grid)
		entries.append({
			"cell": bc,
			"explode_tick": det_t,
			"cells": ray_cells,
		})

	# Fixed-point chain reaction propagation: if bomb B lies in bomb A's blast ray, B detonates no later than A.
	var changed: bool = true
	var guard: int = 0
	while changed and guard < entries.size() + 2:
		changed = false
		guard += 1
		for a_idx in range(entries.size()):
			var ea: Dictionary = entries[a_idx]
			var ta: int = int(ea["explode_tick"])
			var ca: Array = ea["cells"] as Array
			for b_idx in range(entries.size()):
				if a_idx == b_idx:
					continue
				var eb: Dictionary = entries[b_idx]
				var tb: int = int(eb["explode_tick"])
				if ta < tb and ca.has(eb["cell"]):
					eb["explode_tick"] = ta
					changed = true

	for e: Dictionary in entries:
		var det_t: int = int(e["explode_tick"])
		for c_v in (e["cells"] as Array):
			var c: Vector2i = c_v as Vector2i
			threatened[c] = true
			if not explode_tick.has(c) or det_t < int(explode_tick[c]):
				explode_tick[c] = det_t

	return {
		"threatened": threatened,
		"fire_end_tick": fire_end_tick,
		"explode_tick": explode_tick,
		"bomb_cells": bomb_cells,
	}


static func build_threat_set(bombs: Array[GOBomb], blasts: Array[Dictionary], grid: TileGrid) -> Dictionary:
	return build_danger_map(bombs, blasts, grid, 0, [])["threatened"] as Dictionary


# ==============================================================================
# Authentic ca.exe AI Battle Season Rosters (sub_96F4AE), Event NPC Classifiers
# (sub_970EBC / CGOAIBattleBomber), and 8-Slot Stat Tables (sub_96D11F)
# ==============================================================================

const SEASON_CLASSIC_0: int = 0
const SEASON_CLASSIC_1: int = 1
const SEASON_GIRL_IDOL: int = 2
const SEASON_BOY_IDOL: int = 3

# Exact selectable AI Battle NPC IDs per season (sub_96F4AE + sub_5E86FC + dword_E34048).
# NOTE: 24 (N05), 25 (N06), 26 (N07 DarkHero), 27 (N08 FortuneStar),
#       36 (N17 FatStalker), 37 (N18 FighterOfLegend), 38 (N19 WhiteAngel),
#       39 (C15 Santa) are NEVER selectable here — they are Event NPCs / CAHero bosses.
const SEASON_SELECTABLE_NPCS: Dictionary = {
	SEASON_CLASSIC_0: [20, 21, 22, 23],
	SEASON_CLASSIC_1: [20, 21, 22, 23],
	SEASON_GIRL_IDOL: [28, 29, 30, 31],
	SEASON_BOY_IDOL: [32, 33, 34, 35],
}

# Exact point-threshold unlock lineups from sub_96F4AE (ca_part2.c:247299..247430).
const SEASON_UNLOCK_TIERS: Dictionary = {
	SEASON_CLASSIC_0: [
		{"min_score": 0, "lineup": [20, 21, 20, 21]},
		{"min_score": 1500, "lineup": [20, 21, 22, 21]},
		{"min_score": 2500, "lineup": [20, 21, 22, 23]},
	],
	SEASON_CLASSIC_1: [
		{"min_score": 0, "lineup": [20, 21, 20, 21]},
		{"min_score": 500, "lineup": [20, 21, 22, 21]},
		{"min_score": 1000, "lineup": [20, 21, 22, 23]},
	],
	SEASON_GIRL_IDOL: [
		{"min_score": 0, "lineup": [28, 28, 28, 28]},
		{"min_score": 30, "lineup": [28, 29, 28, 29]},
		{"min_score": 230, "lineup": [28, 29, 30, 29]},
		{"min_score": 730, "lineup": [28, 29, 30, 31]},
	],
	SEASON_BOY_IDOL: [
		{"min_score": 0, "lineup": [32, 32, 32, 32]},
		{"min_score": 400, "lineup": [32, 33, 32, 33]},
		{"min_score": 1000, "lineup": [32, 33, 34, 33]},
		{"min_score": 2000, "lineup": [32, 33, 34, 35]},
	],
}

# Exact 8-slot stat table from sub_96D11F (ca_part2.c:246061..246868).
# Each entry is [speed, power, bombs] matching sub_75864B(buf, speed, power, bombs)
# as read by CGOAIBattleBomber (ca_part1.c:738456..738469):
#   slot 0   -> init stats override when ai_level == 0
#   slot 1..7 -> max stats override for ai_level == 0..6
const AI_BATTLE_STAT_TABLE: Dictionary = {
	20: [[3, 1, 1], [4, 2, 1], [6, 5, 5], [7, 6, 7], [8, 8, 9], [9, 9, 10], [9, 9, 10], [7, 6, 6]],
	21: [[3, 2, 1], [3, 3, 1], [6, 5, 5], [7, 6, 7], [8, 8, 8], [9, 9, 10], [9, 9, 10], [7, 6, 6]],
	22: [[3, 1, 1], [4, 2, 1], [7, 5, 5], [8, 6, 6], [9, 7, 8], [9, 9, 10], [9, 9, 10], [8, 6, 5]],
	23: [[3, 2, 1], [3, 3, 1], [6, 5, 6], [7, 6, 8], [8, 7, 9], [9, 8, 10], [9, 8, 10], [7, 6, 7]],
	24: [[6, 3, 3], [9, 7, 9], [9, 7, 9], [9, 7, 9], [9, 7, 9], [9, 7, 9], [9, 7, 9], [9, 7, 9]],
	25: [[6, 3, 3], [9, 7, 9], [9, 7, 9], [9, 7, 9], [9, 7, 9], [9, 7, 9], [9, 7, 9], [9, 7, 9]],
	26: [[7, 3, 3], [10, 10, 10], [10, 10, 10], [10, 10, 10], [10, 10, 10], [10, 10, 10], [10, 10, 10], [10, 10, 10]],
	27: [[6, 3, 3], [9, 7, 9], [9, 7, 9], [9, 7, 9], [9, 7, 9], [9, 7, 9], [9, 7, 9], [9, 7, 9]],
	28: [[3, 1, 1], [4, 2, 1], [6, 5, 5], [7, 6, 7], [8, 8, 9], [9, 9, 10], [9, 9, 10], [7, 6, 6]],
	29: [[3, 2, 1], [3, 3, 1], [6, 5, 5], [7, 6, 7], [8, 8, 8], [9, 9, 10], [9, 9, 10], [7, 6, 6]],
	30: [[3, 1, 1], [4, 2, 1], [7, 5, 5], [8, 6, 6], [9, 7, 8], [9, 9, 10], [9, 9, 10], [8, 6, 5]],
	31: [[3, 2, 1], [3, 3, 1], [6, 5, 6], [7, 6, 8], [8, 7, 9], [9, 8, 10], [9, 8, 10], [7, 6, 7]],
	32: [[3, 1, 1], [4, 2, 1], [6, 5, 5], [7, 6, 7], [8, 8, 9], [9, 9, 10], [9, 9, 10], [7, 6, 6]],
	33: [[3, 2, 1], [3, 3, 1], [6, 5, 5], [7, 6, 7], [8, 8, 8], [9, 9, 10], [9, 9, 10], [7, 6, 6]],
	34: [[3, 1, 1], [4, 2, 1], [7, 5, 5], [8, 6, 6], [9, 7, 8], [9, 9, 10], [9, 9, 10], [8, 6, 5]],
	35: [[3, 2, 1], [3, 3, 1], [6, 5, 6], [7, 6, 8], [8, 7, 9], [9, 8, 10], [9, 8, 10], [7, 6, 7]],
	36: [[3, 2, 1], [3, 3, 1], [6, 5, 5], [7, 6, 7], [8, 8, 8], [9, 9, 10], [9, 9, 10], [7, 6, 6]],
	37: [[5, 2, 2], [9, 8, 9], [9, 8, 9], [9, 8, 9], [9, 8, 9], [9, 8, 9], [9, 8, 9], [9, 8, 9]],
	38: [[7, 3, 3], [10, 10, 10], [10, 10, 10], [10, 10, 10], [10, 10, 10], [10, 10, 10], [10, 10, 10], [10, 10, 10]],
	39: [[3, 2, 1], [3, 3, 1], [6, 5, 5], [7, 6, 7], [8, 8, 8], [9, 9, 10], [9, 9, 10], [7, 6, 6]],
}


# @orig_method: 0x0096F4AE CAIBattleUtil::InitSeasonConfig
static func get_season_selectable_npcs(season: int) -> Array[int]:
	var s: int = clampi(season, SEASON_CLASSIC_0, SEASON_BOY_IDOL)
	var raw: Array = SEASON_SELECTABLE_NPCS.get(s, [20, 21, 22, 23])
	var out: Array[int] = []
	for cid in raw:
		out.append(int(cid))
	return out


# @orig_method: 0x0096F4AE CAIBattleUtil::GetSeasonLineupForScore
static func get_season_unlock_lineup(season: int, score: int = 9999) -> Array[int]:
	var s: int = clampi(season, SEASON_CLASSIC_0, SEASON_BOY_IDOL)
	var tiers: Array = SEASON_UNLOCK_TIERS.get(s, [])
	var chosen: Array = [20, 21, 22, 23]
	for entry in tiers:
		if score >= int((entry as Dictionary).get("min_score", 0)):
			chosen = (entry as Dictionary).get("lineup", chosen)
	var out: Array[int] = []
	for cid in chosen:
		out.append(int(cid))
	return out


# @orig_method: 0x00970EBC IsEventNpcSpecialEntrance
# Original check: (id >= 24 && id <= 25) || ((id == 26 || id == 27 || id == 37) && !is_special_region)
# Triggers 75-tick STATE_START entrance (ca_part1.c:738319) and Event-NPC AI timer sub_788816 (ca_part1.c:750056).
static func is_special_entrance_event_npc(char_id: int) -> bool:
	return char_id == 24 or char_id == 25 or char_id == 26 or char_id == 27 or char_id == 37


# Original AI Battle Season 2 surprise Event NPCs (ca_part1.c:735378..735384, 738406, 750056):
#   36 = N17 FatStalker (Mèo Ú / Stalker, triggers AIGoalAvoidStalker & CGOAIBattleStartStalker)
#   39 = C15 Santa (EventNpcSanta, triggers aGameSantaimg & CGOAIBattleStartStalker)
static func is_season2_stalker_or_santa(char_id: int) -> bool:
	return char_id == 36 or char_id == 39


# Original core non-selectable Event NPCs with exclusive Hurrah state 15 (ca_part1.c:241530, 617823)
# and state-0 reset override (ca_part1.c:738654).
static func is_original_event_npc(char_id: int) -> bool:
	return char_id == 24 or char_id == 25


static func is_ai_battle_girl_idol(char_id: int) -> bool:
	return char_id >= 28 and char_id <= 31


static func is_ai_battle_boy_idol(char_id: int) -> bool:
	return char_id >= 32 and char_id <= 35


static func is_selectable_ai_battle_npc(char_id: int) -> bool:
	return (char_id >= 20 and char_id <= 23) or (char_id >= 28 and char_id <= 35)


# @orig_method: 0x0096D11F GetAIBattleNpcStatsTable
static func get_ai_battle_level_stats(char_id: int, ai_level: int) -> Dictionary:
	if not AI_BATTLE_STAT_TABLE.has(char_id):
		return {}
	var table: Array = AI_BATTLE_STAT_TABLE[char_id]
	var lv: int = clampi(ai_level, 0, 6)
	var init_slot: Array = table[0]
	var max_slot: Array = table[lv + 1]
	return {
		"speed_init": int(init_slot[0]),
		"power_init": int(init_slot[1]),
		"bombs_init": int(init_slot[2]),
		"speed_max": int(max_slot[0]),
		"power_max": int(max_slot[1]),
		"bombs_max": int(max_slot[2]),
	}


# Exact AI level badge mapping from sub_96EF69 (0x00E54644) / CAIBattleClientUtil::sub_67AAA4.
# UI levels 1..5 map to indices 0..4 -> [3, 10, 52, 109, 163].
const AI_LEVEL_BADGE_MAP: Array[int] = [3, 10, 52, 109, 163, 226, 43]


# @orig_method: 0x0067AAA4 CAIBattleClientUtil::GetAIBattleLevelBadge / 0x0096EF69 sub_96EF69
static func get_ai_level_badge_value(p_ai_level: int) -> int:
	var idx: int = clampi(p_ai_level - 1, 0, mini(4, AI_LEVEL_BADGE_MAP.size() - 1))
	return AI_LEVEL_BADGE_MAP[idx]


# @orig_method: 0x00786A14 CGOAIBattleBomber::ApplyAIBattleStats
static func apply_ai_battle_stat_override(base_stats: Dictionary, char_id: int, ai_level: int) -> Dictionary:
	var out: Dictionary = base_stats.duplicate()
	var table_stats: Dictionary = get_ai_battle_level_stats(char_id, ai_level)
	if table_stats.is_empty():
		return out
	var lv: int = clampi(ai_level, 0, 6)
	if lv == 0:
		out["speed_init"] = int(table_stats["speed_init"])
		out["bombs_init"] = int(table_stats["bombs_init"])
		out["power_init"] = int(table_stats["power_init"])
	out["speed_max"] = int(table_stats["speed_max"])
	out["bombs_max"] = int(table_stats["bombs_max"])
	out["power_max"] = int(table_stats["power_max"])
	out["speed_init"] = mini(int(out.get("speed_init", 5)), int(out["speed_max"]))
	out["bombs_init"] = mini(int(out.get("bombs_init", 1)), int(out["bombs_max"]))
	out["power_init"] = mini(int(out.get("power_init", 1)), int(out["power_max"]))
	return out

