# @orig_class: CGORabbit
# @status: done
class_name GORabbit
extends GONpcObject

var captured: bool = false
var captured_by_slot: int = -1


# @orig_method: 0x0077BB1C CGORabbit::CGORabbit
func _init(p_id: int = 80) -> void:
	super._init(p_id, "Rabbit", 1, 2.8, false)
	captured = false
	captured_by_slot = -1
	collide_strategy = RabbitCollider.new()
	bind_template("Rabbit/Rabbit", -1, [])


# @orig_method: 0x0077BC08 CGORabbit::Capture
func capture(by_slot: int) -> bool:
	if captured or not is_valid:
		return false
	captured = true
	captured_by_slot = by_slot
	set_valid(false)
	return true
