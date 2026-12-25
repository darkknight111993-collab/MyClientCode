# @orig_class: CMapActionMissileAttack
# @c_ref: ca_part1.c:sub_76F478 (L718423-718443 ctor), sub_76F4D5 (L718446-718450 dtor), sub_76F555 (L718475-718478)
# @status: partial
class_name MapActionMissileAttack
extends MapAction

# Exact C float array layout verified in sub_76F478 (ca_part1.c:718426-718441):
# this[7] = NAN, this[8..21] = 0.0 (14 floats)
var c_field_7: float = NAN
var c_floats_8_21: Array[float] = []

# Local wrapper fields
var origin_tile: Vector2i = Vector2i.ZERO
var target_tile: Vector2i = Vector2i.ZERO
var missile_speed: int = 240
var launched: bool = false


# @orig_method: 0x0076F478 CMapActionMissileAttack::CMapActionMissileAttack
# @c_ref: ca_part1.c:sub_76F478 (L718423-718443)
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	c_field_7 = NAN
	c_floats_8_21 = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
	origin_tile = Vector2i.ZERO
	target_tile = Vector2i.ZERO
	missile_speed = 240
	launched = false


# @orig_method: 0x0076F4D5 CMapActionMissileAttack::~CMapActionMissileAttack
# @c_ref: ca_part1.c:sub_76F4D5 (L718446-718450)
func dispose() -> void:
	is_bound_state = 0


# @c_ref: ca_part1.c:sub_76EF54 (XML "option", "optionpos", "strength", "absolutepos" -> this[15]=0), Drive vtables.txt (+12=sub_76F803, +16=sub_76F6AC, +20=sub_76F555)
const XML_OPTION_ABSOLUTE_POS: String = "absolutepos"

var option_mode: int = -1 # this[15] in sub_76EF54 (0 when "absolutepos")


# @orig_method: 0x0076EF54 CMapActionMissileAttack::ParseOptionXml
func parse_option_xml_c(attrs: Dictionary) -> void:
	option_mode = -1
	var opt: String = str(attrs.get("option", ""))
	if opt == XML_OPTION_ABSOLUTE_POS:
		option_mode = 0


# TODO_VERIFY: full C missile trajectory & packet launch (sub_76F6AC, 101L) not yet ported.
func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	launched = true
	is_bound_state = 2
	return true

