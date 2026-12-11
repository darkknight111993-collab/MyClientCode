# @orig_class: CGameStage
# @status: done
class_name GameStage
extends Stage

const COUNTDOWN_SFX_ID: int = 165
const COUNTDOWN_MIN_MS: int = 1001
const COUNTDOWN_MAX_OFFSET: int = 0x2326 # 9999 - 1001 = 8998

var match_clock: GameClock = null
var round_state: int = StageEnums.EGameRoundState.ROUND_INTRO
var game_mode: int = GameplayEnums.EGameMode.MODE_NORMAL
var game_result: int = -1
var time_limit_ms: int = 180000
var paused_ms: int = 0
var match_paused: bool = false
var intro_ready_sent: bool = false
var match_tick_count: int = 0

var shake_ticks: int = 0
var shake_amplitude: int = 0
var shake_offset: Vector2i = Vector2i.ZERO
var emitted_sounds: Array[int] = []

var _sub_tick_callback: Callable = Callable()
var _match_end_callback: Callable = Callable()


# @orig_method: 0x0070CBAF CGameStage::CGameStage
func _init(clock_source: Callable = Callable()) -> void:
	super._init(StageEnums.EStageId.STAGE_GAME)
	match_clock = GameClock.new(clock_source)


func set_sub_tick_callback(cb: Callable) -> void:
	_sub_tick_callback = cb


func set_match_end_callback(cb: Callable) -> void:
	_match_end_callback = cb


# @orig_method: 0x0071B519 CGameStage::OnEnter
func on_enter(now_ms: int = 0) -> void:
	super.on_enter(now_ms)
	round_state = StageEnums.EGameRoundState.ROUND_INTRO
	game_result = -1
	paused_ms = 0
	match_paused = false
	intro_ready_sent = false
	match_tick_count = 0
	shake_ticks = 0
	shake_offset = Vector2i.ZERO
	emitted_sounds.clear()


func start_match(p_time_limit_ms: int = 180000, rtt_ms: int = 0) -> void:
	time_limit_ms = p_time_limit_ms
	paused_ms = 0
	match_clock.start_clock(p_time_limit_ms, rtt_ms)
	round_state = StageEnums.EGameRoundState.ROUND_PLAYING


func enter_sudden_death() -> void:
	round_state = StageEnums.EGameRoundState.ROUND_SUDDEN_DEATH


func finish_match(p_result: int) -> void:
	game_result = p_result
	round_state = StageEnums.EGameRoundState.ROUND_RESULT
	match_clock.clock_active = false
	match_clock.clock_running = false


# @orig_method: 0x006E1F27 GetRemainingMatchTimeMs
func get_remaining_match_ms() -> int:
	if not match_clock.is_clock_active():
		return time_limit_ms
	var total_paused_ms: int = GameClock.u32(match_clock.get_paused_ms() + paused_ms)
	var elapsed: int = GameClock.elapsed_u32(match_clock.get_elapsed_ms(), total_paused_ms)
	var limit_u32: int = GameClock.u32(time_limit_ms)
	if elapsed > limit_u32:
		elapsed = limit_u32
	return GameClock.u32(limit_u32 - elapsed)


# @orig_method: 0x007027B0 CGameStage::OnIntroWait
func on_intro_wait() -> void:
	if not intro_ready_sent:
		intro_ready_sent = true


# @orig_method: 0x0070151D CGameStage::StepScreenShake
func step_screen_shake() -> void:
	if shake_ticks <= 0:
		return
	shake_ticks -= 1
	if shake_ticks <= 0:
		shake_offset = Vector2i.ZERO
		return
	var idx: int = int(shake_ticks / 3) & 7
	var a: int = shake_amplitude
	match idx:
		0: shake_offset = Vector2i(a, a)
		1: shake_offset = Vector2i(a, -a)
		2: shake_offset = Vector2i(-a, a)
		3: shake_offset = Vector2i(0, -a)
		4: shake_offset = Vector2i(-a, -a)
		5: shake_offset = Vector2i(a, 0)
		6: shake_offset = Vector2i(0, a)
		7: shake_offset = Vector2i(-a, 0)


# @orig_method: 0x0071BF9A CGameStage::OnMatchTick
func on_match_tick(ticks: int, start_tick: int) -> void:
	match_tick_count += 1
	for i in range(ticks):
		step_screen_shake()
		if match_paused:
			break
		if _sub_tick_callback.is_valid():
			_sub_tick_callback.call(start_tick + i)


# @orig_method: 0x00704837 CGameStage::OnMatchEnd
func on_match_end() -> void:
	if round_state == StageEnums.EGameRoundState.ROUND_RESULT and game_result >= 0:
		return
	round_state = StageEnums.EGameRoundState.ROUND_RESULT
	match_clock.clock_running = false
	if _match_end_callback.is_valid():
		_match_end_callback.call()
	elif game_result < 0:
		game_result = GameplayEnums.EGameResult.RESULT_DRAW


# @orig_method: 0x0070572A CGameStage::OnUpdate
func on_update(ticks: int, p_total_ticks: int, now_ms: int = 0) -> void:
	super.on_update(ticks, p_total_ticks, now_ms)
	if not match_clock.clock_active:
		on_intro_wait()
		return
	var rem_ms: int = get_remaining_match_ms()
	if rem_ms > 0 and match_clock.clock_running:
		on_match_tick(ticks, p_total_ticks - ticks + 1)
		var off: int = GameClock.u32(rem_ms - COUNTDOWN_MIN_MS)
		if off <= COUNTDOWN_MAX_OFFSET:
			emitted_sounds.append(COUNTDOWN_SFX_ID)
	else:
		on_match_end()


# @orig_method: 0x00718C5A CGameStage::OnLeave
func on_leave() -> void:
	super.on_leave()
	match_clock.clock_active = false
	match_clock.clock_running = false
