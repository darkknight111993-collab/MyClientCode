# @orig_class: CGOBubbleObject
# @status: done
class_name GOBubbleObject
extends GameObject

var grid_col: int = 0
var grid_row: int = 0
var contained_item_code: int = -1
var hp: int = 1
var lifetime_ticks: int = 180


# @orig_method: 0x014FB70A CGOBubbleObject::CGOBubbleObject
func _init() -> void:
	grid_col = 0
	grid_row = 0
	contained_item_code = -1
	hp = 1
	lifetime_ticks = 180
	bind_template("Game/BubbleObject", -1, [])


# @orig_method: 0x014FBC2D CGOBubbleObject::SpawnAtCell
func spawn_at_cell(col: int, row: int, item_code: int = -1, duration_ticks: int = 180) -> void:
	grid_col = col
	grid_row = row
	contained_item_code = item_code
	hp = 1
	lifetime_ticks = maxi(duration_ticks, 1)
	var anchor: Vector2i = TileGrid.grid_to_pixel_anchor(col, row)
	set_pos(anchor.x, anchor.y)
	sync_last_update_pos()
	set_valid(true)


func take_hit() -> int:
	if not is_valid:
		return -1
	hp -= 1
	if hp <= 0:
		set_valid(false)
		return contained_item_code
	return -1


func step_object() -> bool:
	if not is_valid:
		return false
	step_anim()
	lifetime_ticks -= 1
	if lifetime_ticks <= 0:
		set_valid(false)
	return is_valid
