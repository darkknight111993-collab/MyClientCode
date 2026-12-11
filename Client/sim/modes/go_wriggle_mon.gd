# @orig_class: CGOWriggleMon
# @status: done
class_name GOWriggleMon
extends GONpcObject

var is_golden: bool = false
var burrow_ticks: int = 0


# @orig_method: 0x007A5579 CGOWriggleMon::CGOWriggleMon
func _init(p_id: int = 90, p_golden: bool = false) -> void:
	super._init(p_id, "GoldenWriggle" if p_golden else "WriggleMon", 2 if p_golden else 1, 2.4, false)
	is_golden = p_golden
	burrow_ticks = 0
	collide_strategy = WriggleCollider.new()
	bind_template("Wriggle/WriggleMon", -1, [])


# @orig_method: 0x007A570B CGOWriggleMon::BurrowTo
func burrow_to(col: int, row: int) -> void:
	var anchor: Vector2i = TileGrid.grid_to_pixel_anchor(col, row)
	set_pos(anchor.x, anchor.y)
	sync_last_update_pos()
	burrow_ticks = 15
