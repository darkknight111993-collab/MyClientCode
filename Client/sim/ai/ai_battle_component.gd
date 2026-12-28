# @orig_class: CAIBattleComponent
# @c_ref: sub_785845, sub_784954, sub_785BB2, sub_781BFE, sub_790829 (game_screen_matrix.md §4.7/§7.1, ai_core_matrix.md §2)
# @status: done
class_name AIBattleComponent
extends GameComponent

const GRID_TICK_OFFSET: int = 1000
const DEFAULT_BOMB_FUSE_TICKS: int = 90
const STUCK_MONITOR_INTERVAL_MS: int = 10000

var enabled: bool = false
var season: int = 2
var stage_level: int = 1
var balancer: AIBattleBalancer = null
var grid_man: GridMan = null
var ai_players: Array[AIBattlePlayer] = []
var total_rounds_played: int = 0
var player_wins: int = 0
var all_humans_dead_triggered: bool = false
var stuck_monitor_ms: int = 0
var elapsed_ticks: int = 0


# @orig_method: 0x00785845 CAIBattleComponent::CAIBattleComponent
func _init(p_mode_id: int = 16, p_name: String = "CAIBattleComponent") -> void:
	super._init(p_mode_id, p_name)
	enabled = false
	season = 2
	stage_level = 1
	balancer = AIBattleBalancer.new(2)
	grid_man = null
	ai_players = []
	total_rounds_played = 0
	player_wins = 0
	all_humans_dead_triggered = false
	stuck_monitor_ms = 0
	elapsed_ticks = 0


# @orig_method: 0x00785988 CAIBattleComponent::InitBattle
func init_battle(p_stage_level: int = 1, p_season: int = 2) -> void:
	enabled = true
	season = maxi(p_season, 1)
	stage_level = clampi(p_stage_level, 1, 5)
	balancer.current_level = stage_level
	ai_players.clear()
	all_humans_dead_triggered = false
	stuck_monitor_ms = 0
	elapsed_ticks = 0


func bind_grid_man(p_grid_man: GridMan) -> void:
	grid_man = p_grid_man
	for ai_p: AIBattlePlayer in ai_players:
		if ai_p != null:
			ai_p.set_grid_man(grid_man)


# @orig_method: 0x00785BB2 CAIBattleComponent::BindAIPlayer
func register_ai_player(ai_p: AIBattlePlayer, preserve_level: bool = false) -> void:
	if ai_p != null and not ai_players.has(ai_p):
		if grid_man != null and ai_p.grid_man != grid_man:
			ai_p.set_grid_man(grid_man)
		if not preserve_level:
			balancer.apply_to_player(ai_p)
		ai_players.append(ai_p)


func clear_ai_players() -> void:
	ai_players.clear()
	all_humans_dead_triggered = false
	stuck_monitor_ms = 0
	elapsed_ticks = 0


func on_start() -> void:
	super.on_start()
	enabled = true
	all_humans_dead_triggered = false
	stuck_monitor_ms = 0
	elapsed_ticks = 0


func on_end() -> void:
	super.on_end()
	enabled = false


func step(delta_ms: int) -> void:
	super.step(delta_ms)
	if active:
		stuck_monitor_ms += maxi(delta_ms, 0)
		if stuck_monitor_ms >= STUCK_MONITOR_INTERVAL_MS:
			stuck_monitor_ms %= STUCK_MONITOR_INTERVAL_MS


# Synchronize live TileGrid, bombs/fuses, active blasts, and field items into CGridMan.
# Shifts sim_tick_index by GRID_TICK_OFFSET so CGridMan last_blast_tick == 0 never falsely flags active flame at match start.
func sync_grid_from_match(
	p_tile_grid: TileGrid,
	p_bombs: Array[GOBomb],
	p_bomb_fuses: Array,
	p_blasts: Array[Dictionary],
	p_field_items: Array[Dictionary],
	p_cur_tick: int
) -> int:
	var grid_tick: int = maxi(p_cur_tick, 0) + GRID_TICK_OFFSET
	if grid_man == null or p_tile_grid == null:
		return grid_tick

	if grid_man.cols != p_tile_grid.cols or grid_man.rows != p_tile_grid.rows:
		grid_man.load_from_tile_grid(p_tile_grid)
	else:
		for y: int in range(grid_man.rows):
			for x: int in range(grid_man.cols):
				var idx: int = grid_man.cell_index(x, y)
				var t: int = p_tile_grid.get_tile_type(x, y)
				if t == MapEnums.ETileType.TILE_STATIC:
					grid_man.block_kind[idx] = 1
				elif t == MapEnums.ETileType.TILE_BOX:
					grid_man.block_kind[idx] = 2
				elif t == MapEnums.ETileType.TILE_GROUND and p_tile_grid.is_solid_blocked(x, y):
					grid_man.block_kind[idx] = 1
				else:
					grid_man.block_kind[idx] = 0
				grid_man.item_id[idx] = -1
				grid_man.last_blast_tick[idx] = 0

	for it: Dictionary in p_field_items:
		var ic: int = int(it.get("col", -1))
		var ir: int = int(it.get("row", -1))
		var iid: int = int(it.get("item_code", it.get("item_id", -1)))
		if ic >= 0 and ir >= 0 and iid >= 0:
			grid_man.set_cell_item(Vector2i(ic, ir), iid)

	for bl: Dictionary in p_blasts:
		var bc: int = int(bl.get("col", -1))
		var br: int = int(bl.get("row", -1))
		var ttl: int = int(bl.get("ttl", 0))
		if bc >= 0 and br >= 0 and ttl > 0:
			var clamped_ttl: int = clampi(ttl, 1, GridMan.ACTIVE_FLAME_TICKS)
			grid_man.set_cell_last_blast_tick(Vector2i(bc, br), grid_tick - (GridMan.ACTIVE_FLAME_TICKS - clamped_ttl))

	grid_man.active_bombs.clear()
	for i: int in range(p_bombs.size()):
		var b: GOBomb = p_bombs[i]
		if b == null or not b.is_valid:
			continue
		var fuse_rem: int = int(p_bomb_fuses[i]) if i < p_bomb_fuses.size() else DEFAULT_BOMB_FUSE_TICKS
		# CGridMan danger_tick stores bomb placement tick relative to DANGER_REMAIN_TICKS (70):
		# remain_ticks = danger_tick - cur_tick + 70 == fuse_rem.
		var placed_tick: int = maxi(1, grid_tick + maxi(fuse_rem, 0) - GridMan.DANGER_REMAIN_TICKS)
		grid_man.active_bombs.append({
			"x": b.grid_col,
			"y": b.grid_row,
			"owner_id": b.owner_slot,
			"bomb_id": i + 1,
			"explode_tick": placed_tick,
			"power": maxi(b.power, 1),
		})
	grid_man.recompute_danger_map()
	grid_man.danger_revision += 1
	return grid_tick


# @orig_method: 0x00781BFE CAIBattleComponent::BroadcastBombPlaced
func on_bomb_placed_event(owner_slot: int, pos: Vector2i, power: int, p_cur_tick: int, fuse_ticks: int = 90) -> void:
	var grid_tick: int = maxi(p_cur_tick, 0) + GRID_TICK_OFFSET
	if grid_man != null and grid_man.in_bounds(pos):
		var placed_tick: int = maxi(1, grid_tick + maxi(fuse_ticks, 0) - GridMan.DANGER_REMAIN_TICKS)
		var next_id: int = grid_man.active_bombs.size() + 1
		grid_man.add_bomb(owner_slot, next_id, pos, maxi(power, 1), placed_tick)
	for ai_p: AIBattlePlayer in ai_players:
		if ai_p != null and ai_p.bomber != null and not ai_p.bomber.is_dead:
			ai_p.handle_event_c(AIGoalThink.CPP_EVENT_DANGER, {"owner_slot": owner_slot, "pos": pos, "power": power})


# @orig_method: 0x00784954 -> 0x00790829 CAIBattleComponent::CheckAllHumansDead (Event 6)
func check_all_humans_dead(p_bombers: Array[GOBomber], p_bomber_stats: Array[Dictionary]) -> bool:
	if all_humans_dead_triggered:
		return false
	var human_total: int = 0
	var human_alive: int = 0
	var count: int = mini(p_bombers.size(), p_bomber_stats.size())
	for i: int in range(count):
		var st: Dictionary = p_bomber_stats[i]
		if bool(st.get("is_human", not bool(st.get("is_ai", false)))):
			human_total += 1
			var b: GOBomber = p_bombers[i]
			if b != null and not b.is_dead:
				human_alive += 1
	if human_total > 0 and human_alive == 0:
		all_humans_dead_triggered = true
		for ai_p: AIBattlePlayer in ai_players:
			if ai_p != null and ai_p.bomber != null and not ai_p.bomber.is_dead:
				ai_p.handle_event_c(AIGoalThink.CPP_EVENT_ALL_HUMANS_DEAD, null)
		return true
	return false


func on_bomber_killed(victim_slot: int, killer_slot: int = -1) -> void:
	for ai_p: AIBattlePlayer in ai_players:
		if ai_p == null:
			continue
		if ai_p.slot == victim_slot:
			ai_p.on_died()
		elif killer_slot >= 0 and ai_p.slot == killer_slot:
			ai_p.on_kill_enemy()


func on_round_finished(player_won: bool) -> int:
	total_rounds_played += 1
	if player_won:
		player_wins += 1
	stage_level = balancer.adjust_after_match(player_won)
	for ai_p: AIBattlePlayer in ai_players:
		balancer.apply_to_player(ai_p)
	return stage_level

