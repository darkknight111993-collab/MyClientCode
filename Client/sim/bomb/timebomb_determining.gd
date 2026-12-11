# @orig_class: CTimebombDetermining
# @status: done
class_name TimebombDetermining
extends TimebombState

const ROULETTE_MIN_SPIN_MS: int = 3000
const PACKET_OP_TIMEBOMB: int = 156

var enter_remaining_ms: int = 0
var timeout_sent: bool = false


static func u32(v: int) -> int:
	return v & 0xFFFFFFFF


# @orig_method: 0x0074F420 CTimebombDetermining::CTimebombDetermining
func _init(p_component: RefCounted = null) -> void:
	super._init(p_component)
	enter_remaining_ms = 0
	timeout_sent = false


# @orig_method: 0x0074F4A9 CTimebombDetermining::Enter
func enter(remaining_ms: int = 0) -> void:
	var comp: RefCounted = component
	if comp != null and comp.has_method("get_roulette"):
		var r: RefCounted = comp.call("get_roulette") as RefCounted
		if r != null and r.has_method("start"):
			r.call("start", remaining_ms)
	enter_remaining_ms = u32(remaining_ms)
	timeout_sent = false


# @orig_method: 0x0074F4DE CTimebombDetermining::Update
func update(remaining_ms: int = 0) -> void:
	var comp: RefCounted = component
	if comp != null and comp.has_method("get_roulette"):
		var r: RefCounted = comp.call("get_roulette") as RefCounted
		if r != null and r.has_method("step"):
			r.call("step", remaining_ms)
	if timeout_sent:
		return
	var elapsed_ms: int = (enter_remaining_ms - u32(remaining_ms)) & 0xFFFFFFFF
	if elapsed_ms > ROULETTE_MIN_SPIN_MS:
		if comp != null and comp.has_method("emit_packet"):
			comp.call("emit_packet", PACKET_OP_TIMEBOMB, 2, null)
		timeout_sent = true


# @orig_method: 0x0074F564 CTimebombDetermining::OnPacket
func on_packet(sub_op: int, payload: Variant = null) -> bool:
	var comp: RefCounted = component
	if comp == null:
		return false
	if sub_op == 2:
		var slot: int = int(payload) if payload != null else -1
		if comp.has_method("set_holder_slot"):
			comp.call("set_holder_slot", slot)
		if comp.has_method("set_state"):
			comp.call("set_state", STATE_ROULETTE_STOPPING)
		return true
	if comp.has_method("set_last_error"):
		comp.call(
			"set_last_error",
			"Timebomb: determining State, packet error = %d, this is unpredicted condition. but go ahead!-_-;" % sub_op
		)
	return super.on_packet(sub_op, payload)
