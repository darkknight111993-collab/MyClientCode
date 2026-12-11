class_name AudioBridge
extends Node

var ctx: AppContext = null
var _sfx_players: Array[AudioStreamPlayer] = []
var _bgm_player: AudioStreamPlayer = null
var _stream_cache: Dictionary = {}
var _active_bgm_path: String = ""
var played_history: Array[int] = []


func _ready() -> void:
	_bgm_player = AudioStreamPlayer.new()
	add_child(_bgm_player)
	for _i in range(6):
		var p := AudioStreamPlayer.new()
		add_child(p)
		_sfx_players.append(p)


func bind_context(p_ctx: AppContext) -> void:
	ctx = p_ctx


func sync_audio() -> void:
	if ctx == null:
		return
	var sfx_list: Array[int] = ctx.drain_sounds()
	for sid: int in sfx_list:
		played_history.append(sid)
		if played_history.size() > 64:
			played_history.pop_front()
		_play_sfx_id(sid)

	if ctx.sound_man != null:
		if _bgm_player != null:
			var bgm_v: float = 0.0 if ctx.sound_man.muted else clampf(ctx.sound_man.bgm_volume, 0.0, 1.0)
			_bgm_player.volume_db = -80.0 if bgm_v <= 0.001 else linear_to_db(bgm_v)
		if ctx.sound_man.bgm_track != _active_bgm_path:
			_active_bgm_path = ctx.sound_man.bgm_track
			_play_bgm_path(_active_bgm_path)


func _play_sfx_id(sound_id: int) -> void:
	if ctx == null or ctx.sound_man == null or ctx.sound_man.muted:
		return
	var rel: String = ctx.sound_man.get_wave_path(sound_id)
	if rel.is_empty():
		return
	var stream: AudioStream = _resolve_stream(rel, false)
	if stream == null:
		return
	var sfx_v: float = clampf(ctx.sound_man.sfx_volume, 0.0, 1.0)
	var db: float = -80.0 if sfx_v <= 0.001 else linear_to_db(sfx_v)
	for p: AudioStreamPlayer in _sfx_players:
		if not p.playing:
			p.volume_db = db
			p.stream = stream
			p.play()
			return


func _play_bgm_path(bgm_rel: String) -> void:
	if _bgm_player == null:
		return
	if bgm_rel.is_empty():
		_bgm_player.stop()
		return
	var stream: AudioStream = _resolve_stream(bgm_rel, true)
	if stream != null:
		_bgm_player.stream = stream
		_bgm_player.play()
	else:
		_bgm_player.stop()


static func _build_audio_candidates(rel_path: String) -> Array[String]:
	var clean: String = rel_path.replace("\\", "/").strip_edges()
	while clean.begins_with("/"):
		clean = clean.substr(1)
	var out: Array[String] = []
	if clean.is_empty():
		return out

	var bases: Array[String] = []
	if clean.begins_with("Assets/"):
		bases.append("res://" + clean)
	elif clean.begins_with("fx/"):
		bases.append("res://Assets/" + clean)
	else:
		bases.append("res://Assets/fx/" + clean)
		bases.append("res://Assets/" + clean)

	# Normalize SoundTable "Mp3/Name" <-> unpacked folder "fx/MP3/Name/sound.ogg"
	var lower: String = clean.to_lower()
	if lower.begins_with("mp3/"):
		var track: String = clean.substr(4)
		bases.append("res://Assets/fx/MP3/" + track + "/sound.ogg")
		bases.append("res://Assets/fx/MP3/" + track + "/sound.mp3")
		bases.append("res://Assets/fx/MP3/" + track)
		bases.append("res://Assets/fx/Mp3/" + track + "/sound.ogg")
		bases.append("res://Assets/fx/Mp3/" + track + "/sound.mp3")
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
		var has_ext: bool = b.to_lower().ends_with(".ogg") or b.to_lower().ends_with(".mp3") or b.to_lower().ends_with(".wav")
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
	elif lower.ends_with(".wav"):
		var wav: AudioStreamWAV = AudioStreamWAV.load_from_file(abs_path)
		if wav != null:
			if enable_loop:
				wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
			return wav
	return null


func _resolve_stream(rel_path: String, is_bgm: bool) -> AudioStream:
	var cache_key: String = ("%s#bgm" % rel_path) if is_bgm else ("%s#sfx" % rel_path)
	if _stream_cache.has(cache_key):
		return _stream_cache[cache_key] as AudioStream

	var candidates: Array[String] = _build_audio_candidates(rel_path)
	for cand: String in candidates:
		if ResourceLoader.exists(cand):
			var loaded: Resource = ResourceLoader.load(cand)
			if loaded is AudioStream:
				if is_bgm and loaded is AudioStreamOggVorbis:
					(loaded as AudioStreamOggVorbis).loop = true
				elif is_bgm and loaded is AudioStreamMP3:
					(loaded as AudioStreamMP3).loop = true
				_stream_cache[cache_key] = loaded
				return loaded as AudioStream
		var direct: AudioStream = _load_audio_file_direct(cand, is_bgm)
		if direct != null:
			_stream_cache[cache_key] = direct
			return direct

	_stream_cache[cache_key] = null
	return null
