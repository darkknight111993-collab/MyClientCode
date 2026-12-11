# @orig_class: CShopActionWait
# @status: done
class_name ShopActionWait
extends ShopAction

var elapsed_ms: int = 0
var wait_duration_ms: int = 0


# @orig_method: 0x007EEEF8 CShopActionWait::CShopActionWait
func _init(p_wait_ms: int = 0) -> void:
	super._init()
	elapsed_ms = 0
	wait_duration_ms = maxi(p_wait_ms, 0)


# @orig_method: 0x007EEF4C CShopActionWait::Execute
func execute(delta_ms: int) -> bool:
	elapsed_ms += maxi(delta_ms, 0)
	is_completed = elapsed_ms >= wait_duration_ms
	return is_completed


func reset() -> void:
	super.reset()
	elapsed_ms = 0
