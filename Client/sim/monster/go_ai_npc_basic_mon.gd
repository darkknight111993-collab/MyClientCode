# @orig_class: CGOAINpcBasicMon
# @c_ref: ca_part1.c:sub_75A420 (L700619 ctor -> CGONpcBasicMon::sub_75F186)
# @status: partial
class_name GOAINpcBasicMon
extends GONpcBasicMon

var ai_adapter: AIMonsterAdapter = null


# @orig_method: 0x0075A420 CGOAINpcBasicMon::CGOAINpcBasicMon
# NOTE: No standalone Monster/AIBasicMon asset exists on Drive fx/, OT, or strings.txt.
func _init(p_id: int = 40) -> void:
	super._init(p_id)
	monster_name = "AINpcBasicMon"
	max_hp = 2
	hp = 2
	move_speed = 2.2
	ai_adapter = AIMonsterAdapter.new(p_id, 8)


func step_with_adapter(grid: TileGrid, bombers: Array[GOBomber]) -> int:
	if not is_valid or hp <= 0:
		return -1
	var dir: int = ai_adapter.update_target(get_grid_cell(), bombers, grid)
	if dir >= 0:
		move_dir = dir
		var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[dir]
		set_pos(pos_x + delta.x * int(move_speed), pos_y + delta.y * int(move_speed))
	return dir
