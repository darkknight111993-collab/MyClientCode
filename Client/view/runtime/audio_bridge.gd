# @orig_class: CSoundMan
class_name AudioBridge
extends Node

const MAX_SFX_CHANNELS: int = SoundMan.MAX_SFX_CHANNELS
const DEFAULT_FANFARE_PATH: String = "emote/Wave/Fanfare000"

var ctx: AppContext = null
var _sfx_players: Array[AudioStreamPlayer] = []
var _bgm_player: AudioStreamPlayer = null
var _stream_cache: Dictionary = {}
var _active_bgm_path: String = ""
var played_history: Array[int] = []

var _channel_wave_ids: Array[int] = []
var _channel_start_ms: Array[int] = []
var _channel_started_stream: Array[bool] = []
var _channel_wave_volumes: Array[float] = []
var _next_steal_idx: int = 0


func _ready() -> void:
	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.name = "StageBgmPlayer"
	add_child(_bgm_player)
	_sfx_players.clear()
	_channel_wave_ids.clear()
	_channel_start_ms.clear()
	_channel_started_stream.clear()
	_channel_wave_volumes.clear()
	for i in range(MAX_SFX_CHANNELS):
		var p := AudioStreamPlayer.new()
		p.name = "SfxCh%d" % i
		add_child(p)
		_sfx_players.append(p)
		_channel_wave_ids.append(-1)
		_channel_start_ms.append(0)
		_channel_started_stream.append(false)
		_channel_wave_volumes.append(1.0)


func bind_context(p_ctx: AppContext) -> void:
	ctx = p_ctx


func get_channel_count() -> int:
	return _sfx_players.size()


func is_bgm_playing() -> bool:
	return _bgm_player != null and _bgm_player.playing


func sync_audio() -> void:
	if ctx == null or ctx.sound_man == null:
		return

	# 1. Reclaim finished AudioStreamPlayer channels in SoundMan (sub_A3D070)
	for i in range(mini(_sfx_players.size(), MAX_SFX_CHANNELS)):
		var p: AudioStreamPlayer = _sfx_players[i]
		if _channel_started_stream[i] and not p.playing:
			_channel_started_stream[i] = false
			_channel_wave_ids[i] = -1
			_channel_start_ms[i] = 0
			_channel_wave_volumes[i] = 1.0
			ctx.sound_man.mark_channel_idle(i)

	# 2. Drain unified SoundManRenew / SoundMan playback command queue
	var commands: Array[Dictionary] = ctx.sound_man.consume_commands()
	# Clear compatibility mirror queues so they never accumulate or trigger duplicate playback
	ctx.drain_sounds()
	ctx.drain_sound_paths()
	ctx.consume_pending_bgm()

	for cmd: Dictionary in commands:
		var op: String = str(cmd.get("op", ""))
		match op:
			"stop_wave":
				var stop_id: int = int(cmd.get("wave_id", -1))
				_stop_wave_on_channels(stop_id)
			"play_sample":
				var wid: int = int(cmd.get("wave_id", -1))
				var wpath: String = str(cmd.get("path", ""))
				if wpath.is_empty():
					wpath = ctx.sound_man.get_wave_path(wid)
				var wave_vol: float = float(cmd.get("volume", ctx.sound_man.get_wave_volume(wid)))
				var ch_idx: int = int(cmd.get("channel", -1))
				var loop_flag: bool = bool(cmd.get("loop", false))
				var start_ms: int = int(cmd.get("start_ms", 0))
				_record_history(wid)
				_play_sfx_on_channel(ch_idx, wid, wpath, loop_flag, start_ms, wave_vol)
			"play_bgm":
				var track: String = str(cmd.get("track", ""))
				if track != _active_bgm_path or (_bgm_player != null and not _bgm_player.playing):
					_active_bgm_path = track
					_play_bgm_path(track)
			"stop_bgm":
				_active_bgm_path = ""
				_play_bgm_path("")

	# 3. Reconcile BGM track & bus volumes
	_sync_volumes()
	var desired_bgm: String = ctx.sound_man.bgm_track
	if desired_bgm != _active_bgm_path:
		_active_bgm_path = desired_bgm
		_play_bgm_path(_active_bgm_path)
	elif not _active_bgm_path.is_empty() and _bgm_player != null and not _bgm_player.playing and not _is_bgm_muted():
		# Retry if unmuted after being paused/muted or first-frame attach
		if _bgm_player.stream != null:
			_bgm_player.play()


func play_bgm_path(rel_or_res_path: String) -> bool:
	var key: String = rel_or_res_path.replace("\\", "/").strip_edges()
	if key.is_empty():
		stop_bgm()
		return false
	if ctx != null and ctx.sound_man != null:
		ctx.request_stage_bgm(key)
		sync_audio()
		return _bgm_player != null and _bgm_player.playing
	_active_bgm_path = key
	return _play_bgm_path(key)


func stop_bgm() -> void:
	_active_bgm_path = ""
	if ctx != null and ctx.sound_man != null:
		ctx.sound_man.stop_bgm()
	_play_bgm_path("")


func play_sound_path(rel_or_res_path: String) -> bool:
	var clean: String = rel_or_res_path.replace("\\", "/").strip_edges()
	if clean.is_empty():
		return false
	if ctx != null and ctx.sound_man != null:
		var wid: int = ctx.sound_man.play_wave_by_name(clean, false, 0)
		sync_audio()
		return wid >= 0
	return _play_sfx_on_channel(-1, -1, clean, false, Time.get_ticks_msec())


func _record_history(sid: int) -> void:
	if sid < 0:
		return
	played_history.append(sid)
	if played_history.size() > 64:
		played_history.pop_front()


func _stop_wave_on_channels(wave_id: int) -> void:
	if wave_id < 0:
		return
	for i in range(_sfx_players.size()):
		if _channel_wave_ids[i] == wave_id:
			var p: AudioStreamPlayer = _sfx_players[i]
			if p.playing:
				p.stop()
			_channel_started_stream[i] = false
			_channel_wave_ids[i] = -1
			_channel_start_ms[i] = 0
			_channel_wave_volumes[i] = 1.0


func _acquire_channel_idx(preferred_idx: int) -> int:
	if _sfx_players.is_empty():
		return -1
	if preferred_idx >= 0 and preferred_idx < _sfx_players.size():
		return preferred_idx
	for i in range(_sfx_players.size()):
		if not _sfx_players[i].playing:
			return i
	var chosen: int = _next_steal_idx % _sfx_players.size()
	_next_steal_idx = (_next_steal_idx + 1) % _sfx_players.size()
	return chosen


func _play_sfx_on_channel(preferred_idx: int, sound_id: int, rel_path: String, loop_flag: bool, start_ms: int, wave_vol: float = 1.0) -> bool:
	if _is_sfx_muted():
		return false
	if rel_path.is_empty():
		return false
	var stream: AudioStream = _resolve_stream(rel_path, loop_flag)
	if stream == null and rel_path.to_lower().find("fanfare") >= 0 and rel_path != DEFAULT_FANFARE_PATH:
		stream = _resolve_stream(DEFAULT_FANFARE_PATH, loop_flag)
	if stream == null:
		return false
	var ch_idx: int = _acquire_channel_idx(preferred_idx)
	if ch_idx < 0:
		return false
	var clamped_wvol: float = clampf(wave_vol, 0.0, 1.0)
	var p: AudioStreamPlayer = _sfx_players[ch_idx]
	if p.playing:
		p.stop()
	p.volume_db = _get_sfx_volume_db(clamped_wvol)
	p.stream = stream
	p.play()
	_channel_wave_ids[ch_idx] = sound_id
	_channel_start_ms[ch_idx] = start_ms
	_channel_started_stream[ch_idx] = true
	if ch_idx < _channel_wave_volumes.size():
		_channel_wave_volumes[ch_idx] = clamped_wvol
	return true


func _play_bgm_path(bgm_rel: String) -> bool:
	if _bgm_player == null:
		return false
	if bgm_rel.is_empty():
		_bgm_player.stop()
		_bgm_player.stream = null
		return false
	var stream: AudioStream = _resolve_stream(bgm_rel, true)
	if stream != null:
		_bgm_player.stream = stream
		_sync_volumes()
		if not _is_bgm_muted():
			_bgm_player.play()
		return true
	_bgm_player.stop()
	return false


func _is_bgm_muted() -> bool:
	if ctx == null or ctx.sound_man == null:
		return false
	return ctx.sound_man.muted or ctx.sound_man.bgm_muted


func _is_sfx_muted() -> bool:
	if ctx == null or ctx.sound_man == null:
		return false
	return ctx.sound_man.muted or ctx.sound_man.sfx_muted


func _get_bgm_volume_db() -> float:
	if ctx == null or ctx.sound_man == null:
		return 0.0
	if _is_bgm_muted():
		return -80.0
	var bgm_v: float = clampf(ctx.sound_man.bgm_volume, 0.0, 1.0)
	return -80.0 if bgm_v <= 0.001 else linear_to_db(bgm_v)


func _get_sfx_volume_db(wave_vol: float = 1.0) -> float:
	if _is_sfx_muted():
		return -80.0
	var base_sfx: float = clampf(ctx.sound_man.sfx_volume, 0.0, 1.0) if (ctx != null and ctx.sound_man != null) else 1.0
	var sfx_v: float = base_sfx * clampf(wave_vol, 0.0, 1.0)
	return -80.0 if sfx_v <= 0.001 else linear_to_db(sfx_v)


func _sync_volumes() -> void:
	if _bgm_player != null:
		_bgm_player.volume_db = _get_bgm_volume_db()
	for i in range(_sfx_players.size()):
		var p: AudioStreamPlayer = _sfx_players[i]
		if p.playing:
			var wv: float = _channel_wave_volumes[i] if i < _channel_wave_volumes.size() else 1.0
			p.volume_db = _get_sfx_volume_db(wv)


static func _normalize_audio_key(raw_key: String) -> String:
	var clean: String = raw_key.replace("\\", "/").strip_edges()
	while clean.begins_with("/"):
		clean = clean.substr(1)
	if clean.begins_with("Mp3/"):
		clean = "MP3/" + clean.substr(4)
	elif clean.begins_with("mp3/"):
		clean = "MP3/" + clean.substr(4)
	elif clean.begins_with("fx/Mp3/"):
		clean = "fx/MP3/" + clean.substr(7)
	elif clean.begins_with("fx/mp3/"):
		clean = "fx/MP3/" + clean.substr(7)
	if clean == "MP3/boss" or clean == "fx/MP3/boss":
		clean = clean.substr(0, clean.length() - 4) + "Boss"
	return clean


static func _build_audio_candidates(rel_path: String) -> Array[String]:
	var clean: String = _normalize_audio_key(rel_path)
	var out: Array[String] = []
	if clean.is_empty():
		return out

	var bases: Array[String] = []
	if clean.begins_with("res://"):
		bases.append(clean)
	elif clean.begins_with("Assets/"):
		bases.append("res://" + clean)
	elif clean.begins_with("fx/") or clean.begins_with("emote/"):
		bases.append("res://Assets/" + clean)
	else:
		bases.append("res://Assets/fx/" + clean)
		bases.append("res://Assets/" + clean)
		if not clean.begins_with("Wave/") and not clean.begins_with("MP3/"):
			bases.append("res://Assets/emote/" + clean)

	# Normalize SoundTable "Mp3/Name" <-> unpacked folder "fx/MP3/Name/sound.ogg"
	var lower: String = clean.to_lower()
	if lower.begins_with("mp3/"):
		var track: String = clean.substr(4)
		bases.append("res://Assets/fx/MP3/" + track + "/sound.ogg")
		bases.append("res://Assets/fx/MP3/" + track + "/sound.mp3")
		bases.append("res://Assets/fx/MP3/" + track)
		bases.append("res://Assets/fx/Mp3/" + track + "/sound.ogg")
		bases.append("res://Assets/fx/Mp3/" + track + "/sound.mp3")
		if track.to_lower() == "boss":
			bases.append("res://Assets/fx/MP3/Boss/sound.ogg")
			bases.append("res://Assets/fx/MP3/Boss/sound.mp3")
	elif lower.begins_with("fx/mp3/"):
		var tail: String = clean.substr(7)
		bases.append("res://Assets/fx/MP3/" + tail)
		bases.append("res://Assets/fx/Mp3/" + tail)
		if tail.to_lower().ends_with(".ogg"):
			bases.append("res://Assets/fx/MP3/" + tail.substr(0, tail.length() - 4) + ".mp3")
		elif tail.to_lower().ends_with(".mp3"):
			bases.append("res://Assets/fx/MP3/" + tail.substr(0, tail.length() - 4) + ".ogg")
	elif lower.begins_with("wave/"):
		var wname: String = clean.substr(5)
		bases.append("res://Assets/fx/Wave/" + wname + "/sound.wav")
		bases.append("res://Assets/fx/Wave/" + wname + "/sound.ogg")
		bases.append("res://Assets/fx/Wave/" + wname + ".wav")
		bases.append("res://Assets/fx/Wave/" + wname + ".ogg")

	var exts: Array[String] = ["", ".ogg", ".mp3", ".wav", "/sound.ogg", "/sound.mp3", "/sound.wav"]
	var seen: Dictionary = {}
	for b: String in bases:
		var b_low: String = b.to_lower()
		var has_ext: bool = b_low.ends_with(".ogg") or b_low.ends_with(".mp3") or b_low.ends_with(".wav")
		if has_ext:
			if not seen.has(b):
				seen[b] = true
				out.append(b)
		else:
			for ext: String in exts:
				var cand: String = b + ext
				if not seen.has(cand):
					seen[cand] = true
					out.append(cand)
	return out


static func _set_stream_loop(stream: AudioStream, enable_loop: bool) -> void:
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = enable_loop
	elif stream is AudioStreamMP3:
		(stream as AudioStreamMP3).loop = enable_loop
	elif stream is AudioStreamWAV:
		(stream as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD if enable_loop else AudioStreamWAV.LOOP_DISABLED


static func _load_audio_file_direct(res_path: String, enable_loop: bool) -> AudioStream:
	if not FileAccess.file_exists(res_path):
		return null
	var abs_path: String = ProjectSettings.globalize_path(res_path)
	var lower: String = res_path.to_lower()
	if lower.ends_with(".ogg"):
		var ogg: AudioStreamOggVorbis = AudioStreamOggVorbis.load_from_file(abs_path)
		if ogg != null:
			ogg.loop = enable_loop
			return ogg
	elif lower.ends_with(".mp3"):
		var mp3: AudioStreamMP3 = AudioStreamMP3.load_from_file(abs_path)
		if mp3 != null:
			mp3.loop = enable_loop
			return mp3
		var bytes: PackedByteArray = FileAccess.get_file_as_bytes(res_path)
		if not bytes.is_empty():
			var mp3_raw := AudioStreamMP3.new()
			mp3_raw.data = bytes
			mp3_raw.loop = enable_loop
			return mp3_raw
	elif lower.ends_with(".wav"):
		var wav: AudioStreamWAV = AudioStreamWAV.load_from_file(abs_path)
		if wav != null:
			wav.loop_mode = AudioStreamWAV.LOOP_FORWARD if enable_loop else AudioStreamWAV.LOOP_DISABLED
			return wav
	return null


func _resolve_stream(rel_path: String, enable_loop: bool) -> AudioStream:
	var norm: String = _normalize_audio_key(rel_path)
	if norm.is_empty():
		return null
	var cache_key: String = ("%s#loop" % norm) if enable_loop else ("%s#sfx" % norm)
	if _stream_cache.has(cache_key):
		return _stream_cache[cache_key] as AudioStream

	var candidates: Array[String] = _build_audio_candidates(norm)
	for cand: String in candidates:
		if ResourceLoader.exists(cand):
			var loaded: Resource = ResourceLoader.load(cand)
			if loaded is AudioStream:
				var stream: AudioStream = loaded as AudioStream
				_set_stream_loop(stream, enable_loop)
				_stream_cache[cache_key] = stream
				return stream
		var direct: AudioStream = _load_audio_file_direct(cand, enable_loop)
		if direct != null:
			_stream_cache[cache_key] = direct
			return direct

	_stream_cache[cache_key] = null
	return null
