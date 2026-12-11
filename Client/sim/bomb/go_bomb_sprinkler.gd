# @orig_class: CGOBombSprinkler
# @status: done
class_name GOBombSprinkler
extends GameObject

var bomb_owner: BombOwner = null


# @orig_method: 0x0075244F CGOBombSprinkler::CGOBombSprinkler
func _init(p_stage: RefCounted = null) -> void:
	bomb_owner = BombOwner.new(p_stage)


func get_bomb_owner() -> BombOwner:
	return bomb_owner


func get_bomb_iface() -> IGridBaseBombUseAbleObject:
	return bomb_owner


func allocate_bomb_pool(pool_size: int) -> void:
	if bomb_owner != null:
		bomb_owner.allocate_bomb_pool(pool_size)


func reset_all_bombs(bomb_type: int = 0) -> void:
	if bomb_owner != null:
		bomb_owner.reset_bombs(bomb_type)


func set_bomb_stats(cur_count: int, max_count: int, cur_power: int, max_power: int) -> void:
	if bomb_owner != null:
		bomb_owner.set_bomb_stats(cur_count, max_count, cur_power, max_power)


# @orig_method: 0x00579E30 CGOBombSprinkler::TryPlaceBomb
func try_place_bomb(row: int, col: int, bomb_type: int = 16, flags_override: int = -1) -> GOBomb:
	if bomb_owner == null:
		return null
	return bomb_owner.try_place_bomb(row, col, bomb_type, flags_override)


# @orig_method: 0x00752562 CGOBombSprinkler::Render
func can_draw() -> bool:
	return false
