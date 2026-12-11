# @orig_class: CTimebombRouletteStopping
# @status: done
class_name TimebombRouletteStopping
extends TimebombState

const ROULETTE_LANDED_HOLD_MS: int = 200

var target_slot: int = -1
var landed_remaining_ms: int = 0
var landed: bool = false


static func u32(v: int) -> int:
	return v & 0xFFFFFFFF


# @orig_method: 0x0074F7A0 CTimebombRouletteStopping::CTimebombRouletteStopping
func _init(p_component: RefCounted = null) -> void:
	super._init(p_component)
	target_slot = -1
	landed_remaining_ms = 0
	landed = false


# @orig_method: 0x0074F80D CTimebombRouletteStopping::Enter
func enter(remaining_ms: int = 0) -> void:
	var comp: RefCounted = component
	if comp != null:
		if comp.has_method("get_roulette"):
			var r: RefCounted = comp.call("get_roulette") as RefCounted
			if r != null and r.has_method("start"):
				r.call("start", remaining_ms)
		if comp.has_method("get_holder_slot"):
			target_slot = int(comp.call("get_holder_slot"))
	landed_remaining_ms = 0
	landed = false


# @orig_method: 0x0074F86C CTimebombRouletteStopping::Update
func update(remaining_ms: int = 0) -> void:
	var comp: RefCounted = component
	if comp == null or not comp.has_method("get_roulette"):
		return
	var r: RefCounted = comp.call("get_roulette") as RefCounted
	if r == null:
		return
	if landed:
		var elapsed_ms: int = (landed_remaining_ms - u32(remaining_ms)) & 0xFFFFFFFF
		if elapsed_ms > ROULETTE_LANDED_HOLD_MS:
			landed = false
			if comp.has_method("set_state"):
				comp.call("set_state", STATE_DETERMINED, remaining_ms)
	elif r.has_method("step"):
		var stepped_slot: int = int(r.call("step", remaining_ms))
		if stepped_slot == target_slot:
			landed = true
			landed_remaining_ms = u32(remaining_ms)


# @orig_method: 0x0074F8DE CTimebombRouletteStopping::OnPacket
func on_packet(sub_op: int, payload: Variant = null) -> bool:
	if super.on_packet(sub_op, payload):
		return true
	var comp: RefCounted = component
	if comp != null and comp.has_method("set_last_error"):
		comp.call("set_last_error", "Roulette stoping State, packet error = %d" % sub_op)
	return false
