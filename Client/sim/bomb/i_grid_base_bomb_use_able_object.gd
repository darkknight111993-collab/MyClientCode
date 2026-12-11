# @orig_class: IGridBaseBombUseAbleObject
# @status: done
class_name IGridBaseBombUseAbleObject
extends RefCounted


# @orig_method: 0x00577A2E IGridBaseBombUseAbleObject::IGridBaseBombUseAbleObject
func _init() -> void:
	pass


# @orig_method: 0x005785B1 IGridBaseBombUseAbleObject::ResetOrInitBombs
func reset_bombs(_bomb_type: int = 0) -> void:
	pass


# @orig_method: 0x005787AE IGridBaseBombUseAbleObject::SetBombStats
func set_bomb_stats(_cur_count: int, _max_count: int, _cur_power: int, _max_power: int) -> void:
	pass


# @orig_method: 0x00577AD6 IGridBaseBombUseAbleObject::AllocateBombPool
func allocate_bomb_pool(_pool_size: int) -> void:
	pass


# @orig_method: 0x00577B96 IGridBaseBombUseAbleObject::GetBombPoolPtr
func get_bomb_pool() -> Array:
	return []


func get_bomb_slot(_idx: int) -> Variant:
	return null


func get_grid_pos() -> Vector2i:
	return Vector2i.ZERO


func is_special_flag() -> bool:
	return false


func get_owner_id() -> int:
	return -1


func get_owner_type() -> int:
	return 0


func get_active_bombs() -> int:
	return 0


func get_max_bombs() -> int:
	return 0


func can_place_bomb(_row: int = 0, _col: int = 0) -> bool:
	return false


func spawn_bomb(_row: int, _col: int, _bomb_type: int = 0, _flags_override: int = -1) -> Variant:
	return null
