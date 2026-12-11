# @orig_class: CGONpcBounceMon
# @status: done
class_name GONpcBounceMon
extends GONpcObject

var bounce_count: int = 0


# @orig_method: 0x007620F2 CGONpcBounceMon::CGONpcBounceMon
func _init(p_id: int = 4) -> void:
	super._init(p_id, "BounceMon", 2, 3.0, false)
	bounce_count = 0
	collide_strategy = BounceMonCollider.new()
	bind_template("Monster/BounceMon", -1, [])


# @orig_method: 0x00762328 CGONpcBounceMon::BounceReverse
func bounce_reverse() -> int:
	bounce_count += 1
	match move_dir:
		GOBomberBase.DIR_LEFT:
			move_dir = GOBomberBase.DIR_RIGHT
		GOBomberBase.DIR_RIGHT:
			move_dir = GOBomberBase.DIR_LEFT
		GOBomberBase.DIR_UP:
			move_dir = GOBomberBase.DIR_DOWN
		_:
			move_dir = GOBomberBase.DIR_UP
	return move_dir
