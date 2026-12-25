# @orig_class: CEffectArea
# @c_ref: ca_part1.c:313106-313171, 313940-313991 (code_0147.c/code_0148.c: sub_57B2D4, sub_57A5AB, sub_57A5D3, sub_57A60C, sub_57A622, sub_57A63A, sub_57A63F, sub_57B338); ca_part2.c:257081-257148 (sub_97A34B, sub_97A40B)
# @status: verified
class_name EffectArea
extends RefCounted

const TICK_MS: int = 30 # this[12] -= 30 in sub_57B338
const MODE_FOLLOW_TARGET: int = 2 # this[14] == 2 in sub_57B338

# Native CEffectArea fields (sub_57B2D4):
var expired: bool = false # this + 4 (_BYTE), set to 1 in sub_57A63A, read in sub_57A63F
var c_field_8_20: Array[int] = [0, 0, 0, 0] # this[2..5]

# Embedded 48B (0x30) parameter struct at this + 24 (sub_97A34B / sub_97A40B):
var area_type: int = -1 # sub+0 (this[6])
var filter_target: bool = false # sub+4 (this+28, _BYTE)
var area_rect_raw: Array[int] = [0, 0, 0, 0] # sub+8..20 (this[8..11] = left, top, right, bottom)
var remaining_ms: int = -1 # sub+24 (this[12])
var max_speed: int = -1 # sub+28 (this[13])
var mode: int = -1 # sub+32 (this[14])
var force_x: int = 0 # sub+36 (this[15])
var force_y: int = 0 # sub+40 (this[16])
var target_id: int = -1 # sub+44 (this[17])

# Rect2i mirror of area_rect_raw / constructor rect for sim/view compatibility.
var rect: Rect2i = Rect2i()
var effect_kind: int = 0


# @orig_method: 0x0057B2D4 CEffectArea::CEffectArea
# @c_ref: ca_part1.c:313940-313951 (sub_57B2D4 -> sub_97A34B)
func _init(p_rect: Rect2i = Rect2i(), p_kind: int = 0, p_duration_ms: int = -1) -> void:
	expired = false
	c_field_8_20 = [0, 0, 0, 0]
	area_type = -1
	filter_target = false
	area_rect_raw = [p_rect.position.x, p_rect.position.y, p_rect.end.x, p_rect.end.y]
	remaining_ms = p_duration_ms
	max_speed = -1
	mode = -1
	force_x = 0
	force_y = 0
	target_id = -1
	rect = p_rect
	effect_kind = p_kind


# @orig_method: 0x0097A40B CEffectAreaParam::Unpack
# @c_ref: ca_part2.c:257123-257148 (sub_97A40B)
func unpack_from_packet(pkt: Dictionary) -> void:
	area_type = int(pkt.get("area_type", area_type)) & 0xFF
	filter_target = bool(pkt.get("filter_target", filter_target))
	if pkt.has("area_rect_raw") and pkt["area_rect_raw"] is Array and (pkt["area_rect_raw"] as Array).size() >= 4:
		var r: Array = pkt["area_rect_raw"] as Array
		area_rect_raw = [int(r[0]) & 0xFF, int(r[1]) & 0xFF, int(r[2]) & 0xFF, int(r[3]) & 0xFF]
		rect = Rect2i(area_rect_raw[0], area_rect_raw[1], maxi(0, area_rect_raw[2] - area_rect_raw[0]), maxi(0, area_rect_raw[3] - area_rect_raw[1]))
	remaining_ms = int(pkt.get("remaining_ms", remaining_ms))
	max_speed = int(pkt.get("max_speed", max_speed))
	mode = int(pkt.get("mode", mode)) & 0xFF
	force_x = int(pkt.get("force_x", force_x))
	force_y = int(pkt.get("force_y", force_y))
	target_id = int(pkt.get("target_id", target_id))


# @orig_method: 0x0057A5AB CEffectArea::~CEffectArea
# @c_ref: ca_part1.c:313106-313110 (sub_57A5AB)
func dispose() -> void:
	expire()


# @orig_method: 0x0057A63A CEffectArea::Expire (vtable+12)
# @c_ref: ca_part1.c:313162-313165 (sub_57A63A)
func expire() -> void:
	expired = true


# @orig_method: 0x0057A63F CEffectArea::IsExpired (vtable+16)
# @c_ref: ca_part1.c:313168-313171 (sub_57A63F)
func is_expired() -> bool:
	return expired


func _effective_rect() -> Rect2i:
	if rect.size != Vector2i.ZERO:
		return rect
	return Rect2i(area_rect_raw[0], area_rect_raw[1], maxi(0, area_rect_raw[2] - area_rect_raw[0]), maxi(0, area_rect_raw[3] - area_rect_raw[1]))


# @orig_method: 0x0057A5D3 CEffectArea::CheckHit (vtable+20)
# @c_ref: ca_part1.c:313119-313125 (sub_57A5D3 -> sub_6DB298)
func check_hit(target: Variant, hit_test_cb: Callable = Callable()) -> bool:
	if not filter_target:
		return true
	if hit_test_cb.is_valid():
		return bool(hit_test_cb.call(target, area_rect_raw))
	if target is Vector2i:
		return CollisionDetect.point_in_rect(_effective_rect(), target as Vector2i)
	return false


# @orig_method: 0x0057B338 CEffectArea::Step (vtable+8)
# @c_ref: ca_part1.c:313963-313991 (sub_57B338)
func step_tick(is_context_valid: bool = true, resolve_target_pos_cb: Callable = Callable()) -> void:
	if is_expired():
		return
	var will_underflow: bool = (remaining_ms - TICK_MS) < 0
	remaining_ms -= TICK_MS
	if will_underflow or not is_context_valid:
		expire()
		return
	if not resolve_target_pos_cb.is_valid():
		expire()
		return
	var target_pos: Variant = resolve_target_pos_cb.call(target_id)
	if target_pos == null:
		expire()
		return
	if mode == MODE_FOLLOW_TARGET and target_pos is Vector2i:
		var pt: Vector2i = target_pos as Vector2i
		force_x = pt.x
		force_y = pt.y


# @orig_method: 0x0057A60C CEffectArea::CopyParamsIn
# @c_ref: ca_part1.c:313146-313149 (sub_57A60C)
func copy_params_from(src: Dictionary) -> void:
	area_type = int(src.get("area_type", area_type))
	filter_target = bool(src.get("filter_target", filter_target))
	if src.has("area_rect_raw") and src["area_rect_raw"] is Array and (src["area_rect_raw"] as Array).size() >= 4:
		var r: Array = src["area_rect_raw"] as Array
		area_rect_raw = [int(r[0]), int(r[1]), int(r[2]), int(r[3])]
		rect = Rect2i(area_rect_raw[0], area_rect_raw[1], maxi(0, area_rect_raw[2] - area_rect_raw[0]), maxi(0, area_rect_raw[3] - area_rect_raw[1]))
	remaining_ms = int(src.get("remaining_ms", remaining_ms))
	max_speed = int(src.get("max_speed", max_speed))
	mode = int(src.get("mode", mode))
	force_x = int(src.get("force_x", force_x))
	force_y = int(src.get("force_y", force_y))
	target_id = int(src.get("target_id", target_id))


# @orig_method: 0x0057A622 CEffectArea::CopyParamsOut
# @c_ref: ca_part1.c:313152-313159 (sub_57A622)
func export_params() -> Dictionary:
	return {
		"area_type": area_type,
		"filter_target": filter_target,
		"area_rect_raw": area_rect_raw.duplicate(),
		"remaining_ms": remaining_ms,
		"max_speed": max_speed,
		"mode": mode,
		"force_x": force_x,
		"force_y": force_y,
		"target_id": target_id,
	}


func contains_point(pt: Vector2i) -> bool:
	return CollisionDetect.point_in_rect(_effective_rect(), pt)
