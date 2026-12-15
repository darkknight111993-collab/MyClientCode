# @orig_class: CSoundMan
# @status: done
class_name SoundMan
extends RefCounted

const MAX_SFX_CHANNELS: int = 16

var master_volume: float = 1.0
var bgm_volume: float = 1.0
var sfx_volume: float = 1.0
var muted: bool = false
var bgm_muted: bool = false
var sfx_muted: bool = false
var current_bgm: String = ""
var active_sfx_queue: Array[int] = []

var channels: Array[Dictionary] = []
var bgm_channel: Dictionary = {}
var _play_seq: int = 0
var _clock_ms_override: int = -1
var _pending_commands: Array[Dictionary] = []


# @orig_method: 0x00A3D070 CSoundMan::CSoundMan
func _init() -> void:
	master_volume = 1.0
	bgm_volume = 1.0
	sfx_volume = 1.0
	muted = false
	bgm_muted = false
	sfx_muted = false
	current_bgm = ""
	active_sfx_queue = []
	_play_seq = 0
	_clock_ms_override = -1
	_pending_commands = []
	_init_channels()


func _init_channels() -> void:
	channels = []
	for i in range(MAX_SFX_CHANNELS):
		channels.append({
			"channel_idx": i,
			"wave_id": -1,
			"loop": false,
			"priority": 0,
			"active": false,
			"start_ms": 0,
			"play_seq": 0,
		})
	bgm_channel = {
		"active": false,
		"track": "",
		"mp3_id": -1,
		"loop": true,
	}


func set_clock_override_ms(now_ms: int) -> void:
	_clock_ms_override = now_ms


func get_now_ms(now_ms: int = -1) -> int:
	if now_ms >= 0:
		return now_ms
	if _clock_ms_override >= 0:
		return _clock_ms_override
	return Time.get_ticks_msec()


# @orig_method: 0x00A3CAA0 CSoundMan::~CSoundMan
func dispose() -> void:
	stop_bgm()
	stop_all_samples()
	active_sfx_queue.clear()
	_pending_commands.clear()


func stop_all_samples() -> void:
	for i in range(channels.size()):
		var ch: Dictionary = channels[i]
		ch["active"] = false
		ch["loop"] = false
		ch["wave_id"] = -1
		ch["priority"] = 0
		ch["start_ms"] = 0
		ch["play_seq"] = 0


func play_bgm(track_name: String, mp3_id: int = -1, loop_flag: bool = true) -> void:
	if track_name.is_empty():
		stop_bgm()
		return
	current_bgm = track_name
	bgm_channel["active"] = true
	bgm_channel["track"] = track_name
	bgm_channel["mp3_id"] = mp3_id
	bgm_channel["loop"] = loop_flag
	_pending_commands.append({
		"op": "play_bgm",
		"track": track_name,
		"mp3_id": mp3_id,
		"loop": loop_flag,
	})


# @orig_method: 0x00A3AA30 CSoundMan::IsBgmPlaying
func is_bgm_playing() -> bool:
	return bool(bgm_channel.get("active", false)) and not current_bgm.is_empty()


# @orig_method: 0x00A3AA60 CSoundMan::StopBgm
func stop_bgm() -> void:
	var was_active: bool = is_bgm_playing()
	current_bgm = ""
	bgm_channel["active"] = false
	bgm_channel["track"] = ""
	bgm_channel["mp3_id"] = -1
	if was_active:
		_pending_commands.append({"op": "stop_bgm"})


# @orig_method: 0x00A3D360 CSoundMan::PlaySample
func play_sample(wave_id: int, loop_flag: bool = false, priority_flag: int = 0, now_ms: int = -1, wave_path: String = "", wave_volume: float = 1.0) -> int:
	if wave_id == -1 or muted or sfx_muted:
		return 0
	if loop_flag:
		for ch: Dictionary in channels:
			if bool(ch["active"]) and int(ch["wave_id"]) == wave_id:
				return int(ch["play_seq"])
	var chosen_idx: int = -1
	for i in range(channels.size()):
		if not bool(channels[i]["active"]):
			chosen_idx = i
			break
	if chosen_idx == -1:
		# Fallback when all 16 channels are busy: evict oldest non-looping channel, else oldest channel.
		var oldest_seq: int = 0x7FFFFFFF
		var oldest_non_loop_seq: int = 0x7FFFFFFF
		var non_loop_idx: int = -1
		var any_idx: int = 0
		for i in range(channels.size()):
			var ch: Dictionary = channels[i]
			var seq: int = int(ch["play_seq"])
			if not bool(ch["loop"]) and seq < oldest_non_loop_seq:
				oldest_non_loop_seq = seq
				non_loop_idx = i
			if seq < oldest_seq:
				oldest_seq = seq
				any_idx = i
		chosen_idx = non_loop_idx if non_loop_idx >= 0 else any_idx
	if chosen_idx < 0 or chosen_idx >= channels.size():
		return 0
	var ts: int = get_now_ms(now_ms)
	_play_seq += 1
	var slot: Dictionary = channels[chosen_idx]
	slot["wave_id"] = wave_id
	slot["loop"] = loop_flag
	slot["priority"] = priority_flag
	slot["active"] = true
	slot["start_ms"] = ts
	slot["play_seq"] = _play_seq
	active_sfx_queue.append(wave_id)
	_pending_commands.append({
		"op": "play_sample",
		"channel": chosen_idx,
		"wave_id": wave_id,
		"path": wave_path,
		"volume": clampf(wave_volume, 0.0, 1.0),
		"loop": loop_flag,
		"priority": priority_flag,
		"start_ms": ts,
		"play_seq": _play_seq,
	})
	return _play_seq


# @orig_method: 0x00A3A9A0 CSoundMan::CountActiveWithinWindow
func count_active_within_window(wave_id: int, window_ms: int, now_ms: int = -1) -> int:
	var ts: int = get_now_ms(now_ms)
	var count: int = 0
	for ch: Dictionary in channels:
		if not bool(ch["active"]):
			continue
		if int(ch["wave_id"]) != wave_id:
			continue
		var elapsed: int = maxi(0, ts - int(ch["start_ms"]))
		if elapsed < window_ms:
			count += 1
	return count


# @orig_method: 0x00A3A8F0 CSoundMan::StopWaveById
func stop_wave_by_id(wave_id: int) -> int:
	if wave_id == -1:
		return 0
	var stopped: int = 0
	for ch: Dictionary in channels:
		if bool(ch["active"]) and int(ch["wave_id"]) == wave_id:
			ch["loop"] = false
			ch["active"] = false
			ch["wave_id"] = -1
			ch["priority"] = 0
			stopped += 1
	_pending_commands.append({
		"op": "stop_wave",
		"wave_id": wave_id,
	})
	return stopped


func mark_channel_idle(channel_idx: int) -> void:
	if channel_idx < 0 or channel_idx >= channels.size():
		return
	var ch: Dictionary = channels[channel_idx]
	ch["active"] = false
	ch["loop"] = false
	ch["wave_id"] = -1
	ch["priority"] = 0


func get_active_channel_count() -> int:
	var count: int = 0
	for ch: Dictionary in channels:
		if bool(ch["active"]):
			count += 1
	return count


func consume_commands() -> Array[Dictionary]:
	var out: Array[Dictionary] = _pending_commands.duplicate(true)
	_pending_commands.clear()
	return out


func play_sfx(sfx_id: int = AssetEnums.ESoundId.SOUND_BOMB_EXPLODE) -> bool:
	if muted or sfx_muted or sfx_id < 0:
		return false
	return play_sample(sfx_id, false, 0) > 0


func set_volumes(p_master: float, p_bgm: float, p_sfx: float) -> void:
	master_volume = clampf(p_master, 0.0, 1.0)
	bgm_volume = clampf(p_bgm, 0.0, 1.0)
	sfx_volume = clampf(p_sfx, 0.0, 1.0)
