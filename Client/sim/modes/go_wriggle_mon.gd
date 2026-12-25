# @orig_class: CGOWriggleMon
# @c_ref: ca_part1.c:sub_7A5579 (L767872 ctor -> CGONpcObject::sub_5B9646), sub_7A570B (L767955 dtor)
# @status: partial
class_name GOWriggleMon
extends GONpcObject

var is_golden: bool = false
var burrow_ticks: int = 0


# @orig_method: 0x007A5579 CGOWriggleMon::CGOWriggleMon
# NOTE: No standalone Wriggle/WriggleMon asset exists on Drive fx/, OT, or strings.txt.
func _init(p_id: int = 90, p_golden: bool = false) -> void:
	super._init(p_id, "GoldenWriggle" if p_golden else "WriggleMon", 2 if p_golden else 1, 2.4, false)
	is_golden = p_golden
	burrow_ticks = 0
	collide_strategy = WriggleCollider.new()


# TODO_VERIFY: exact burrow helper (previously mis-anchored to ~CGOWriggleMon dtor 0x007A570B).
func burrow_to(col: int, row: int) -> void:
	var anchor: Vector2i = TileGrid.grid_to_pixel_anchor(col, row)
	set_pos(anchor.x, anchor.y)
	sync_last_update_pos()
	burrow_ticks = 15
