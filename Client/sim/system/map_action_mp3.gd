# @orig_class: CMapActionMp3
# @c_ref: ca_part1.c:sub_752E5B (L693499-693505 ctor), sub_752E04 (L693482-693487 dtor), sub_752E94 (L693508-693530 execute)
# @status: verified
class_name MapActionMp3
extends MapAction

# Exact C layout (sub_752E5B): this[7..13] std::string track_path (no loop_track field in C)
var track_path: String = "" # this[7..13]
var started: bool = false

# Verified callbacks for sub_752E94:
#   sub_8E7F2E(dword_E60884) != 1 -> sub_67371F(dword_E6083C, track_path, 0)
var is_bgm_suppressed_cb: Callable = Callable() # returns 1 when suppressed
var play_mp3_cb: Callable = Callable()          # (track_path: String, arg_zero: int)


# @orig_method: 0x00752E5B CMapActionMp3::CMapActionMp3
# @c_ref: ca_part1.c:sub_752E5B (L693499-693505)
func _init(p_action_id: int = -1, p_track_path: String = "") -> void:
	super._init(p_action_id)
	track_path = p_track_path
	started = false


# @orig_method: 0x00752E04 CMapActionMp3::~CMapActionMp3
# @c_ref: ca_part1.c:sub_752E04 (L693482-693487)
func dispose() -> void:
	track_path = ""
	started = false
	is_bound_state = 0


# @orig_method: 0x00752E94 CMapActionMp3::Execute
# @c_ref: ca_part1.c:sub_752E94 (L693508-693530)
func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	started = false
	var suppressed: int = 0
	if is_bgm_suppressed_cb.is_valid():
		suppressed = int(is_bgm_suppressed_cb.call())
	if suppressed != 1:
		if play_mp3_cb.is_valid():
			play_mp3_cb.call(track_path, 0)
		started = true
	is_bound_state = 2
	return true
