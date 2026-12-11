# @orig_class: CBomberAttrEvent
# @status: done
class_name BomberAttrEvent
extends RefCounted

const EVENT_TYPE_BOMBER_ATTR: int = 6

var event_type: int = EVENT_TYPE_BOMBER_ATTR
var target_name: String = ""
var param_a: int = 0
var param_b: int = 0
var param_c: int = 0
var param_d: int = 0
var registered: bool = false


static func u16(v: int) -> int:
	return v & 0xFFFF


# @orig_method: 0x009BA203 CBomberAttrEvent::CBomberAttrEvent
func _init(
	p_a: int = 0,
	p_b: int = 0,
	p_c: int = 0,
	p_d: int = 0,
	p_target_name: String = ""
) -> void:
	event_type = EVENT_TYPE_BOMBER_ATTR
	param_a = u16(p_a)
	param_b = u16(p_b)
	param_c = u16(p_c)
	param_d = u16(p_d)
	target_name = p_target_name
	registered = true


# @orig_method: 0x009BA27D CBomberAttrEvent::CreateBomberAttrEvent
static func create_from_struct(
	v2_b: int,
	v3_c: int,
	v5_d: int,
	v6_a: int,
	p_target_name: String = ""
) -> BomberAttrEvent:
	return BomberAttrEvent.new(v6_a, v2_b, v3_c, v5_d, p_target_name)


# @orig_method: 0x009BA2F5 CBomberAttrEvent::FormatPayload
func format_payload() -> String:
	return "%d %d %d %d %s" % [param_a, param_b, param_c, param_d, target_name]


# @orig_method: 0x009BA193 CBomberAttrEvent::~CBomberAttrEvent
func unregister() -> void:
	registered = false
