# @orig_class: CTimebombComponent
# @status: partial
class_name TimebombComponent
extends GameComponent

const COMPONENT_ID: int = 13

var component_id: int = COMPONENT_ID
var holder_slot: int = -1
var roulette: TimebombRoulette = null
var cur_state: TimebombState = null
var states: Array[TimebombState] = []
var last_error: String = ""
var local_slot: int = 0

var _bombers_by_slot: Dictionary = {}
var emitted_packets: Array[Dictionary] = []
var emitted_sounds: Array[int] = []
var stopped_sounds: Array[int] = []


# @orig_method: 0x0074D842 CTimebombComponent::CTimebombComponent
# @c_ref: ca_part1.c:sub_74D842 -> CGameComponent::sub_73D1FF(13)
func _init() -> void:
	super._init(COMPONENT_ID, "CTimebombComponent")
	component_id = COMPONENT_ID
	holder_slot = -1
	roulette = TimebombRoulette.new(self)
	states = [
		TimebombNondetermined.new(self),
		TimebombDetermining.new(self),
		TimebombRouletteStopping.new(self),
		TimebombDetermined.new(self),
	]
	cur_state = null
	last_error = ""


func register_bomber(slot: int, bomber: RefCounted) -> void:
	_bombers_by_slot[slot] = bomber


func unregister_bomber(slot: int) -> void:
	_bombers_by_slot.erase(slot)


func get_all_bombers() -> Dictionary:
	return _bombers_by_slot


func is_local_slot(slot: int) -> bool:
	return slot == local_slot


func emit_packet(opcode: int, sub_op: int, payload: Variant = null) -> void:
	emitted_packets.append({
		"opcode": opcode,
		"sub_op": sub_op,
		"payload": payload,
	})


func emit_sound(sfx_id: int) -> void:
	emitted_sounds.append(sfx_id)


func emit_stop_sound(sfx_id: int) -> void:
	stopped_sounds.append(sfx_id)


# @orig_method: 0x0074D34D CTimebombComponent::GetBomberBySlot
func get_bomber_by_slot(slot: int) -> RefCounted:
	return _bombers_by_slot.get(slot, null) as RefCounted


# @orig_method: 0x0074D384 CTimebombComponent::SetState
func set_state(state_idx: int, remaining_ms: int = 0) -> bool:
	if state_idx < 0 or state_idx >= states.size():
		return false
	if cur_state != null:
		cur_state.exit()
	cur_state = states[state_idx]
	if cur_state != null:
		cur_state.enter(remaining_ms)
	return true


# @orig_method: 0x0074D428 CTimebombComponent::ResetToNondetermined
func reset(remaining_ms: int = 0) -> void:
	set_state(TimebombState.STATE_NONDETERMINED, remaining_ms)


# @orig_method: 0x0074D3B5 CTimebombComponent::SetLastError
func set_last_error(msg: String) -> void:
	last_error = msg


# @orig_method: 0x0074D403 CTimebombComponent::GetHolderSlot
func get_holder_slot() -> int:
	return holder_slot


# @orig_method: 0x0074D407 CTimebombComponent::SetHolderSlot
func set_holder_slot(slot: int) -> void:
	holder_slot = GameObject.s32(slot)


# @orig_method: 0x0074D414 CTimebombComponent::GetRoulette
func get_roulette() -> TimebombRoulette:
	return roulette


# @orig_method: 0x0074D59C CTimebombComponent::FindFirstOverlap
func find_first_overlap(p_holder_slot: int) -> int:
	var holder: RefCounted = get_bomber_by_slot(p_holder_slot)
	if holder == null:
		return 0
	if holder is GameObject and not (holder as GameObject).is_valid:
		return 0
	var sorted_slots: Array = _bombers_by_slot.keys()
	sorted_slots.sort()
	for slot_key: Variant in sorted_slots:
		var other_slot: int = int(slot_key)
		if other_slot == p_holder_slot:
			continue
		var other: RefCounted = _bombers_by_slot[slot_key] as RefCounted
		if other == null:
			continue
		if not other.has_method("is_timebomb_alive") or not bool(other.call("is_timebomb_alive")):
			continue
		if holder.has_method("can_pass_timebomb_to") and bool(holder.call("can_pass_timebomb_to", other)):
			return other_slot
	return -1


# @orig_method: 0x0074D428 CTimebombComponent::InitComponent (vtable+16)
# @c_ref: ca_part1.c:sub_74D428 -> sub_74D384(this, 0)
func init_component(_context: Variant = null) -> void:
	reset(0)


func dispatch_packet(sub_op: int, payload: Variant = null) -> bool:
	if cur_state != null:
		return cur_state.on_packet(sub_op, payload)
	return false


func on_packet(opcode: int, payload: Variant = null) -> bool:
	if dispatch_packet(opcode, payload):
		return true
	return super.on_packet(opcode, payload)


# @orig_method: 0x0074D24F CTimebombComponent::Update (vtable+20)
# @c_ref: ca_part1.c:sub_74D24F: roulette->step_slot_anim (sub_74DA4A) + cur_state->vtable+24
func update(remaining_ms: int = 0) -> void:
	if roulette != null:
		roulette.step_slot_anim()
	if cur_state != null:
		cur_state.update(remaining_ms)


func step(delta_ms: int) -> void:
	update(delta_ms)
	super.step(delta_ms)


# @orig_method: 0x0074D270 CTimebombComponent::Render
func get_render_state() -> Dictionary:
	return {
		"roulette": roulette.get_render_state() if roulette != null else {},
		"state": cur_state.get_render_state() if cur_state != null else {},
	}
