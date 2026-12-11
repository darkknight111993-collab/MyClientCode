# @orig_class: CAIGoalGetItem
# @status: done
class_name AIGoalGetItem
extends AIGoalComposite


# @orig_method: 0x0078DD12 CAIGoalGetItem::CAIGoalGetItem
func _init(p_owner: AIPlayer = null) -> void:
	super._init(p_owner, GOAL_GET_ITEM)


func activate() -> void:
	super.activate()
	remove_all_subgoals()
	if owner_player == null:
		status = STATUS_FAILED
		return
	var item_cell: Vector2i = owner_player.find_nearest_safe_item()
	if item_cell.x < 0:
		status = STATUS_FAILED
		return
	target_cell = item_cell
	if item_cell == owner_player.get_cell():
		status = STATUS_COMPLETED
		return
	add_subgoal(AIGoalMove.new(owner_player, item_cell, true))


# @orig_method: 0x0078DE14 CAIGoalGetItem::Process
func process() -> int:
	activate_if_inactive()
	if status != STATUS_ACTIVE or owner_player == null:
		return status
	if owner_player.is_cell_threatened(owner_player.get_cell()):
		status = STATUS_FAILED
		return status
	if target_cell.x < 0 or owner_player.is_cell_threatened(target_cell):
		status = STATUS_FAILED
		return status
	if not _item_still_present(target_cell):
		status = STATUS_COMPLETED
		return status
	status = process_subgoals()
	return status


func _item_still_present(cell: Vector2i) -> bool:
	for it: Dictionary in owner_player.field_items:
		if int(it.get("col", -1)) == cell.x and int(it.get("row", -1)) == cell.y:
			return true
	return false
