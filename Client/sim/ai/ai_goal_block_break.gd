# @orig_class: CAIGoalBlockBreak
# @status: done
class_name AIGoalBlockBreak
extends AIGoalComposite

var bomb_placed: bool = false


# @orig_method: 0x0078B196 CAIGoalBlockBreak::CAIGoalBlockBreak
func _init(p_owner: AIPlayer = null) -> void:
	super._init(p_owner, GOAL_BLOCK_BREAK)
	bomb_placed = false


func activate() -> void:
	super.activate()
	remove_all_subgoals()
	bomb_placed = false
	if owner_player == null:
		status = STATUS_FAILED
		return
	var spot: Vector2i = owner_player.find_nearest_box_spot(64)
	if spot.x < 0:
		status = STATUS_FAILED
		return
	target_cell = spot
	if spot != owner_player.get_cell():
		add_subgoal(AIGoalMove.new(owner_player, spot, true))


# @orig_method: 0x0078B272 CAIGoalBlockBreak::Process
func process() -> int:
	activate_if_inactive()
	if status != STATUS_ACTIVE or owner_player == null:
		return status
	if owner_player.is_cell_threatened(owner_player.get_cell()):
		status = STATUS_FAILED
		return status
	if not subgoals.is_empty():
		var sub_res: int = process_subgoals()
		if sub_res == STATUS_FAILED:
			status = STATUS_FAILED
			return status
		if sub_res == STATUS_ACTIVE:
			return status
	var cur: Vector2i = owner_player.get_cell()
	if not bomb_placed:
		if owner_player.collider.has_adjacent_box(cur) and owner_player.can_place_bomb and owner_player.can_escape_from_bomb_here():
			owner_player.want_place_bomb = true
			bomb_placed = true
			status = STATUS_COMPLETED
		else:
			status = STATUS_FAILED
	else:
		status = STATUS_COMPLETED
	return status
