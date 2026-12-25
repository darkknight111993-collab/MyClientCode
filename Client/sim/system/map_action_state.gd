# @orig_class: CMapActionState
# @c_ref: ca_part1.c:sub_752EEB (L693533-693543 ctor), sub_752F37 (L693546-693550 dtor), sub_752F7A (L693562-693630 execute on CGOTileStaticLucci)
# @status: verified
class_name MapActionState
extends MapAction

# Exact C layout initialized in sub_752EEB(this, a2, a3, a4, a5, a6)
var tile_x: int = 0              # this[7] = a2
var tile_y: int = 0              # this[8] = a3
var state_key: int = 0           # this[9] = a4 (state index, checked 0 <= v7 <= state_count - 1)
var use_virtual_set: bool = false # this[10] = a5 (non-zero -> vtable+23; 0 -> sub_75266E)
var randomize_frame: bool = false # this[11] = a6 (non-zero -> sub_58D517(abs(rand() % frame_count)))
var state_value: int = 0
var applied: bool = false
var apply_tile_state_cb: Callable = Callable() # (tile_x, tile_y, state_key, use_virtual_set, randomize_frame)


# @orig_method: 0x00752EEB CMapActionState::CMapActionState
# @c_ref: ca_part1.c:sub_752EEB (L693533-693543)
func _init(p_action_id: int = -1, p_tile_x: int = 0, p_tile_y: int = 0, p_state_index: int = 0, p_use_virtual: bool = false, p_randomize_frame: bool = false) -> void:
	super._init(p_action_id)
	tile_x = p_tile_x
	tile_y = p_tile_y
	state_key = p_state_index
	use_virtual_set = p_use_virtual
	randomize_frame = p_randomize_frame
	state_value = p_state_index
	applied = false


# @orig_method: 0x00752F37 CMapActionState::~CMapActionState
# @c_ref: ca_part1.c:sub_752F37 (L693546-693550)
func dispose() -> void:
	is_bound_state = 0


# @orig_method: 0x00752F7A CMapActionState::Execute
# @c_ref: ca_part1.c:sub_752F7A (L693562-693630)
func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	if apply_tile_state_cb.is_valid():
		apply_tile_state_cb.call(tile_x, tile_y, state_key, use_virtual_set, randomize_frame)
	applied = true
	is_bound_state = 2
	return true
