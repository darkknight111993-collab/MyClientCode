# @orig_class: CAIGoalPushBlock
# @status: done
class_name AIGoalPushBlock
extends AIGoalComposite

var push_dir: int = -1
var push_ticks: int = 0


# @orig_method: 0x0078ECBF CAIGoalPushBlock::CAIGoalPushBlock
func _init(p_owner: AIPlayer = null) -> void:
	super._init(p_owner, GOAL_PUSH_BLOCK)
	push_dir = -1
	push_ticks = 0


func activate() -> void:
	super.activate()
	remove_all_subgoals()
	push_dir = -1
	push_ticks = 0
	if owner_player == null or owner_player.collider.tile_grid == null:
		status = STATUS_FAILED
		return
	var cur: Vector2i = owner_player.get_cell()
	for d in range(4):
		var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[d]
		var box_c: int = cur.x + delta.x
		var box_r: int = cur.y + delta.y
		var beyond_c: int = box_c + delta.x
		var beyond_r: int = box_r + delta.y
		if owner_player.collider.is_box_movable_at(box_c, box_r) and owner_player.collider.is_walkable(beyond_c, beyond_r, cur):
			push_dir = d
			target_cell = Vector2i(box_c, box_r)
			add_subgoal(AIGoalMoveOneDir.new(owner_player, push_dir, 10))
			return
	status = STATUS_FAILED


# @orig_method: 0x0078ED6F CAIGoalPushBlock::Process
func process() -> int:
	activate_if_inactive()
	if status != STATUS_ACTIVE or owner_player == null:
		return status
	if owner_player.is_cell_threatened(owner_player.get_cell()):
		status = STATUS_FAILED
		return status
	push_ticks += 1
	status = process_subgoals()
	if push_ticks > 16 and status == STATUS_ACTIVE:
		status = STATUS_COMPLETED
	return status
