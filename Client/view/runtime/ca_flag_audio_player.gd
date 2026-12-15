# @orig_class: CGameSlotFanfare, CSoundManRenew (delegates to unified AudioBridge / SoundManRenew)
class_name CAFlagAudioPlayer
extends Node

const DEFAULT_FANFARE_PATH: String = AudioBridge.DEFAULT_FANFARE_PATH

var ctx: AppContext = null
var _audio_bridge: AudioBridge = null


func bind_context(p_ctx: AppContext) -> void:
	ctx = p_ctx


func bind_audio_bridge(p_bridge: AudioBridge) -> void:
	_audio_bridge = p_bridge


func sync_audio() -> void:
	# Playback is owned exclusively by AudioBridge draining SoundManRenew commands.
	# Only fallback-flush if CAFlagAudioPlayer is used standalone without AudioBridge.
	if _audio_bridge != null or ctx == null or ctx.sound_man == null:
		return
	var commands: Array[Dictionary] = ctx.sound_man.consume_commands()
	ctx.drain_sounds()
	ctx.drain_sound_paths()
	ctx.consume_pending_bgm()
	if not commands.is_empty():
		# No standalone AudioStreamPlayers owned here; AudioBridge handles all hardware channels.
		return


func play_bgm_path(rel_or_res_path: String) -> bool:
	var key: String = _normalize_audio_key(rel_or_res_path)
	if key.is_empty():
		stop_bgm()
		return false
	if _audio_bridge != null:
		return _audio_bridge.play_bgm_path(key)
	if ctx != null:
		ctx.request_stage_bgm(key)
		return true
	return false


func stop_bgm() -> void:
	if _audio_bridge != null:
		_audio_bridge.stop_bgm()
	elif ctx != null and ctx.sound_man != null:
		ctx.sound_man.stop_bgm()


func play_sound_path(rel_or_res_path: String) -> bool:
	var clean: String = rel_or_res_path.replace("\\", "/").strip_edges()
	if clean.is_empty():
		return false
	if _audio_bridge != null:
		return _audio_bridge.play_sound_path(clean)
	if ctx != null:
		ctx.emit_sound_path(clean)
		return true
	return false


static func _normalize_audio_key(raw_key: String) -> String:
	return AudioBridge._normalize_audio_key(raw_key)
