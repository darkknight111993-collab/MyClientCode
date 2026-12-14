# @orig_class: CGameSlotFanfare, CSoundManRenew (emote/Wave/Fanfare*, fx/Wave/Bt_*, fx/Wave/Bomb*, fx/MP3/* BGM)
class_name CAFlagAudioPlayer
extends Node

const ASSETS_ROOT: String = "res://Assets"
const DEFAULT_FANFARE_PATH: String = "emote/Wave/Fanfare000"
const POOL_SIZE: int = 6

var ctx: AppContext = null
var _audio_bridge: Node = null
var _players: Array[AudioStreamPlayer] = []
var _bgm_player: AudioStreamPlayer = null
var _current_bgm_key: String = ""
var _next_player_idx: int = 0
var _stream_cache: Dictionary = {}


func _ready() -> void:
	for i in range(POOL_SIZE):
		var p := AudioStreamPlayer.new()
		p.name = "FxAudioCh%d" % i
		add_child(p)
		_players.append(p)
	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.name = "StageBgmPlayer"
	add_child(_bgm_player)


func bind_context(p_ctx: AppContext) -> void:
	ctx = p_ctx


func bind_audio_bridge(p_bridge: Node) -> void:
	_audio_bridge = p_bridge


func sync_audio() -> void:
	if ctx == null:
		return
	# 1. Sync looping stage/map BGM channel (acts as seamless fallback if AudioBridge did not play)
	var next_bgm: String = ctx.consume_pending_bgm()
	if next_bgm.is_empty() and ctx.sound_man != null:
		var sm_track_v: Variant = ctx.sound_man.get("bgm_track")
		var sm_track: String = str(sm_track_v) if sm_track_v != null else ""
		if not sm_track.is_empty() and sm_track != _current_bgm_key:
			next_bgm = sm_track

	if _is_audio_bridge_playing_bgm():
		if _bgm_player != null and _bgm_player.playing:
			_bgm_player.stop()
		if not next_bgm.is_empty():
			_current_bgm_key = next_bgm
	else:
		if not next_bgm.is_empty():
			play_bgm_path(next_bgm)
		elif not _current_bgm_key.is_empty() and _bgm_player != null and not _bgm_player.playing and not _is_bgm_muted():
			play_bgm_path(_current_bgm_key)
	_sync_bgm_volume()

	# 2. Drain direct SFX queue (Fanfare, UI Bt_*, BombExplosion*, SnowBall*, etc.)
	var paths: Array[String] = ctx.drain_sound_paths()
	if paths.is_empty():
		return
	for rel_path: String in paths:
		play_sound_path(rel_path)


func _is_audio_bridge_playing_bgm() -> bool:
	if _audio_bridge == null:
		return false
	for ch: Node in _audio_bridge.get_children():
		if ch is AudioStreamPlayer:
			var asp: AudioStreamPlayer = ch as AudioStreamPlayer
			if not asp.playing:
				continue
			var nm: String = asp.name.to_lower()
			if nm.find("bgm") >= 0 or nm.find("music") >= 0:
				return true
			if asp.stream is AudioStreamOggVorbis and (asp.stream as AudioStreamOggVorbis).loop:
				return true
			if asp.stream is AudioStreamMP3 and (asp.stream as AudioStreamMP3).loop:
				return true
	return false


func play_bgm_path(rel_or_res_path: String) -> bool:
	if _bgm_player == null:
		return false
	var key: String = rel_or_res_path.replace("\\", "/").strip_edges()
	if key.is_empty():
		return false
	if key == _current_bgm_key and _bgm_player.playing:
		return true
	var stream: AudioStream = _resolve_stream(key)
	if stream == null:
		_current_bgm_key = key
		return false
	_enable_loop(stream)
	_current_bgm_key = key
	_bgm_player.stream = stream
	_sync_bgm_volume()
	if not _is_bgm_muted():
		_bgm_player.play()
	return true


func stop_bgm() -> void:
	_current_bgm_key = ""
	if _bgm_player != null and _bgm_player.playing:
		_bgm_player.stop()


func play_sound_path(rel_or_res_path: String) -> bool:
	if _is_sfx_muted():
		return false
	var stream: AudioStream = _resolve_stream(rel_or_res_path)
	if stream == null and rel_or_res_path.to_lower().find("fanfare") >= 0 and rel_or_res_path != DEFAULT_FANFARE_PATH:
		stream = _resolve_stream(DEFAULT_FANFARE_PATH)
	if stream == null:
		return false
	var player: AudioStreamPlayer = _acquire_player()
	if player == null:
		return false
	player.stream = stream
	player.volume_db = _get_sfx_volume_db()
	player.play()
	return true


func _acquire_player() -> AudioStreamPlayer:
	if _players.is_empty():
		return null
	for p: AudioStreamPlayer in _players:
		if not p.playing:
			return p
	var chosen: AudioStreamPlayer = _players[_next_player_idx % _players.size()]
	_next_player_idx = (_next_player_idx + 1) % _players.size()
	return chosen


func _sync_bgm_volume() -> void:
	if _bgm_player == null:
		return
	if _is_bgm_muted():
		_bgm_player.volume_db = -80.0
	else:
		_bgm_player.volume_db = _get_bgm_volume_db()


func _is_sfx_muted() -> bool:
	if ctx == null or ctx.sound_man == null:
		return false
	var sm: Object = ctx.sound_man
	for prop: String in ["sfx_muted", "muted", "is_muted"]:
		var v: Variant = sm.get(prop)
		if v is bool and bool(v):
			return true
	return false


func _is_bgm_muted() -> bool:
	if ctx == null or ctx.sound_man == null:
		return false
	var sm: Object = ctx.sound_man
	for prop: String in ["bgm_muted", "muted", "is_muted"]:
		var v: Variant = sm.get(prop)
		if v is bool and bool(v):
			return true
	return false


func _get_sfx_volume_db() -> float:
	if ctx == null or ctx.sound_man == null:
		return -2.0
	var sm: Object = ctx.sound_man
	for prop: String in ["sfx_volume", "wave_volume", "master_volume"]:
		var v: Variant = sm.get(prop)
		if v is float or v is int:
			var lin: float = clampf(float(v), 0.0, 1.0)
			return -80.0 if lin <= 0.001 else linear_to_db(lin)
	return -2.0


func _get_bgm_volume_db() -> float:
	if ctx == null or ctx.sound_man == null:
		return -6.0
	var sm: Object = ctx.sound_man
	for prop: String in ["bgm_volume", "music_volume", "master_volume"]:
		var v: Variant = sm.get(prop)
		if v is float or v is int:
			var lin: float = clampf(float(v), 0.0, 1.0)
			return -80.0 if lin <= 0.001 else linear_to_db(lin) - 3.0
	return -6.0


static func _enable_loop(stream: AudioStream) -> void:
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	elif stream is AudioStreamMP3:
		(stream as AudioStreamMP3).loop = true


static func _normalize_audio_key(raw_key: String) -> String:
	var k: String = raw_key.replace("\\", "/").strip_edges()
	while k.begins_with("/"):
		k = k.substr(1)
	if k.begins_with("Mp3/"):
		k = "MP3/" + k.substr(4)
	elif k.begins_with("mp3/"):
		k = "MP3/" + k.substr(4)
	elif k.begins_with("fx/Mp3/"):
		k = "fx/MP3/" + k.substr(7)
	elif k.begins_with("fx/mp3/"):
		k = "fx/MP3/" + k.substr(7)
	if k == "MP3/boss" or k == "fx/MP3/boss":
		k = k.substr(0, k.length() - 4) + "Boss"
	return k


func _resolve_stream(rel_or_res_path: String) -> AudioStream:
	var key: String = _normalize_audio_key(rel_or_res_path)
	if key.is_empty():
		return null
	if _stream_cache.has(key):
		return _stream_cache[key] as AudioStream

	var file_candidates: Array[String] = []
	if key.begins_with("res://"):
		file_candidates.append(key)
	else:
		var clean: String = key
		var base_dir: String = ASSETS_ROOT + "/" + clean
		if clean.ends_with(".ogg") or clean.ends_with(".wav") or clean.ends_with(".mp3"):
			file_candidates.append(base_dir)
		else:
			file_candidates.append(base_dir + "/sound.ogg")
			file_candidates.append(base_dir + "/sound.wav")
			file_candidates.append(base_dir + "/sound.mp3")
			file_candidates.append(base_dir + ".ogg")
			file_candidates.append(base_dir + ".wav")
			file_candidates.append(base_dir + ".mp3")
		if not clean.begins_with("emote/") and not clean.begins_with("fx/"):
			file_candidates.append(ASSETS_ROOT + "/fx/" + clean + "/sound.ogg")
			file_candidates.append(ASSETS_ROOT + "/fx/" + clean + "/sound.mp3")
			file_candidates.append(ASSETS_ROOT + "/fx/" + clean + "/sound.wav")
			file_candidates.append(ASSETS_ROOT + "/emote/" + clean + "/sound.ogg")
			file_candidates.append(ASSETS_ROOT + "/emote/" + clean + "/sound.wav")

	var loaded: AudioStream = null
	for path: String in file_candidates:
		if not FileAccess.file_exists(path):
			continue
		loaded = _load_audio_file(path)
		if loaded != null:
			break
	_stream_cache[key] = loaded
	return loaded


static func _load_audio_file(res_path: String) -> AudioStream:
	var low: String = res_path.to_lower()
	var abs_path: String = ProjectSettings.globalize_path(res_path)
	if low.ends_with(".ogg"):
		var ogg: AudioStreamOggVorbis = AudioStreamOggVorbis.load_from_file(abs_path)
		if ogg != null:
			return ogg
	elif low.ends_with(".wav"):
		var wav: AudioStreamWAV = AudioStreamWAV.load_from_file(abs_path)
		if wav != null:
			return wav
	elif low.ends_with(".mp3"):
		var bytes: PackedByteArray = FileAccess.get_file_as_bytes(res_path)
		if not bytes.is_empty():
			var mp3 := AudioStreamMP3.new()
			mp3.data = bytes
			return mp3
	if ResourceLoader.exists(res_path):
		var res: Resource = ResourceLoader.load(res_path)
		if res is AudioStream:
			return res as AudioStream
	return null
