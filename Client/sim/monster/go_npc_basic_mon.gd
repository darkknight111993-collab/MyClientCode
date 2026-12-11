# @orig_class: CGONpcBasicMon
# @status: done
class_name GONpcBasicMon
extends GONpcObject


# @orig_method: 0x0075ED92 CGONpcBasicMon::CGONpcBasicMon
func _init(p_id: int = 1) -> void:
	super._init(p_id, "BasicMon", 1, 2.0, false)
	collide_strategy = BasicMonCollider.new()
	bind_template("Monster/BasicMon", -1, [])


# @orig_method: 0x0075F186 CGONpcBasicMon::StepBasic
func step_basic(grid: TileGrid, bombers: Array[GOBomber]) -> void:
	step_monster(grid, bombers)
