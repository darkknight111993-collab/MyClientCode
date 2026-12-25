# @orig_class: CMapActionRabbitCreate
# @c_ref: ca_part1.c:sub_77FAEE (L731837-731845 ctor), sub_77FB25 (L731848-731851 dtor -> sub_7DF533), sub_77FB74 (L731863-731909 XML aObjclass), sub_77FC54 (L731912-731958 execute)
# @status: verified
class_name MapActionRabbitCreate
extends MapAction

# Verified from sub_77FC54 (ca_part1.c:L731933-731954)
const QUERY_DEFAULT_OBJ_CLASS: int = 10 # vtable+48(10, 0, &obj_class)
const QUERY_SPAWN_POS: int = 2          # vtable+48(2, 0, &pos)
const SPAWN_DISPATCH_OPCODE: int = 10   # sub_884E6E(10, payload)
const SPAWN_PAYLOAD_FLAG: int = 2       # v12 = 2

# Exact C layout (sub_77FAEE): this[7..9] = -1
var field_7: int = -1   # this[7]
var field_8: int = -1   # this[8]
var obj_class: int = -1 # this[9] (+36) (XML aObjclass in sub_77FB74)
var last_spawn_payload: Dictionary = {}

# Callbacks for sub_77FC54
var query_cb: Callable = Callable()           # (query_id: int, arg: int) -> Variant
var lookup_template_cb: Callable = Callable() # sub_77E74A(obj_class) -> Dictionary/null
var dispatch_spawn_cb: Callable = Callable()  # sub_884E6E(10, payload)


# @orig_method: 0x0077FAEE CMapActionRabbitCreate::CMapActionRabbitCreate
# @c_ref: ca_part1.c:sub_77FAEE (L731837-731845)
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	field_7 = -1
	field_8 = -1
	obj_class = -1
	last_spawn_payload = {}


# @orig_method: 0x0077FB25 CMapActionRabbitCreate::~CMapActionRabbitCreate
# @c_ref: ca_part1.c:sub_77FB25 (L731848-731851)
func dispose() -> void:
	last_spawn_payload = {}
	is_bound_state = 0


# @orig_method: 0x0077FC54 CMapActionRabbitCreate::Execute
# @c_ref: ca_part1.c:sub_77FC54 (L731912-731958)
func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	last_spawn_payload = {}
	if obj_class == -1 and query_cb.is_valid():
		obj_class = int(query_cb.call(QUERY_DEFAULT_OBJ_CLASS, 0))
	if lookup_template_cb.is_valid():
		var tmpl: Variant = lookup_template_cb.call(obj_class)
		if tmpl != null:
			var pos: Vector2i = Vector2i.ZERO
			if query_cb.is_valid():
				var raw_pos: Variant = query_cb.call(QUERY_SPAWN_POS, 0)
				if raw_pos is Vector2i:
					pos = raw_pos
			var v13: int = int(tmpl.get("field_55", 0)) if tmpl is Dictionary else 0
			last_spawn_payload = {
				"dispatch_opcode": SPAWN_DISPATCH_OPCODE,
				"pos_x": pos.x & 0xFFFF,
				"pos_y": pos.y & 0xFFFF,
				"flag": SPAWN_PAYLOAD_FLAG,
				"template_field_55": v13,
				"reserved": 0,
				"obj_class": obj_class,
			}
			if dispatch_spawn_cb.is_valid():
				dispatch_spawn_cb.call(SPAWN_DISPATCH_OPCODE, last_spawn_payload)
	is_bound_state = 2
	return true
