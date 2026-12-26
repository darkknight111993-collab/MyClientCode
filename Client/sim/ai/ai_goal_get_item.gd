# @orig_class: CAIGoalGetItem
# @status: done
class_name AIGoalGetItem
extends AIGoalComposite


var preferred_target: Vector2i = Vector2i(-1, -1)


# @orig_method: 0x0078DE14 CAIGoalGetItem::CAIGoalGetItem
func _init(p_owner: AIPlayer = null, p_preferred_target: Vector2i = Vector2i(-1, -1)) -> void:
	super._init(p_owner, GOAL_GET_ITEM)
	preferred_target = p_preferred_target


# @orig_method: 0x0078DD12 CAIGoalGetItem::~CAIGoalGetItem
func dispose() -> void:
	remove_all_subgoals()


# @orig_method: 0x0078DD65 CAIGoalGetItem::Activate
func activate() -> void:
	super.activate()
	remove_all_subgoals()
	if owner_player == null:
		status = STATUS_FAILED
		return
	var item_cell: Vector2i = Vector2i(-1, -1)
	if (
		preferred_target.x >= 0
		and not owner_player.is_cell_threatened(preferred_target)
		and _item_still_present(preferred_target)
	):
		item_cell = preferred_target
	else:
		item_cell = owner_player.find_nearest_safe_item()
	if item_cell.x < 0:
		status = STATUS_FAILED
		return
	target_cell = item_cell
	if item_cell == owner_player.get_cell():
		status = STATUS_COMPLETED
		return
	add_subgoal(AIGoalMove.new(owner_player, item_cell, true))


# @orig_method: 0x0078DCC5 CAIGoalGetItem::Process
func process() -> int:
	activate_if_inactive()
	if status != STATUS_ACTIVE or owner_player == null:
		return status
	if owner_player.is_bomber_in_danger():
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
