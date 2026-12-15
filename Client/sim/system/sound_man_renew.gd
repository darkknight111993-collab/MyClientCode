# @orig_class: CSoundManRenew
# @status: done
class_name SoundManRenew
extends IWaveTable

const BOMB_WINDOW_MS: int = 200 # 0xC8 in sub_6734D5
const THROTTLE_WINDOW_MS: int = 90 # 0x5A in sub_6734D5
const BGM_OVERRIDE_MP3_ID: int = 15 # Case 40 in sub_6734D5
const DYNAMIC_WAVE_ID_BASE: int = 1000 # this+68 initial value in sub_67523F

var sound_driver: SoundMan = null
var bgm_track: String = ""
var _saved_bgm_track: String = ""
var _bgm_override_refcount: int = 0
var _warning_loop_refcount: int = 0
var voice_enabled: bool = true # this[16] in sub_6734D5

var bgm_volume: float = 1.0:
	set(v):
		bgm_volume = clampf(v, 0.0, 1.0)
		if sound_driver != null:
			sound_driver.bgm_volume = bgm_volume
var sfx_volume: float = 1.0:
	set(v):
		sfx_volume = clampf(v, 0.0, 1.0)
		if sound_driver != null:
			sound_driver.sfx_volume = sfx_volume
var muted: bool = false:
	set(v):
		muted = v
		if sound_driver != null:
			sound_driver.muted = muted
var bgm_muted: bool = false:
	set(v):
		bgm_muted = v
		if sound_driver != null:
			sound_driver.bgm_muted = bgm_muted
var sfx_muted: bool = false:
	set(v):
		sfx_muted = v
		if sound_driver != null:
			sound_driver.sfx_muted = sfx_muted

var played_waves: Array[int] = []
var mp3_entries: Dictionary = {}
var _name_to_wave_id: Dictionary = {} # cached normalized name -> wave_id (this+136)
var _next_dynamic_wave_id: int = DYNAMIC_WAVE_ID_BASE
var last_dispatched_wave_id: int = -1


# @orig_method: 0x00674F7C CSoundManRenew::CSoundManRenew / ~CSoundManRenew
func _init() -> void:
	super._init()
	sound_driver = SoundMan.new()
	bgm_track = ""
	_saved_bgm_track = ""
	_bgm_override_refcount = 0
	_warning_loop_refcount = 0
	voice_enabled = true
	bgm_volume = 1.0
	sfx_volume = 1.0
	muted = false
	bgm_muted = false
	sfx_muted = false
	played_waves = []
	mp3_entries = {}
	_name_to_wave_id = {}
	_next_dynamic_wave_id = DYNAMIC_WAVE_ID_BASE
	last_dispatched_wave_id = -1


func dispose() -> void:
	if sound_driver != null:
		sound_driver.dispose()
	bgm_track = ""
	_saved_bgm_track = ""
	_bgm_override_refcount = 0
	_warning_loop_refcount = 0
	played_waves.clear()
	_name_to_wave_id.clear()
	mp3_entries.clear()
	clear_waves()
	last_dispatched_wave_id = -1


func set_clock_override_ms(now_ms: int) -> void:
	if sound_driver != null:
		sound_driver.set_clock_override_ms(now_ms)


func register_wave(wave_id: int, path: String, volume: int = 100) -> void:
	super.register_wave(wave_id, path, volume)
	var norm: String = _normalize_wave_key(path)
	if not norm.is_empty():
		_name_to_wave_id[norm] = wave_id


func register_mp3(mp3_id: int, path: String) -> void:
	mp3_entries[mp3_id] = path


func get_mp3_path(mp3_id: int) -> String:
	return str(mp3_entries.get(mp3_id, ""))


# @orig_method: 0x00673045 CSoundManRenew::PlayBgm
func play_bgm(track_path: String, force: bool = false, mp3_id: int = -1) -> void:
	if track_path.is_empty():
		stop_bgm()
		return
	if force or _bgm_override_refcount <= 0:
		if not force and bgm_track == track_path and sound_driver != null and sound_driver.is_bgm_playing():
			return
		bgm_track = track_path
		if sound_driver != null:
			sound_driver.play_bgm(track_path, mp3_id, true)
	else:
		_saved_bgm_track = track_path


func play_bgm_id(mp3_id: int, force: bool = false) -> bool:
	if not mp3_entries.has(mp3_id):
		return false
	play_bgm(str(mp3_entries[mp3_id]), force, mp3_id)
	return true


# @orig_method: 0x0067175D CSoundManRenew::StopBgm
func stop_bgm() -> void:
	bgm_track = ""
	if sound_driver != null:
		sound_driver.stop_bgm()


# @orig_method: 0x00673134 CSoundManRenew::ResetAudioState
func reset_audio_state() -> void:
	if sound_driver != null:
		sound_driver.stop_all_samples()
	_bgm_override_refcount = 0
	_saved_bgm_track = ""
	_warning_loop_refcount = 0


# @orig_method: 0x00675048 CSoundManRenew::PlayWaveByName
func play_wave_by_name(path: String, loop_flag: bool = false, priority_flag: int = 0, now_ms: int = -1) -> int:
	var clean: String = path.replace("\\", "/").strip_edges()
	var norm: String = _normalize_wave_key(clean)
	if norm.is_empty():
		last_dispatched_wave_id = -1
		return -1
	var wave_id: int = -1
	if _name_to_wave_id.has(norm):
		wave_id = int(_name_to_wave_id[norm])
	else:
		wave_id = find_wave_id_by_name(clean)
		if wave_id == -1:
			while wave_entries.has(_next_dynamic_wave_id):
				_next_dynamic_wave_id += 1
			wave_id = _next_dynamic_wave_id
			_next_dynamic_wave_id += 1
			register_wave(wave_id, clean)
		_name_to_wave_id[norm] = wave_id
	play_wave_id(wave_id, loop_flag, priority_flag, now_ms)
	return wave_id


func _dispatch_sample(target_id: int, loop_flag: bool, priority_flag: int, now_ms: int) -> bool:
	if muted or sfx_muted or target_id == -1:
		return false
	var wpath: String = get_wave_path(target_id)
	var wvol: float = get_wave_volume(target_id)
	if sound_driver != null:
		var seq: int = sound_driver.play_sample(target_id, loop_flag, priority_flag, now_ms, wpath, wvol)
		if seq <= 0:
			return false
	played_waves.append(target_id)
	last_dispatched_wave_id = target_id
	return true


# @orig_method: 0x006734D5 CSoundManRenew::PlayWaveById
func play_wave_id(wave_id: int = AssetEnums.ESoundId.SOUND_BOMB_EXPLODE, loop_flag: bool = false, priority_flag: int = 0, now_ms: int = -1) -> bool:
	last_dispatched_wave_id = -1
	if wave_id == -1:
		return false
	var target_id: int = wave_id
	var throttle_limit: int = -1

	if wave_id > 207:
		if wave_id in [325, 327, 328, 329, 330, 331, 332]:
			throttle_limit = 0
		elif wave_id >= 209 and wave_id <= 211:
			if not voice_enabled:
				return false
	elif wave_id >= 203:
		if not voice_enabled:
			return false
	elif wave_id > 49:
		match wave_id:
			70:
				if sound_driver != null:
					sound_driver.stop_wave_by_id(70)
			75:
				if sound_driver != null:
					sound_driver.stop_wave_by_id(73)
					sound_driver.stop_wave_by_id(72)
				return true
			100:
				if sound_driver != null:
					sound_driver.stop_wave_by_id(100)
			117:
				if sound_driver != null and sound_driver.is_bgm_playing():
					stop_bgm()
	else:
		match wave_id:
			49:
				if _warning_loop_refcount == 0:
					_dispatch_sample(49, true, 1, now_ms)
				_warning_loop_refcount += 1
				return true
			48:
				_warning_loop_refcount -= 1
				if _warning_loop_refcount <= 0:
					if sound_driver != null:
						sound_driver.stop_wave_by_id(49)
					_warning_loop_refcount = 0
				return true
			7:
				var c7: int = sound_driver.count_active_within_window(7, BOMB_WINDOW_MS, now_ms) if sound_driver != null else 0
				var c8: int = sound_driver.count_active_within_window(8, BOMB_WINDOW_MS, now_ms) if sound_driver != null else 0
				if c7 > 0 or c8 > 0:
					if sound_driver != null:
						sound_driver.stop_wave_by_id(7)
						sound_driver.stop_wave_by_id(8)
					return _dispatch_sample(8, false, 0, now_ms)
				return _dispatch_sample(7, false, 0, now_ms)
			40:
				if _bgm_override_refcount == 0:
					_saved_bgm_track = bgm_track
				var override_track: String = get_mp3_path(BGM_OVERRIDE_MP3_ID)
				if not override_track.is_empty():
					play_bgm(override_track, true, BGM_OVERRIDE_MP3_ID)
				else:
					stop_bgm()
				_bgm_override_refcount += 1
			39:
				_bgm_override_refcount -= 1
				if _bgm_override_refcount <= 0:
					if sound_driver != null and sound_driver.is_bgm_playing():
						play_bgm(_saved_bgm_track, true)
					elif not _saved_bgm_track.is_empty():
						play_bgm(_saved_bgm_track, true)
					else:
						stop_bgm()
					_bgm_override_refcount = 0

	if not loop_flag and throttle_limit != -1 and sound_driver != null:
		var active_recent: int = sound_driver.count_active_within_window(target_id, THROTTLE_WINDOW_MS, now_ms)
		if active_recent > throttle_limit:
			return false
	return _dispatch_sample(target_id, loop_flag, priority_flag, now_ms)


func mark_channel_idle(channel_idx: int) -> void:
	if sound_driver != null:
		sound_driver.mark_channel_idle(channel_idx)


func consume_commands() -> Array[Dictionary]:
	if sound_driver == null:
		return []
	return sound_driver.consume_commands()


func stop_all() -> void:
	if sound_driver != null:
		sound_driver.dispose()
	bgm_track = ""
	_saved_bgm_track = ""
	_bgm_override_refcount = 0
	_warning_loop_refcount = 0
	played_waves.clear()
	last_dispatched_wave_id = -1
