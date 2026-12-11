# @orig_class: CGOAINpcBasicMon
# @status: done
class_name GOAINpcBasicMon
extends GONpcObject

var ai_adapter: AIMonsterAdapter = null


# @orig_method: 0x0075A420 CGOAINpcBasicMon::CGOAINpcBasicMon
func _init(p_id: int = 40) -> void:
	super._init(p_id, "AINpcBasicMon", 2, 2.2, false)
	ai_adapter = AIMonsterAdapter.new(p_id, 8)
	collide_strategy = BasicMonCollider.new()
	bind_template("Monster/AIBasicMon", -1, [])


func step_with_adapter(grid: TileGrid, bombers: Array[GOBomber]) -> int:
	if not is_valid or hp <= 0:
		return -1
	var dir: int = ai_adapter.update_target(get_grid_cell(), bombers, grid)
	if dir >= 0:
		move_dir = dir
		var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[dir]
		set_pos(pos_x + delta.x * int(move_speed), pos_y + delta.y * int(move_speed))
	return dir
