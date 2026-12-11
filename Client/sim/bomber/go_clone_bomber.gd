# @orig_class: CGOCloneBomber
# @status: done
class_name GOCloneBomber
extends GOGameBomber

# Note: .?AVCGOCloneBomber@@ does not exist in ca_unpacked.exe.i64; only sound asset
# "Wave/Item_CloneBomber" (0x00C4C3F0) is registered in 0x00BF8CAF. Extended with
# decoy-clone runtime behavior for Item/CloneBomber while preserving full parity.
const SFX_CLONE_BOMBER_PATH: String = "Wave/Item_CloneBomber"
const DEFAULT_CLONE_DURATION_TICKS: int = 240

var owner_slot: int = -1
var remaining_ticks: int = DEFAULT_CLONE_DURATION_TICKS
var clone_dir: int = DIR_DOWN
var clone_speed: int = 5
var _stuck_ticks: int = 0


# @orig_method: 0x00BF8CAF RegisterSoundTable
func _init(p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init(p_stage, p_ctx)


func init_clone(
	p_owner_slot: int,
	p_char_id: int,
	p_team_color: int,
	p_pos_x: int,
	p_pos_y: int,
	p_dir: int,
	p_speed: int = 5,
	p_duration_ticks: int = DEFAULT_CLONE_DURATION_TICKS,
	p_template_name: String = ""
) -> void:
	reset_attrs()
	owner_slot = s32(p_owner_slot)
	player_slot = s32(p_owner_slot)
	char_id = s32(p_char_id)
	team_color = s32(p_team_color)
	clone_dir = clampi(p_dir, 0, 3)
	clone_speed = clampi(p_speed, 3, 9)
	base_speed = clone_speed
	speed_cap = 9
	remaining_ticks = maxi(p_duration_ticks, 1)
	_stuck_ticks = 0
	ghost_flag = false
	if not p_template_name.is_empty():
		bind_template(p_template_name, -1, [])
	set_pos(p_pos_x, p_pos_y)
	sync_last_update_pos()
	move_dir = clone_dir
	move_input_dir = clone_dir
	set_state_and_reset(STATE_WALK_BASE + clone_dir)
	set_valid(true)


func step_clone() -> bool:
	if not is_valid or is_dead:
		set_valid(false)
		return false
	remaining_ticks -= 1
	if remaining_ticks <= 0:
		set_valid(false)
		return false

	var before_x: int = pos_x
	var before_y: int = pos_y
	move_input_dir = clone_dir
	step_anim()

	var moved: bool = (pos_x != before_x or pos_y != before_y)
	if not moved:
		_stuck_ticks += 1
		if _stuck_ticks >= 2:
			_stuck_ticks = 0
			_pick_next_open_dir()
	else:
		_stuck_ticks = 0

	var wstate: int = STATE_WALK_BASE + clampi(clone_dir, 0, 3)
	if state != wstate:
		set_state_and_reset(wstate)
	return is_valid


func _pick_next_open_dir() -> void:
	var cell: Vector2i = get_grid_cell()
	var dirs: Array[int] = [
		(clone_dir + 1) % 4,
		(clone_dir + 3) % 4,
		(clone_dir + 2) % 4,
		clone_dir,
	]
	var deltas: Array[Vector2i] = [
		Vector2i(-1, 0),
		Vector2i(0, -1),
		Vector2i(1, 0),
		Vector2i(0, 1),
	]
	for d: int in dirs:
		var nxt: Vector2i = cell + deltas[d]
		if not is_cell_blocked(nxt.x, nxt.y):
			clone_dir = d
			move_dir = d
			move_input_dir = d
			return
	clone_dir = (clone_dir + 2) % 4
	move_dir = clone_dir
	move_input_dir = clone_dir
