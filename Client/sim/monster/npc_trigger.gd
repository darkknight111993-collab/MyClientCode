# @orig_class: CNpcTrigger
# @status: done
class_name NpcTrigger
extends RefCounted

var trigger_id: int = 0
var trigger_cell: Vector2i = Vector2i.ZERO
var radius_cells: int = 2
var fired: bool = false
var repeatable: bool = false
var spawn_wave_id: int = 0


# @orig_method: 0x00577531 CNpcTrigger::CNpcTrigger
func _init(p_id: int = 0, p_cell: Vector2i = Vector2i.ZERO, p_radius: int = 2, p_wave_id: int = 1) -> void:
	trigger_id = p_id
	trigger_cell = p_cell
	radius_cells = maxi(p_radius, 0)
	fired = false
	repeatable = false
	spawn_wave_id = p_wave_id


# TODO_VERIFY: 0x00577584 is actually CBomberNpcTrigger::CBomberNpcTrigger (ca_part1.c:309879).
func check_proximity(bomber: GOBomber) -> bool:
	if bomber == null or bomber.is_dead:
		return false
	if fired and not repeatable:
		return false
	var dist: int = AIBattleUtil.manhattan_dist(bomber.get_grid_cell(), trigger_cell)
	if dist <= radius_cells:
		fired = true
		return true
	return false
