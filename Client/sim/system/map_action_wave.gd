# @orig_class: CMapActionWave
# @c_ref: ca_part1.c:sub_7530F5 (L693668-693674 ctor), sub_75305F (L693633-693638 dtor), sub_7530B6 (L693650-693665 execute)
# @status: verified
class_name MapActionWave
extends MapAction

# Verified from sub_7530B6 (ca_part1.c:L693658-693663): sub_675048(dword_E6083C, wave_name, 1, 0)
const PLAY_WAVE_ARG_V4: int = 1
const PLAY_WAVE_ARG_V5: int = 0

# Exact C layout (sub_7530F5): this[7..13] std::string wave_name
var wave_name: String = "" # this[7..13]
var played: bool = false
var play_wave_cb: Callable = Callable() # (wave_name: String, v4: int, v5: int)


# @orig_method: 0x007530F5 CMapActionWave::CMapActionWave
# @c_ref: ca_part1.c:sub_7530F5 (L693668-693674)
func _init(p_action_id: int = -1, p_wave_name: String = "") -> void:
	super._init(p_action_id)
	wave_name = p_wave_name
	played = false


# @orig_method: 0x0075305F CMapActionWave::~CMapActionWave
# @c_ref: ca_part1.c:sub_75305F (L693633-693638)
func dispose() -> void:
	wave_name = ""
	played = false
	is_bound_state = 0


# @orig_method: 0x007530B6 CMapActionWave::Execute
# @c_ref: ca_part1.c:sub_7530B6 (L693650-693665)
func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	if play_wave_cb.is_valid():
		play_wave_cb.call(wave_name, PLAY_WAVE_ARG_V4, PLAY_WAVE_ARG_V5)
	played = true
	is_bound_state = 2
	return true
