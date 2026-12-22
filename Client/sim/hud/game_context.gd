# @orig_class: CGameContext
# @status: done
class_name GameContext
extends RefCounted

var game_mode: int = GameplayEnums.EGameMode.MODE_NORMAL
var map_name: String = ""
var local_slot: int = 0
var round_index: int = 1
var elapsed_ms: int = 0
var time_limit_ms: int = 180000
var hurry_up_triggered: bool = false
var session_slots: Array[GameSessionSlot] = []
var pending_events: Array[GameEvent] = []
var play_map: PlayMap = null
var match_clock: GameClock = null
var bombers: Array[GOBomber] = []
var match_finished: bool = false
var is_bonus_context: bool = false


# @orig_method: 0x006EDDCF CGameContext::CGameContext
func _init() -> void:
	reset()


# @orig_method: 0x006EE9C9 CGameContext::Reset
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
	bombers.clear()
	session_slots.clear()
	pending_events.clear()


# @orig_method: 0x006E206E CGameContext::GetPlayMap
func get_play_map() -> PlayMap:
	return play_map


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


func push_event(ev: GameEvent) -> void:
	if ev != null:
		pending_events.append(ev)


func drain_events() -> Array[GameEvent]:
	var copy: Array[GameEvent] = pending_events.duplicate()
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
