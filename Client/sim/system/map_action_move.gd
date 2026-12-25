# @orig_class: CMapActionMove
# @c_ref: ca_part1.c:sub_7722D6 (L720302-720319 ctor), sub_77229B (L720294-720299 dtor)
# @status: partial
class_name MapActionMove
extends MapAction

# Exact C layout initialized in sub_7722D6 (ca_part1.c:720306-720317)
var c_field_7: int = -1
var c_field_8: int = 0
var c_field_9: int = -1
var c_field_10: int = -1
var c_field_11: int = -1
var c_field_12: int = -1
var c_field_13: int = -1
var c_field_14: int = -1
var c_field_15: int = -1
var c_field_16: int = 0
var c_field_17: int = 0

# Local wrapper fields
var target_object_id: int = -1
var destination_tile: Vector2i = Vector2i.ZERO
var move_speed: int = 120
var arrived: bool = false


# @orig_method: 0x007722D6 CMapActionMove::CMapActionMove
# @c_ref: ca_part1.c:sub_7722D6 (L720302-720319)
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	c_field_7 = -1
	c_field_8 = 0
	c_field_9 = -1
	c_field_10 = -1
	c_field_11 = -1
	c_field_12 = -1
	c_field_13 = -1
	c_field_14 = -1
	c_field_15 = -1
	c_field_16 = 0
	c_field_17 = 0
	target_object_id = -1
	destination_tile = Vector2i.ZERO
	move_speed = 120
	arrived = false


# @orig_method: 0x0077229B CMapActionMove::~CMapActionMove
# @c_ref: ca_part1.c:sub_77229B (L720294-720299)
func dispose() -> void:
	is_bound_state = 0


# @c_ref: Drive vtables.txt CMapActionMove (+12=sub_77234D XML parse, +24=sub_7720B5 Execute, +28=sub_771F6A)
# @orig_method: 0x007720B5 CMapActionMove::Execute (+24)
# TODO_VERIFY: full NPC path step helpers (sub_772026 / sub_771D71) inside sub_7720B5 (100L).
var last_move_mode: int = -1


func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	last_move_mode = c_field_9
	arrived = true
	is_bound_state = 2
	return true

