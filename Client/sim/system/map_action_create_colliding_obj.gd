# @orig_class: CMapActionCreateCollidingObj
# @c_ref: ca_part1.c:sub_76E414 (L717794-717808 ctor), sub_76E3CD (L717772-717776 dtor), sub_76E410 (L717788-717791), sub_76E481 (L717820-717830 tile check)
# @status: partial
class_name MapActionCreateCollidingObj
extends MapAction

# Exact C layout initialized in sub_76E414 (ca_part1.c:717797-717806)
var c_field_7: int = -1
var c_field_8: int = 0
var c_field_9: int = 0
var c_field_10: int = 0
var c_field_11: int = 0
var c_field_12: int = 0
var c_field_13: int = 0
var c_field_14: int = 0 # returned by sub_76E410

# Local wrapper fields
var object_id: int = -1
var spawn_tile: Vector2i = Vector2i.ZERO
var blocking: bool = true
var created: bool = false


# @orig_method: 0x0076E414 CMapActionCreateCollidingObj::CMapActionCreateCollidingObj
# @c_ref: ca_part1.c:sub_76E414 (L717794-717808)
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	c_field_7 = -1
	c_field_8 = 0
	c_field_9 = 0
	c_field_10 = 0
	c_field_11 = 0
	c_field_12 = 0
	c_field_13 = 0
	c_field_14 = 0
	object_id = -1
	spawn_tile = Vector2i.ZERO
	blocking = true
	created = false


# @orig_method: 0x0076E3CD CMapActionCreateCollidingObj::~CMapActionCreateCollidingObj
# @c_ref: ca_part1.c:sub_76E3CD (L717772-717776)
func dispose() -> void:
	is_bound_state = 0


# @orig_method: 0x0076E410 CMapActionCreateCollidingObj::GetAttr14 (+20)
func get_attr_14_c() -> int:
	return c_field_14


# @orig_method: 0x0076E5A1 CMapActionCreateCollidingObj::ResolveSpawnTile (+16)
# @c_ref: ca_part1.c:sub_76E5A1: c_field_7==0 -> absolute (c_field_12, c_field_13); c_field_7==1 -> owner_pos + (c_field_12, c_field_13)
func resolve_spawn_tile_c(owner_tile: Vector2i = Vector2i.ZERO) -> Vector2i:
	if c_field_7 == 0:
		spawn_tile = Vector2i(c_field_12, c_field_13)
	elif c_field_7 == 1:
		spawn_tile = Vector2i(owner_tile.x + c_field_12, owner_tile.y + c_field_13)
	return spawn_tile


# TODO_VERIFY: full C tile occupancy check (sub_76E481) & colliding object packet emission in sub_76E5A1.
func execute(delta_ms: int, owner_tile: Vector2i = Vector2i.ZERO) -> bool:
	var _dt: int = delta_ms
	if c_field_7 == 0 or c_field_7 == 1:
		resolve_spawn_tile_c(owner_tile)
	created = true
	is_bound_state = 2
	return true

