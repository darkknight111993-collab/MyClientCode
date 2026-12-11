# @orig_class: CGONpcBlueMon
# @status: done
class_name GONpcBlueMon
extends GONpcObject


# @orig_method: 0x0075F7DC CGONpcBlueMon::CGONpcBlueMon
func _init(p_id: int = 3) -> void:
	super._init(p_id, "BlueMon", 2, 2.2, false)
	collide_strategy = BlueMonCollider.new()
	bind_template("Monster/BlueMon", -1, [])


# @orig_method: 0x0075F850 CGONpcBlueMon::CanPhaseBox
func can_phase_box() -> bool:
	return collide_strategy.ignore_boxes
