# @orig_class: CCollisionDetect
# @c_ref: ca_part1.c:589907-590087 (code_0295.c: sub_6DAF1E ctor, sub_6DAF4A dtor, sub_6DB03A segment intersect, sub_6DB298 point-in-rect)
# @status: partial
class_name CollisionDetect
extends RefCounted

# TODO_VERIFY: exact .rdata float value of dbl_C54260 (vertical-line slope sentinel) via IDA MCP / binary .rdata dump.
const VERTICAL_SLOPE_SENTINEL: float = 1e30


# @orig_method: 0x006DAF1E CCollisionDetect::CCollisionDetect
# @c_ref: ca_part1.c:589907-589912 (sub_6DAF1E)
func _init() -> void:
	pass


# @orig_method: 0x006DAF4A CCollisionDetect::~CCollisionDetect
# @c_ref: ca_part1.c:589915-589919 (sub_6DAF4A)
func dispose() -> void:
	pass


# @orig_method: 0x006DB298 CCollisionDetect::PointInRect
# @c_ref: ca_part1.c:590084-590087 (sub_6DB298 -> sub_A21440)
static func point_in_rect(rect: Rect2i, pt: Vector2i) -> bool:
	return rect.has_point(pt)


# @orig_method: 0x006DB03A CCollisionDetect::SegmentIntersect
# @c_ref: ca_part1.c:589931-590081 (sub_6DB03A)
@warning_ignore("integer_division")
static func segment_intersect(a1: Vector2i, a2: Vector2i, b1: Vector2i, b2: Vector2i) -> Dictionary:
	var ra := Rect2i(mini(a1.x, a2.x), mini(a1.y, a2.y), absi(a2.x - a1.x) + 1, absi(a2.y - a1.y) + 1)
	var rb := Rect2i(mini(b1.x, b2.x), mini(b1.y, b2.y), absi(b2.x - b1.x) + 1, absi(b2.y - b1.y) + 1)
	if not ra.intersects(rb):
		return {"hit": false, "point": Vector2.ZERO}

	# Orientation checks matching sub_6DB03A cross-product sign rejection.
	var o1: int = (a2.x - a1.x) * (b1.y - a1.y) - (a2.y - a1.y) * (b1.x - a1.x)
	var o2: int = (a2.x - a1.x) * (b2.y - a1.y) - (a2.y - a1.y) * (b2.x - a1.x)
	if (o1 > 0 and o2 > 0) or (o1 < 0 and o2 < 0):
		return {"hit": false, "point": Vector2.ZERO}

	var o3: int = (b2.x - b1.x) * (a1.y - b1.y) - (b2.y - b1.y) * (a1.x - b1.x)
	var o4: int = (b2.x - b1.x) * (a2.y - b1.y) - (b2.y - b1.y) * (a2.x - b1.x)
	if (o3 > 0 and o4 > 0) or (o3 < 0 and o4 < 0):
		return {"hit": false, "point": Vector2.ZERO}

	# C decompile lines 590018 & 590030 use signed integer division converted to double: (double)((a1.y - a2.y) / (a1.x - a2.x)).
	var m1: float = VERTICAL_SLOPE_SENTINEL if a1.x == a2.x else float((a1.y - a2.y) / (a1.x - a2.x))
	var m2: float = VERTICAL_SLOPE_SENTINEL if b1.x == b2.x else float((b1.y - b2.y) / (b1.x - b2.x))

	if is_zero_approx(m1 - m2):
		if rb.has_point(a1):
			# C decompile lines 590039-590040 literally assign (*a5 = (double)*a1; v29 = (double)a2[1]).
			return {"hit": true, "point": Vector2(float(a1.x), float(a2.y))}
		var b1_in_a: bool = ra.has_point(b1)
		var b2_in_a: bool = ra.has_point(b2)
		if b1_in_a and (not b2_in_a or b2.length_squared() > b1.length_squared()):
			return {"hit": true, "point": Vector2(float(b1.x), float(b1.y))}
		return {"hit": true, "point": Vector2(float(b2.x), float(b2.y))}

	var c1: float = float(a1.y) - float(a1.x) * m1
	var c2: float = float(b1.y) - float(b1.x) * m2
	var ix: float = (c2 - c1) / (m1 - m2)
	var iy: float = (m2 * ix + c2) if (m1 == VERTICAL_SLOPE_SENTINEL) else (m1 * ix + c1)
	return {"hit": true, "point": Vector2(ix, iy)}
