# @orig_class: CSoundManRenew
# @status: done
class_name SoundManRenew
extends IWaveTable

var bgm_track: String = ""
var bgm_volume: float = 1.0
var sfx_volume: float = 1.0
var muted: bool = false
var played_waves: Array[int] = []
var mp3_entries: Dictionary = {}


# @orig_method: 0x00674F7C CSoundManRenew::CSoundManRenew
func _init() -> void:
	super._init()
	bgm_track = ""
	bgm_volume = 1.0
	sfx_volume = 1.0
	muted = false
	played_waves = []
	mp3_entries = {}


func register_mp3(mp3_id: int, path: String) -> void:
	mp3_entries[mp3_id] = path


func get_mp3_path(mp3_id: int) -> String:
	return str(mp3_entries.get(mp3_id, ""))


func play_bgm(track_path: String) -> void:
	bgm_track = track_path


func play_bgm_id(mp3_id: int) -> bool:
	if not mp3_entries.has(mp3_id):
		return false
	bgm_track = str(mp3_entries[mp3_id])
	return true


func play_wave_id(wave_id: int = AssetEnums.ESoundId.SOUND_BOMB_EXPLODE) -> bool:
	if muted or not wave_entries.has(wave_id):
		return false
	played_waves.append(wave_id)
	return true


func stop_all() -> void:
	bgm_track = ""
	played_waves.clear()
