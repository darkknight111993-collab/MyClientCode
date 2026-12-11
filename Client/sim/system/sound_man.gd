# @orig_class: CSoundMan
# @status: done
class_name SoundMan
extends RefCounted

var master_volume: float = 1.0
var bgm_volume: float = 1.0
var sfx_volume: float = 1.0
var muted: bool = false
var current_bgm: String = ""
var active_sfx_queue: Array[int] = []


# @orig_method: 0x00A3D070 CSoundMan::CSoundMan
func _init() -> void:
	master_volume = 1.0
	bgm_volume = 1.0
	sfx_volume = 1.0
	muted = false
	current_bgm = ""
	active_sfx_queue = []


# @orig_method: 0x00A3CAA0 CSoundMan::~CSoundMan
func dispose() -> void:
	stop_bgm()
	active_sfx_queue.clear()


func play_bgm(track_name: String) -> void:
	current_bgm = track_name


func stop_bgm() -> void:
	current_bgm = ""


func play_sfx(sfx_id: int = AssetEnums.ESoundId.SOUND_BOMB_EXPLODE) -> bool:
	if muted or sfx_id < 0:
		return false
	active_sfx_queue.append(sfx_id)
	return true


func set_volumes(p_master: float, p_bgm: float, p_sfx: float) -> void:
	master_volume = clampf(p_master, 0.0, 1.0)
	bgm_volume = clampf(p_bgm, 0.0, 1.0)
	sfx_volume = clampf(p_sfx, 0.0, 1.0)
