# @orig_class: CTimebombDetermined
# @status: done
class_name TimebombDetermined
extends TimebombState

const NO_REVIVE_TEXTURE: String = "Game/Kill_ImageNo-Revive"
const PACKET_OP_TIMEBOMB: int = 156
const SFX_HOLDER_CHANGED: int = 164

var has_pass_candidate: bool = false
var holder_slot: int = -1
var pass_candidate_slot: int = -1
var no_revive_texture: String = NO_REVIVE_TEXTURE


# @orig_method: 0x0074F0C2 CTimebombDetermined::CTimebombDetermined
func _init(p_component: RefCounted = null) -> void:
	super._init(p_component)
	has_pass_candidate = false
	holder_slot = -1
	pass_candidate_slot = -1
	no_revive_texture = NO_REVIVE_TEXTURE


# @orig_method: 0x0074F197 CTimebombDetermined::SetHolder
func set_holder(slot: int, remaining_ms: int = 0) -> void:
	var comp: RefCounted = component
	if comp == null:
		holder_slot = -1
		return
	var prev_bomber: RefCounted = comp.call("get_bomber_by_slot", holder_slot) as RefCounted
	if prev_bomber != null and prev_bomber.has_method("clear_timebomb"):
		prev_bomber.call("clear_timebomb")
	var next_bomber: RefCounted = comp.call("get_bomber_by_slot", slot) as RefCounted
	if next_bomber != null and next_bomber.has_method("is_timebomb_alive") and bool(next_bomber.call("is_timebomb_alive")):
		holder_slot = slot
		if next_bomber.has_method("acquire_timebomb"):
			next_bomber.call("acquire_timebomb", remaining_ms)
	else:
		holder_slot = -1
		if slot != -1 and comp.has_method("emit_packet"):
			comp.call("emit_packet", PACKET_OP_TIMEBOMB, 4, null)


# @orig_method: 0x0074F247 CTimebombDetermined::Enter
func enter(remaining_ms: int = 0) -> void:
	var comp: RefCounted = component
	if comp != null and comp.has_method("get_roulette"):
		var r: RefCounted = comp.call("get_roulette") as RefCounted
		if r != null and r.has_method("stop"):
			r.call("stop")
	holder_slot = -1
	pass_candidate_slot = -1
	has_pass_candidate = false
	if comp != null and comp.has_method("get_holder_slot"):
		set_holder(int(comp.call("get_holder_slot")), remaining_ms)


# @orig_method: 0x0074F27F CTimebombDetermined::Exit
func exit() -> void:
	set_holder(-1)


# @orig_method: 0x0074F287 CTimebombDetermined::CheckPassOverlap
func check_pass_overlap() -> bool:
	var comp: RefCounted = component
	if comp == null or holder_slot < 0:
		return false
	if comp.has_method("is_local_slot") and not bool(comp.call("is_local_slot", holder_slot)):
		return false
	var holder: RefCounted = comp.call("get_bomber_by_slot", holder_slot) as RefCounted
	if holder == null or not holder.has_method("is_timebomb_alive") or not bool(holder.call("is_timebomb_alive")):
		return false
	if has_pass_candidate:
		var cand: RefCounted = comp.call("get_bomber_by_slot", pass_candidate_slot) as RefCounted
		if cand == null or not cand.has_method("is_timebomb_alive") or not bool(cand.call("is_timebomb_alive")):
			return false
		if not holder.has_method("can_pass_timebomb_to") or not bool(holder.call("can_pass_timebomb_to", cand)):
			if comp.has_method("emit_packet"):
				comp.call("emit_packet", PACKET_OP_TIMEBOMB, 5, pass_candidate_slot)
			return false
		return true
	if comp.has_method("find_first_overlap"):
		var cand_slot: int = int(comp.call("find_first_overlap", holder_slot))
		if cand_slot < 0:
			return false
		pass_candidate_slot = cand_slot
		return true
	return false


# @orig_method: 0x0074F357 CTimebombDetermined::Update
func update(_remaining_ms: int = 0) -> void:
	has_pass_candidate = check_pass_overlap()


# @orig_method: 0x0074F364 CTimebombDetermined::OnPacket
func on_packet(sub_op: int, payload: Variant = null) -> bool:
	var comp: RefCounted = component
	if comp == null:
		return false
	if sub_op == 3:
		var slot: int = int(payload) if payload != null else -1
		if comp.has_method("get_roulette"):
			var r: RefCounted = comp.call("get_roulette") as RefCounted
			if r != null and r.has_method("set_current_slot"):
				r.call("set_current_slot", slot)
		set_holder(slot)
		has_pass_candidate = false
		if comp.has_method("emit_sound"):
			comp.call("emit_sound", SFX_HOLDER_CHANGED)
		return true
	return super.on_packet(sub_op, payload)


# @orig_method: 0x0074F147 CTimebombDetermined::Render
func get_render_state() -> Dictionary:
	return {
		"holder_slot": holder_slot,
		"no_revive_texture": no_revive_texture,
		"visible": holder_slot >= 0,
	}
