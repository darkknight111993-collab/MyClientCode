# @orig_class: CGORabbitCatchHeadcount
# @status: done
class_name GORabbitCatchHeadcount
extends GODisplay

var remaining_rabbits: int = 0


# @orig_method: 0x0077BF0C CGORabbitCatchHeadcount::CGORabbitCatchHeadcount
func _init() -> void:
	super._init("RABBITS LEFT", true)
	remaining_rabbits = 0


# @orig_method: 0x0077BEA2 CGORabbitCatchHeadcount::SetRemaining
func set_remaining(count: int) -> void:
	remaining_rabbits = maxi(count, 0)
	set_value(remaining_rabbits, "LEFT:%d" % remaining_rabbits)
