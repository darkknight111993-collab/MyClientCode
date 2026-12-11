# @orig_class: CTimebombNondetermined
# @status: done
class_name TimebombNondetermined
extends TimebombState

const DETERMINE_REQUEST_DELAY_MS: int = 20000
const PACKET_OP_TIMEBOMB: int = 156

var enter_remaining_ms: int = 0
var timeout_sent: bool = false


static func u32(v: int) -> int:
	return v & 0xFFFFFFFF


# @orig_method: 0x0074F5F9 CTimebombNondetermined::CTimebombNondetermined
func _init(p_component: RefCounted = null) -> void:
	super._init(p_component)
	enter_remaining_ms = 0
	timeout_sent = false


# @orig_method: 0x0074F682 CTimebombNondetermined::Enter
func enter(remaining_ms: int = 0) -> void:
	var comp: RefCounted = component
	if comp != null and comp.has_method("get_roulette"):
		var r: RefCounted = comp.call("get_roulette") as RefCounted
		if r != null:
			if r.has_method("set_current_slot"):
				r.call("set_current_slot", -1)
			if r.has_method("stop"):
				r.call("stop")
	enter_remaining_ms = u32(remaining_ms)
	timeout_sent = false


# @orig_method: 0x0074F6C4 CTimebombNondetermined::Update
func update(remaining_ms: int = 0) -> void:
	if timeout_sent:
		return
	var elapsed_ms: int = (enter_remaining_ms - u32(remaining_ms)) & 0xFFFFFFFF
	if elapsed_ms > DETERMINE_REQUEST_DELAY_MS:
		var comp: RefCounted = component
		if comp != null and comp.has_method("emit_packet"):
			comp.call("emit_packet", PACKET_OP_TIMEBOMB, 1, null)
		timeout_sent = true


# @orig_method: 0x0074F733 CTimebombNondetermined::OnPacket
func on_packet(sub_op: int, payload: Variant = null) -> bool:
	if super.on_packet(sub_op, payload):
		return true
	var comp: RefCounted = component
	if comp != null and comp.has_method("set_last_error"):
		comp.call("set_last_error", "Timebomb: Nondetermined State, packet error = %d" % sub_op)
	return false
