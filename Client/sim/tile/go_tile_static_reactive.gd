# @orig_class: CGOTileStaticReactive
# @status: done
class_name GOTileStaticReactive
extends GOTileStatic

const MAX_PLAYERS: int = 16
const IDLE_BASE_MS: int = 200
const IDLE_SPAN_MS: int = 66

var player_near: Array[int] = []
var idle_interval_ms: int = IDLE_BASE_MS
var last_trigger_ms: int = 0

var _clock_source: Callable = Callable()
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


# @orig_method: 0x005C1D0A CGOTileStaticReactive::CGOTileStaticReactive
func _init(p_now_ms: int = -1, clock_source: Callable = Callable()) -> void:
	super._init()
	_clock_source = clock_source
	player_near.resize(MAX_PLAYERS)
	player_near.fill(0)
	idle_interval_ms = random_idle_interval()
	last_trigger_ms = u32(p_now_ms) if p_now_ms >= 0 else _get_now_ms()


func _get_now_ms() -> int:
	if _clock_source.is_valid():
		return u32(int(_clock_source.call()))
	return u32(Time.get_ticks_msec())


# @orig_method: 0x005C1C36 CGOTileStaticReactive::RandomIdleInterval
func random_idle_interval() -> int:
	return (_rng.randi() % IDLE_SPAN_MS) + IDLE_BASE_MS


# @orig_method: 0x005C1C6A CGOTileStaticReactive::CheckPlayerProximity
func check_player_proximity(player_grid_positions: Array[Vector2i]) -> bool:
	var tile_col: int = int(pos_x / TILE_PIXEL_SIZE)
	var tile_row: int = int(pos_y / TILE_PIXEL_SIZE)
	var count: int = mini(player_grid_positions.size(), MAX_PLAYERS)
	var newly_entered: bool = false
	for i in range(count):
		var ppos: Vector2i = player_grid_positions[i]
		var dx: int = absi(tile_col - ppos.x)
		var dy: int = absi(tile_row - ppos.y)
		if dx > 1 or dy > 1:
			player_near[i] = 0
		elif player_near[i] == 0:
			player_near[i] = 1
			newly_entered = true
	return newly_entered


# @orig_method: 0x005C1DC6 CGOTileStaticReactive::StepAnim
func step_reactive(p_now_ms: int = -1, player_grid_positions: Array[Vector2i] = []) -> int:
	var ret: int = step_fixed_anim()
	var st: int = get_state()
	var now_ms: int = u32(p_now_ms) if p_now_ms >= 0 else _get_now_ms()
	if st != 0:
		if st > 0 and st <= 3 and ret == 2:
			set_state_and_reset(0)
	elif check_player_proximity(player_grid_positions):
		last_trigger_ms = now_ms
		set_state_and_reset(3)
	elif u32(now_ms - last_trigger_ms) > u32(idle_interval_ms):
		last_trigger_ms = now_ms
		idle_interval_ms = random_idle_interval()
		set_state_and_reset(2)
	return ret


func step_anim() -> int:
	return step_reactive(-1, [])
