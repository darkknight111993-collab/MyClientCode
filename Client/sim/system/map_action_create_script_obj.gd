# @orig_class: CMapActionCreateScriptObj
# @c_ref: ca_part1.c:sub_7705C7 (L718950-718962 ctor), sub_77060B (L718965-718970 dtor)
# @status: partial
class_name MapActionCreateScriptObj
extends MapAction

# Exact C layout initialized in sub_7705C7 (ca_part1.c:718954-718961)
var c_field_7: int = 0
var c_field_8: int = -1
var c_field_9: int = -1
var c_field_10: int = -1
var c_items_11: Array = [] # vector at this[11..13], freed in sub_77060B via sub_4127DD

# Local wrapper fields
var script_obj_id: int = -1
var script_name: String = ""
var spawn_tile: Vector2i = Vector2i.ZERO
var created: bool = false


# @orig_method: 0x007705C7 CMapActionCreateScriptObj::CMapActionCreateScriptObj
# @c_ref: ca_part1.c:sub_7705C7 (L718950-718962)
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	c_field_7 = 0
	c_field_8 = -1
	c_field_9 = -1
	c_field_10 = -1
	c_items_11 = []
	script_obj_id = -1
	script_name = ""
	spawn_tile = Vector2i.ZERO
	created = false


# @orig_method: 0x0077060B CMapActionCreateScriptObj::~CMapActionCreateScriptObj
# @c_ref: ca_part1.c:sub_77060B (L718965-718970)
func dispose() -> void:
	c_items_11.clear()
	is_bound_state = 0


# @c_ref: ca_part1.c:sub_77092B (vtable+16): if c_field_7==1 -> c_field_8 = owner_script_id; refuses spawn if active script objects >= 0x78 (120)
const MAX_SCRIPT_OBJECTS: int = 120 # 0x78 in sub_77092B


# @orig_method: 0x0077092B CMapActionCreateScriptObj::Execute (+16)
# TODO_VERIFY: full template lookup (sub_4A0C94) & object instantiation in sub_77092B.
func execute(delta_ms: int, active_object_count: int = 0, owner_script_id: int = -1) -> bool:
	var _dt: int = delta_ms
	if c_field_7 == 1 and owner_script_id >= 0:
		c_field_8 = owner_script_id
	if active_object_count >= MAX_SCRIPT_OBJECTS:
		created = false
		is_bound_state = 2
		return true
	created = true
	is_bound_state = 2
	return true

