# @orig_class: CShopAction
# @status: done
class_name ShopAction
extends RefCounted

var is_completed: bool = false


# @orig_method: 0x007EEEE6 CShopAction::CShopAction
func _init() -> void:
	is_completed = false


# @orig_method: 0x007EEEEF CShopAction::~CShopAction
func dispose() -> void:
	is_completed = true


func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	is_completed = true
	return true


func reset() -> void:
	is_completed = false
