# @orig_class: CBombOwnerNotBomber
# @status: done
class_name BombOwnerNotBomber
extends BombOwner

const PACKET_HAZARD_BOMB: int = 8

var hazard_x: int = 0
var hazard_y: int = 0
var bounds_rect: Rect2i = Rect2i()
var visual_obj: GameObject = null

var offset_x: int = 0
var offset_y: int = 0
var bounds_w: int = 40
var bounds_h: int = 40
var aux_19: int = 1
var aux_24: int = 0
var aux_25: int = 0
var owner_token: int = 0
var emitted_hazard_packets: Array[Dictionary] = []


# @orig_method: 0x00579E9F CBombOwnerNotBomber::CBombOwnerNotBomber
func _init(p_stage: RefCounted = null) -> void:
	super._init(p_stage)
	hazard_x = 0
	hazard_y = 0
	bounds_rect = Rect2i()
	visual_obj = null
	offset_x = 0
	offset_y = 0
	bounds_w = 40
	bounds_h = 40
	aux_19 = 1
	aux_24 = 0
	aux_25 = 0
	owner_token = 0
	emitted_hazard_packets.clear()


# @orig_method: 0x0057AE59 CBombOwnerNotBomber::RecomputeBounds
func recompute_bounds() -> Rect2i:
	var pad_x: int = 0
	var pad_y: int = 0
	if aux_25 != 0 and aux_25 <= aux_24:
		pad_x = 10
		pad_y = 10
	var half_px: int = int(pad_x / 2)
	var half_py: int = int(pad_y / 2)
	if aux_19 != 0:
		bounds_rect = Rect2i(
			hazard_x + offset_x - half_px,
			hazard_y + offset_y - half_py,
			pad_x + bounds_w,
			pad_y + bounds_h
		)
	else:
		bounds_rect = Rect2i(
			hazard_x - half_px - offset_x - bounds_w,
			hazard_y + offset_y - half_py,
			bounds_w + pad_x,
			pad_y + bounds_h
		)
	hit_rect = bounds_rect
	return bounds_rect


# @orig_method: 0x0057AEFB CBombOwnerNotBomber::UpdatePosAndBounds
func update_pos_and_bounds(px: int, py: int) -> Rect2i:
	hazard_x = _s32(px)
	hazard_y = _s32(py)
	if visual_obj != null:
		visual_obj.set_pos(hazard_x, hazard_y)
	return recompute_bounds()


# @orig_method: 0x0057AF28 CBombOwnerNotBomber::BroadcastHazardBomb
func broadcast_hazard_bomb(session_valid: bool = true, stage_byte: int = 0) -> bool:
	if not session_valid or owner_id < 0:
		return false
	emitted_hazard_packets.append({
		"opcode": PACKET_HAZARD_BOMB,
		"stage_byte": stage_byte & 0xFF,
		"owner_token": owner_token,
		"count_or_type": aux_24,
	})
	return true
