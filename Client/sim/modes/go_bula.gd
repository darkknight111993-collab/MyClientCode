# @orig_class: CGOBula
# @status: done
class_name GOBula
extends GONpcObject

var teleport_cooldown: int = 0


# @orig_method: 0x007448EA CGOBula::CGOBula
func _init(p_id: int = 70) -> void:
	super._init(p_id, "Bula", 8, 2.5, true)
	teleport_cooldown = 0
	collide_strategy = AttackMonCollider.new()
	bind_template("Character/Bula", -1, [])


func teleport_to_cell(col: int, row: int) -> bool:
	if teleport_cooldown > 0:
		return false
	teleport_cooldown = 90
	var anchor: Vector2i = TileGrid.grid_to_pixel_anchor(col, row)
	set_pos(anchor.x, anchor.y)
	sync_last_update_pos()
	return true
