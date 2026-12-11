# @orig_class: CAIGoalFight
# @status: done
class_name AIGoalFight
extends AIGoalComposite

var target_enemy: GOBomber = null
var engaged_ticks: int = 0


# @orig_method: 0x0078DB22 CAIGoalFight::CAIGoalFight
func _init(p_owner: AIPlayer = null) -> void:
	super._init(p_owner, GOAL_FIGHT)
	target_enemy = null
	engaged_ticks = 0


func activate() -> void:
	super.activate()
	remove_all_subgoals()
	engaged_ticks = 0
	if owner_player == null:
		status = STATUS_FAILED
		return
	target_enemy = owner_player.find_nearest_enemy()
	if target_enemy == null or target_enemy.is_dead:
		status = STATUS_FAILED
		return
	target_cell = target_enemy.get_grid_cell()
	if target_cell != owner_player.get_cell():
		add_subgoal(AIGoalMove.new(owner_player, target_cell, true))


# @orig_method: 0x0078DB22 CAIGoalFight::Process
func process() -> int:
	activate_if_inactive()
	if status != STATUS_ACTIVE or owner_player == null:
		return status
	if owner_player.is_cell_threatened(owner_player.get_cell()):
		status = STATUS_FAILED
		return status
	if target_enemy == null or target_enemy.is_dead:
		status = STATUS_COMPLETED
		return status

	engaged_ticks += 1
	var cur: Vector2i = owner_player.get_cell()
	var enemy_cell: Vector2i = target_enemy.get_grid_cell()
	var dist: int = AIBattleUtil.manhattan_dist(cur, enemy_cell)

	# Pop trapped enemy directly by walking onto their cell.
	if target_enemy.is_trapped:
		if cur == enemy_cell:
			status = STATUS_COMPLETED
			return status
		if subgoals.is_empty() or target_cell != enemy_cell:
			remove_all_subgoals()
			target_cell = enemy_cell
			add_subgoal(AIGoalMove.new(owner_player, enemy_cell, true))
		status = process_subgoals()
		return status

	# Place bomb if enemy is in blast line and we have a safe escape path.
	var in_line: bool = AIBattleUtil.is_in_blast_line(enemy_cell, cur, owner_player.bomb_power, owner_player.collider.tile_grid)
	if (in_line or dist <= 2) and owner_player.can_place_bomb and owner_player.can_escape_from_bomb_here():
		owner_player.want_place_bomb = true
		status = STATUS_COMPLETED
		return status

	if engaged_ticks > 20 or enemy_cell != target_cell:
		engaged_ticks = 0
		target_cell = enemy_cell
		remove_all_subgoals()
		add_subgoal(AIGoalMove.new(owner_player, enemy_cell, true))

	var sub_res: int = process_subgoals()
	if sub_res == STATUS_FAILED:
		status = STATUS_FAILED
	elif sub_res == STATUS_COMPLETED:
		status = STATUS_COMPLETED
	return status
