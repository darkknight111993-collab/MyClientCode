# @orig_class: CGameClock
# @status: done
class_name GameClock
extends RefCounted

const TICK_MS: int = 30
const MAX_TICKS_PER_FRAME: int = 15
const MS_PER_SEC: int = 1000

var _clock_source: Callable = Callable()

var last_tick_ms: int = 0
var total_ticks: int = 0
var dropped_ticks: int = 0
var single_step: bool = false

var sync_timer: ServerSyncTimer = null
var local_start_ms: int = 0
var server_base_sec: int = 0

var clock_active: bool = false
var clock_running: bool = false
var clock_start_ms: int = 0
var clock_duration_ms: int = 0
var clock_frozen: bool = false
var frozen_elapsed_ms: int = 0
var freeze_duration_ms: int = 0
var freeze_start_ms: int = 0
var pause_start_ms: int = 0
var paused_elapsed_ms: int = 0
var paused_ms: int = 0


func _init(clock_source: Callable = Callable()) -> void:
	_clock_source = clock_source
	sync_timer = ServerSyncTimer.new(clock_source)
	reset()


static func u32(v: int) -> int:
	return v & 0xFFFFFFFF


static func s32(v: int) -> int:
	var x: int = v & 0xFFFFFFFF
	return x - 0x100000000 if x >= 0x80000000 else x


static func elapsed_u32(now_ms: int, prev_ms: int) -> int:
	return (now_ms - prev_ms) & 0xFFFFFFFF


func set_clock_source(clock_source: Callable) -> void:
	_clock_source = clock_source
	if sync_timer != null:
		sync_timer.set_clock_source(clock_source)


# @orig_method: 0x008E7360 GetTimeMsThunk
func time_get_time() -> int:
	if _clock_source.is_valid():
		return u32(int(_clock_source.call()))
	return u32(Time.get_ticks_msec())


func reset(now_ms: int = -1) -> void:
	var t: int = time_get_time() if now_ms < 0 else u32(now_ms)
	last_tick_ms = t
	local_start_ms = t
	if sync_timer != null:
		sync_timer.reset(t)
	total_ticks = 0
	dropped_ticks = 0


# @orig_method: 0x008E741D FixedStepClock::StepFrame
func step_frame() -> int:
	var now_ms: int = time_get_time()
	var raw_ticks: int = int(elapsed_u32(now_ms, last_tick_ms) / TICK_MS)
	var ticks: int = raw_ticks
	if ticks > MAX_TICKS_PER_FRAME:
		ticks = MAX_TICKS_PER_FRAME
	if ticks > 1 and single_step:
		ticks = 1
	total_ticks = u32(total_ticks + ticks)
	if ticks > 0:
		last_tick_ms = u32(last_tick_ms + TICK_MS * raw_ticks)
		if ticks > 1:
			dropped_ticks = u32(dropped_ticks + (ticks - 1))
	return ticks


# @orig_method: 0x008F2DE8 MainLoop::TickFrame
func get_remaining_frame_ms(frame_start_ms: int) -> int:
	var elapsed: int = elapsed_u32(time_get_time(), frame_start_ms)
	return TICK_MS - elapsed if elapsed < TICK_MS else 0


func set_server_time(base_sec: int) -> int:
	server_base_sec = base_sec
	local_start_ms = sync_timer.set_server_time(base_sec)
	return local_start_ms


func get_sync_elapsed_sec() -> int:
	return sync_timer.get_sync_elapsed_sec()


# @orig_method: 0x006E1AF7 CGameClock::Start
func start_clock(duration_ms: int, rtt_ms: int = 0) -> void:
	clock_start_ms = u32(time_get_time() - (u32(rtt_ms) >> 1))
	clock_duration_ms = s32(duration_ms)
	clock_active = true
	clock_running = true
	clock_frozen = false
	frozen_elapsed_ms = 0
	freeze_duration_ms = 0
	freeze_start_ms = 0
	pause_start_ms = 0
	paused_elapsed_ms = 0
	paused_ms = 0


# @orig_method: 0x006E19F6 CGameClock::GetElapsedMs
func get_elapsed_ms() -> int:
	if not clock_active:
		return 0
	if clock_frozen:
		if elapsed_u32(time_get_time(), freeze_start_ms) <= freeze_duration_ms:
			return frozen_elapsed_ms
		clock_frozen = false
	return elapsed_u32(time_get_time(), clock_start_ms)


# @orig_method: 0x006E1A2B CGameClock::AdvanceStartMs
func advance_start_ms(delta_ms: int) -> void:
	clock_start_ms = u32(clock_start_ms - delta_ms)


# @orig_method: 0x006E1A38 CGameClock::Freeze
func freeze(duration_ms: int, p_frozen_elapsed_ms: int) -> void:
	clock_frozen = true
	frozen_elapsed_ms = u32(p_frozen_elapsed_ms)
	freeze_duration_ms = u32(duration_ms)
	clock_start_ms = u32(clock_start_ms + duration_ms)
	freeze_start_ms = time_get_time()


# @orig_method: 0x006E1A64 CGameClock::Unfreeze
func unfreeze() -> void:
	if not clock_frozen:
		return
	clock_frozen = false
	var cur_elapsed: int = get_elapsed_ms()
	var delta: int = s32(cur_elapsed - frozen_elapsed_ms)
	if delta < 0:
		clock_start_ms = u32(clock_start_ms + delta)


# @orig_method: 0x006E1B3D CGameClock::Pause
func pause() -> void:
	if pause_start_ms != 0:
		resume()
	pause_start_ms = time_get_time()
	paused_elapsed_ms = get_elapsed_ms()


# @orig_method: 0x006E1A86 CGameClock::Resume
func resume() -> void:
	if pause_start_ms != 0:
		paused_ms = u32(paused_ms + elapsed_u32(time_get_time(), pause_start_ms))
		pause_start_ms = 0


# @orig_method: 0x006E1AA1 CGameClock::Stop
func stop_clock() -> void:
	clock_active = false


# @orig_method: 0x006E1AB7 CGameClock::IsActive
func is_clock_active() -> bool:
	return clock_active


# @orig_method: 0x006E1ABB CGameClock::SetStartMs
func set_start_ms(start_ms: int) -> void:
	clock_start_ms = u32(start_ms)


# @orig_method: 0x006E1AC8 CGameClock::GetDurationMs
func get_duration_ms() -> int:
	return clock_duration_ms


# @orig_method: 0x006E1AD0 CGameClock::GetPausedMs
func get_paused_ms() -> int:
	return paused_ms
