# @orig_class: CMapActionMp3
# @status: done
class_name MapActionMp3
extends MapAction

var track_path: String = ""
var loop_track: bool = true
var started: bool = false


# @orig_method: 0x00752E5B CMapActionMp3::CMapActionMp3
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	track_path = ""
	loop_track = true
	started = false


# @orig_method: 0x00752E04 CMapActionMp3::~CMapActionMp3
func dispose() -> void:
	is_bound_state = 0


func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	started = not track_path.is_empty()
	is_bound_state = 2
	return true
