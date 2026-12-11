# @orig_class: CGONpcMonEgg
# @status: done
class_name GONpcMonEgg
extends GONpcObject

var hatch_ticks: int = 120
var hatched: bool = false


# @orig_method: 0x00764E63 CGONpcMonEgg::CGONpcMonEgg
func _init(p_id: int = 12, p_hatch_ticks: int = 120) -> void:
	super._init(p_id, "MonEgg", 1, 0.0, false)
	hatch_ticks = maxi(p_hatch_ticks, 1)
	hatched = false
	collide_strategy = EggMonCollider.new()
	bind_template("Monster/MonEgg", -1, [])


# @orig_method: 0x0076523B CGONpcMonEgg::StepHatch
func step_hatch() -> GONpcBasicMon:
	if not is_valid or hatched or hp <= 0:
		return null
	hatch_ticks -= 1
	if hatch_ticks <= 0:
		hatched = true
		set_valid(false)
		var mon: GONpcBasicMon = GONpcBasicMon.new(npc_id + 1000)
		var c: Vector2i = get_grid_cell()
		mon.spawn_at_cell(c.x, c.y)
		return mon
	return null
