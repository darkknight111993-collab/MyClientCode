# @orig_class: CComponentAddOnSpecialTile
# @status: done
class_name ComponentAddOnSpecialTile
extends IComponentAddOn

const COMPONENT_ID: int = 5
const MAX_BOMBERS: int = 8
const PACKET_SPECIAL_TILE: int = 215
const TYPE_CAPTURE: int = 1
const TYPE_TRACK: int = 2
const OLYMPIC_MODE_A: int = 131
const OLYMPIC_MODE_B: int = 134
const TILE_PIXEL_SIZE: int = 40

var component_id: int = COMPONENT_ID
var special_tiles: Array = []
var type1_triggered: Array[bool] = []
var team_elapsed_ms: Array[int] = []
var type2_visited_ids: Array[Dictionary] = []
var emitted_packets: Array[Dictionary] = []


# @orig_method: 0x00485A26 CComponentAddOnSpecialTile::CComponentAddOnSpecialTile
func _init() -> void:
	super._init("CComponentAddOnSpecialTile")
	component_id = COMPONENT_ID
	special_tiles = []
	type1_triggered.resize(MAX_BOMBERS)
	type1_triggered.fill(false)
	team_elapsed_ms.resize(MAX_BOMBERS)
	team_elapsed_ms.fill(0)
	type2_visited_ids.clear()
	for _i in range(MAX_BOMBERS):
		type2_visited_ids.append({})


# @orig_method: 0x00485319 CComponentAddOnSpecialTile::OnInit
func on_init(p_special_tiles: Array = []) -> void:
	special_tiles = p_special_tiles
	type1_triggered.fill(false)
	team_elapsed_ms.fill(0)
	for visited in type2_visited_ids:
		visited.clear()
	emitted_packets.clear()


static func _extract_pos(bomber: Variant) -> Vector2i:
	if bomber is GameObject:
		return (bomber as GameObject).get_pos()
	if bomber is Dictionary:
		var d: Dictionary = bomber as Dictionary
		if d.has("pos") and d["pos"] is Vector2i:
			return d["pos"] as Vector2i
		return Vector2i(int(d.get("x", 0)), int(d.get("y", 0)))
	return Vector2i.ZERO


static func _pos_to_grid_row(pos: Vector2i) -> int:
	return int(pos.y / TILE_PIXEL_SIZE)


static func _pos_to_grid_col(pos: Vector2i) -> int:
	return int(pos.x / TILE_PIXEL_SIZE)


static func _extract_slot(bomber: Variant, fallback_idx: int) -> int:
	if bomber is Dictionary:
		return int((bomber as Dictionary).get("slot_id", fallback_idx))
	return fallback_idx


static func _extract_team(bomber: Variant) -> int:
	if bomber is Dictionary:
		var d: Dictionary = bomber as Dictionary
		return int(d.get("team", d.get("team_color", 0)))
	if bomber is GameObject:
		var obj: GameObject = bomber as GameObject
		if obj.has_method("get_team"):
			return int(obj.call("get_team"))
		if obj.get("team_color") != null:
			var tc: int = int(obj.get("team_color"))
			return tc if tc >= 0 else 0
		if obj.get("team") != null:
			return int(obj.get("team"))
	return 0


static func _extract_elapsed_ms(clock_or_ms: Variant) -> int:
	if clock_or_ms is GameClock:
		return (clock_or_ms as GameClock).get_elapsed_ms()
	if clock_or_ms is Callable:
		var cb: Callable = clock_or_ms as Callable
		return GameObject.s32(int(cb.call())) if cb.is_valid() else 0
	return GameObject.s32(int(clock_or_ms))


# @orig_method: 0x0048552E CComponentAddOnSpecialTile::CheckType1
func check_type1(bombers: Array, clock_or_elapsed_ms: Variant = 0) -> void:
	var b_count: int = mini(bombers.size(), MAX_BOMBERS)
	for idx in range(b_count):
		if type1_triggered[idx]:
			continue
		var bomber: Variant = bombers[idx]
		var slot_id: int = _extract_slot(bomber, idx)
		var team: int = clampi(_extract_team(bomber), 0, MAX_BOMBERS - 1)
		team_elapsed_ms[team] = _extract_elapsed_ms(clock_or_elapsed_ms)
		var bpos: Vector2i = _extract_pos(bomber)
		var grid_row: int = _pos_to_grid_row(bpos)
		var grid_col: int = _pos_to_grid_col(bpos)
		for raw_tile in special_tiles:
			if not (raw_tile is Dictionary):
				continue
			var tile: Dictionary = raw_tile as Dictionary
			if int(tile.get("type", 0)) != TYPE_CAPTURE:
				continue
			if int(tile.get("row", -1)) == grid_row and int(tile.get("col", -1)) == grid_col:
				type1_triggered[idx] = true
				emitted_packets.append({
					"opcode": PACKET_SPECIAL_TILE,
					"subcode": 0,
					"slot_id": slot_id & 0xFF,
					"elapsed_ms": team_elapsed_ms[team],
				})
				break


# @orig_method: 0x00485759 CComponentAddOnSpecialTile::CheckType2
func check_type2(bombers: Array) -> void:
	var b_count: int = mini(bombers.size(), MAX_BOMBERS)
	for idx in range(b_count):
		var bomber: Variant = bombers[idx]
		var slot_id: int = _extract_slot(bomber, idx)
		var bpos: Vector2i = _extract_pos(bomber)
		var grid_row: int = _pos_to_grid_row(bpos)
		var grid_col: int = _pos_to_grid_col(bpos)
		for raw_tile in special_tiles:
			if not (raw_tile is Dictionary):
				continue
			var tile: Dictionary = raw_tile as Dictionary
			if int(tile.get("type", 0)) != TYPE_TRACK:
				continue
			if int(tile.get("row", -1)) == grid_row and int(tile.get("col", -1)) == grid_col:
				var tid: int = GameObject.s32(int(tile.get("id", 0)))
				var visited: Dictionary = type2_visited_ids[idx]
				if not visited.has(tid):
					visited[tid] = true
					emitted_packets.append({
						"opcode": PACKET_SPECIAL_TILE,
						"subcode": 1,
						"slot_id": slot_id & 0xFF,
						"tile_id": tid,
						"grid_row": GameObject.s32(grid_row),
						"grid_col": GameObject.s32(grid_col),
					})


# @orig_method: 0x004858DA CComponentAddOnSpecialTile::Step
func step(bombers: Array, clock_or_elapsed_ms: Variant = 0) -> Array[Dictionary]:
	emitted_packets.clear()
	if special_tiles.is_empty() or bombers.is_empty():
		return emitted_packets
	check_type1(bombers, clock_or_elapsed_ms)
	check_type2(bombers)
	return emitted_packets
