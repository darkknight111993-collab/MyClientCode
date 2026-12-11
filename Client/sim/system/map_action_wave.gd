# @orig_class: CMapActionWave
# @status: done
class_name MapActionWave
extends MapAction

var wave_name: String = ""
var sound_id: int = AssetEnums.ESoundId.SOUND_BOMB_EXPLODE
var played: bool = false


# @orig_method: 0x007530F5 CMapActionWave::CMapActionWave
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	wave_name = ""
	played = false


# @orig_method: 0x0075305F CMapActionWave::~CMapActionWave
func dispose() -> void:
	is_bound_state = 0


func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	played = not wave_name.is_empty()
	is_bound_state = 2
	return true
