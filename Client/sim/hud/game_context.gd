# @orig_class: CGameContext
# @c_ref: ca_part1.c:sub_6EE9C9 (0x006EE9C9 ctor, L608239-608363), sub_6EDDCF (0x006EDDCF dtor, L607674-607740), sub_6E21DB (0x006E21DB, L595740-595743), sub_6E413C (0x006E413C, L597876-597880)
# @status: partial
class_name GameContext
extends RefCounted

# @c_ref: ca_part1.c:sub_6EE9C9 (0x006EE9C9) — memory pools & subobjects allocated in ctor
const BOMBER_SLOT_COUNT: int = 16       # 16 x 122624B at this+48 (sub_9DC18E)
const BOMBER_SLOT_STRIDE: int = 122624
const PAIR_POOL_COUNT: int = 2          # 2 x 16B at this+1962240 (sub_9DC18E)
const PAIR_POOL_STRIDE: int = 16
const PAIR_SUBOBJ_STRIDE: int = 1392    # 2 x 1392B at this+1962064 (sub_5B7250)

var game_mode: int = GameplayEnums.EGameMode.MODE_NORMAL
var map_name: String = ""
var local_slot: int = 0
var round_index: int = 1
var elapsed_ms: int = 0
var time_limit_ms: int = 180000
var hurry_up_triggered: bool = false
var session_slots: Array[GameSessionSlot] = []
var pending_events: Array[Dictionary] = [] # Local-server match event queue (NOT CGameEvent)
var play_map: PlayMap = null
var colliding_object_man: CollidingObjectMan = null # @c_ref: this+1962860 (sub_6E21DB)
var match_clock: GameClock = null
var bombers: Array[GOBomber] = []
var bomber_factory_type: int = BomberFactory.CASE_GAME
var match_finished: bool = false
var is_bonus_context: bool = false

# @c_ref: ca_part1.c:sub_6EE9C9 / sub_6ED2F2 / sub_6ED78A — raw ctor & runtime fields
var c_field_1962196: int = 0
var c_field_1962200: int = 0
var c_field_1962212: int = -1
var hazard_countdown: int = 0 # this+1962216 (sub_6ED2F2)
var context_tick_count: int = 0 # this+1962384 (sub_6ED2F2)
var c_field_1962396: int = 1
var c_field_1962408: int = -1
var c_field_1962460: int = -1
var c_field_1962464: int = -1
var c_field_1962468: int = -1
var c_field_1962472: int = -1
var map_resource_path: String = "" # "Map/%s" in sub_6ED78A
var owner_stage_ref: Variant = null # sub_6E1D4C (vtable+40)

# Optional override for sub_900317 / sub_6EC9E0 interaction query
var query_interaction_cb: Callable = Callable()


# @orig_method: 0x006EE9C9 CGameContext::CGameContext
# @c_ref: ca_part1.c:sub_6EE9C9 (L608239-608363)
func _init(p_a2: int = 0, p_a3: int = 0) -> void:
	colliding_object_man = CollidingObjectMan.new()
	reset()
	c_field_1962196 = p_a2
	c_field_1962200 = p_a3
	c_field_1962212 = -1
	c_field_1962396 = 1
	c_field_1962408 = -1
	c_field_1962460 = -1
	c_field_1962464 = -1
	c_field_1962468 = -1
	c_field_1962472 = -1


# @orig_method: 0x006EDDCF CGameContext::~CGameContext
# @c_ref: ca_part1.c:sub_6EDDCF (L607674-607740)
func dispose() -> void:
	clear_bombers()
	session_slots.clear()
	pending_events.clear()
	colliding_object_man = null
	play_map = null
	match_clock = null


# TODO_VERIFY: sim reset helper (NOT CGameContext ctor 0x006EE9C9)
func reset(p_mode: int = GameplayEnums.EGameMode.MODE_NORMAL, p_map_name: String = "", p_time_limit_ms: int = 180000) -> void:
	game_mode = p_mode
	map_name = p_map_name
	local_slot = 0
	round_index = 1
	elapsed_ms = 0
	time_limit_ms = maxi(p_time_limit_ms, 1000)
	hurry_up_triggered = false
	match_finished = false
	is_bonus_context = false
	bomber_factory_type = BomberFactory.CASE_GAME
	clear_bombers()
	session_slots.clear()
	pending_events.clear()
	if colliding_object_man == null:
		colliding_object_man = CollidingObjectMan.new()


# @orig_method: 0x006EACE5 CGameContext::ClearBombers
func clear_bombers() -> void:
	for b: GOBomber in bombers:
		if b != null and b.has_method("dispose"):
			b.dispose()
	bombers.clear()


# @orig_method: 0x006EB9A9 CGameContext::MakeBombers (loops sub_576FCD -> sub_6E5AC2)
func make_bombers(
	p_bomber_type: int,
	p_count: int,
	p_stage: GameStage = null,
	allow_gated: bool = true
) -> Array[GOBomber]:
	bomber_factory_type = p_bomber_type
	var total: int = maxi(p_count, 0)
	for _slot in range(total):
		var b: GOBomber = BomberFactory.create_bomber_by_type(p_bomber_type, p_stage, allow_gated)
		if b != null:
			bombers.append(b)
	return bombers


# @orig_method: 0x006EBC30 CGameContext::RebuildBombers (sub_6EACE5 + sub_6EB9A9)
func rebuild_bombers(
	p_bomber_type: int,
	p_count: int,
	p_stage: GameStage = null,
	allow_gated: bool = true
) -> Array[GOBomber]:
	clear_bombers()
	return make_bombers(p_bomber_type, p_count, p_stage, allow_gated)


# @orig_method: 0x006E3D75 CGameContext::GetBomberCount
func get_bomber_count() -> int:
	return bombers.size()


# @orig_method: 0x006E5C2B CGameContext::GetBomber
func get_bomber(slot_idx: int) -> GOBomber:
	if slot_idx < 0 or slot_idx >= bombers.size():
		return null
	return bombers[slot_idx]


# @orig_method: 0x006E206E CGameContext::GetPlayMap
func get_play_map() -> PlayMap:
	return play_map


# @orig_method: 0x006E21DB CGameContext::GetCollidingObjectMan
# @c_ref: ca_part1.c:sub_6E21DB (L595740-595743) — returns this + 1962860
func get_colliding_object_man() -> CollidingObjectMan:
	return colliding_object_man


# @orig_method: 0x006ED78A CGameContext::InitContext (vtable+12)
# @c_ref: ca_part1.c:607371-607524 (sub_6ED78A)
func init_context_c(p_map_name: String, p_mode_arg: int = 0) -> void:
	map_name = p_map_name
	map_resource_path = "Map/%s" % p_map_name if not p_map_name.is_empty() else ""
	time_limit_ms = 180000
	context_tick_count = 0
	hazard_countdown = 0
	c_field_1962396 = p_mode_arg


# @orig_method: 0x006E1D4C CGameContext::BindOwner (vtable+40)
# @c_ref: ca_part1.c:595279-595282 (sub_6E1D4C)
func bind_owner_stage(p_stage: Variant) -> void:
	owner_stage_ref = p_stage


# @orig_method: 0x006ED2F2 CGameContext::Step (vtable+24)
# @c_ref: ca_part1.c:607091-607262 (sub_6ED2F2)
func step_context() -> void:
	if play_map == null:
		return
	context_tick_count += 1
	if hazard_countdown > 0:
		hazard_countdown -= 1
	if play_map.has_method("step_tiles"):
		play_map.call("step_tiles", GameObject.TICK_MS)
	if colliding_object_man != null:
		colliding_object_man.step(context_tick_count)


# @orig_method: 0x006EC86B CGameContext::CollectOverlappingTiles
# @c_ref: ca_part1.c:606385-606468 (sub_6EC86B)
@warning_ignore("integer_division")
static func collect_overlapping_tiles(rect: Rect2i, mode: int = 0) -> Array[Vector2i]:
	var tiles: Array[Vector2i] = []
	var x0: int = rect.position.x / 40
	var y0: int = rect.position.y / 40
	var x1: int = (rect.position.x + rect.size.x) / 40
	var y1: int = (rect.position.y + rect.size.y) / 40
	if mode == 8:
		for ty: int in range(y0, y1 + 1):
			for tx: int in range(x0, x1 + 1):
				tiles.append(Vector2i(tx, ty))
		return tiles
	tiles.append(Vector2i(x0, y0))
	if y0 != y1:
		tiles.append(Vector2i(x0, y1))
	if x0 != x1:
		tiles.append(Vector2i(x1, y0))
		if y0 != y1:
			tiles.append(Vector2i(x1, y1))
	return tiles


# @orig_method: 0x006EC9E0 CGameContext::QueryTileInteraction
# @c_ref: ca_part1.c:606564-606636 (sub_6EC9E0), ca_part2.c:153427-153442 (sub_900317)
@warning_ignore("integer_division")
func query_interaction_rect(
	rect: Rect2i,
	percent_threshold: int = 0,
	tile_hazard_cb: Callable = Callable()
) -> Dictionary:
	if play_map == null:
		return {}
	var candidates: Array[Vector2i] = collect_overlapping_tiles(rect, percent_threshold)
	var total_area: int = 0
	var best_area: int = 0
	var best_tile: Vector2i = Vector2i(-1, -1)
	var best_payload: Variant = null
	for pt: Vector2i in candidates:
		if pt.y < 0 or pt.y >= play_map.rows or pt.x < 0 or pt.x >= play_map.cols:
			continue
		var hazard: Variant = null
		if tile_hazard_cb.is_valid():
			hazard = tile_hazard_cb.call(pt.x, pt.y)
		else:
			hazard = play_map.get_grid_cell(PlayMap.LAYER_FLAME, pt.x, pt.y, null)
		if hazard == null:
			continue
		var tile_rect := Rect2i(40 * pt.x, 40 * pt.y, 40, 40)
		var inter: Rect2i = rect.intersection(tile_rect)
		var area: int = inter.size.x * inter.size.y
		total_area += area
		if area > best_area:
			best_area = area
			best_tile = pt
			best_payload = hazard
	var required_area: int = (percent_threshold * rect.size.x * rect.size.y) / 100
	if best_payload != null and total_area >= required_area:
		return {"hit": true, "tile": best_tile, "area": best_area, "total_area": total_area, "payload": best_payload}
	return {}


# @orig_method: 0x006E413C CGameContext::QueryInteraction
# @c_ref: ca_part1.c:597876-597880 (sub_6E413C -> sub_900317 -> sub_6EC9E0)
func query_interaction(a2: int, a3: int, a4: int, a5: int) -> int:
	if query_interaction_cb.is_valid():
		return int(query_interaction_cb.call(self, a4, a2, a3, a5))
	return 0


func bind_play_map(p_map: PlayMap) -> void:
	play_map = p_map


func bind_clock(p_clock: GameClock) -> void:
	match_clock = p_clock


func register_slot(slot_obj: GameSessionSlot) -> void:
	if slot_obj != null:
		session_slots.append(slot_obj)


func get_slot(slot_idx: int) -> GameSessionSlot:
	for s: GameSessionSlot in session_slots:
		if s.slot_index == slot_idx:
			return s
	return null


func push_event(ev: Dictionary) -> void:
	if not ev.is_empty():
		pending_events.append(ev.duplicate(true))


func drain_events() -> Array[Dictionary]:
	var copy: Array[Dictionary] = pending_events.duplicate(true)
	pending_events.clear()
	return copy


func step_clock(delta_ms: int) -> bool:
	elapsed_ms += maxi(delta_ms, 0)
	var remaining: int = get_remaining_ms()
	if not hurry_up_triggered and remaining <= 30000:
		hurry_up_triggered = true
		return true
	return false


func get_remaining_ms() -> int:
	return maxi(time_limit_ms - elapsed_ms, 0)
