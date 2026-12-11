# @orig_class: CTimebombRoulette
# @status: done
class_name TimebombRoulette
extends RefCounted

const ROULETTE_STEP_INTERVAL_MS: int = 200
const MAX_ROULETTE_SLOTS: int = 16
const MAX_HUD_SLOTS: int = 12
const ROULETTE_SFX_ID: int = 163
const HUD_SLOT_X: int = 623
const HUD_SLOT_Y_BASE: int = 85
const HUD_SLOT_Y_STEP: int = 43
const CROWN_TEXTURE: String = "Game/Kill_Crown"
const SLOT_TEMPLATE: String = "Game/TimebombSlot"

var current_slot: int = 15
var crown_texture: String = CROWN_TEXTURE
var last_step_remaining_ms: int = 0
var active: bool = false
var sfx_id: int = -1
var slot_obj: GameObject = null

var _component_ref: WeakRef = null
var component: RefCounted:
	get:
		if _component_ref == null:
			return null
		return _component_ref.get_ref() as RefCounted
	set(v):
		_component_ref = weakref(v) if v != null else null


static func u32(v: int) -> int:
	return v & 0xFFFFFFFF


# @orig_method: 0x0074D977 CTimebombRoulette::CTimebombRoulette
func _init(p_component: RefCounted = null) -> void:
	component = p_component
	current_slot = 15
	crown_texture = CROWN_TEXTURE
	last_step_remaining_ms = 0
	active = false
	sfx_id = -1
	slot_obj = GameObject.new()
	slot_obj.bind_template(SLOT_TEMPLATE)


# @orig_method: 0x0074DA4A CTimebombRoulette::StepSlotAnim
func step_slot_anim() -> int:
	if slot_obj != null:
		return slot_obj.step_anim()
	return 0


# @orig_method: 0x0074DAAF CTimebombRoulette::SetCurrentSlot
func set_current_slot(slot: int) -> void:
	current_slot = GameObject.s32(slot)


# @orig_method: 0x0074DADB CTimebombRoulette::PlayTickSfx
func play_tick_sfx() -> void:
	sfx_id = ROULETTE_SFX_ID
	var comp: RefCounted = component
	if comp != null and comp.has_method("emit_sound"):
		comp.call("emit_sound", ROULETTE_SFX_ID)


# @orig_method: 0x0074DAF4 CTimebombRoulette::StopTickSfx
func stop_tick_sfx() -> void:
	if sfx_id != -1:
		var comp: RefCounted = component
		if comp != null and comp.has_method("emit_stop_sound"):
			comp.call("emit_stop_sound", sfx_id)
		sfx_id = -1


# @orig_method: 0x0074DB09 CTimebombRoulette::Step
func step(remaining_ms: int) -> int:
	var cur_ms: int = u32(remaining_ms)
	var elapsed_ms: int = (last_step_remaining_ms - cur_ms) & 0xFFFFFFFF
	if elapsed_ms <= ROULETTE_STEP_INTERVAL_MS:
		return current_slot
	last_step_remaining_ms = cur_ms
	var start_slot: int = current_slot
	var probe: int = start_slot
	var comp: RefCounted = component
	while true:
		stop_tick_sfx()
		play_tick_sfx()
		probe = (probe + 1) % MAX_ROULETTE_SLOTS
		if comp != null and comp.has_method("get_bomber_by_slot"):
			var bomber: RefCounted = comp.call("get_bomber_by_slot", probe) as RefCounted
			if bomber != null and bomber.has_method("is_timebomb_alive") and bool(bomber.call("is_timebomb_alive")):
				break
		if probe == start_slot:
			return current_slot
	current_slot = probe
	if comp != null and comp.has_method("get_all_bombers"):
		var bombers: Dictionary = comp.call("get_all_bombers") as Dictionary
		for slot_key: Variant in bombers.keys():
			var b: RefCounted = bombers[slot_key] as RefCounted
			if b != null and b.has_method("set_roulette_highlighted"):
				b.call("set_roulette_highlighted", int(slot_key) == current_slot)
	return current_slot


# @orig_method: 0x0074DBE1 CTimebombRoulette::Start
func start(remaining_ms: int = 0) -> void:
	active = true
	stop_tick_sfx()
	if remaining_ms != 0:
		last_step_remaining_ms = u32(remaining_ms)
	_notify_bombers_active(true)


# @orig_method: 0x0074DC3E CTimebombRoulette::Stop
func stop() -> void:
	active = false
	stop_tick_sfx()
	_notify_bombers_active(false)


func _notify_bombers_active(is_active_flag: bool) -> void:
	var comp: RefCounted = component
	if comp != null and comp.has_method("get_all_bombers"):
		var bombers: Dictionary = comp.call("get_all_bombers") as Dictionary
		for slot_key: Variant in bombers.keys():
			var b: RefCounted = bombers[slot_key] as RefCounted
			if b != null and b.has_method("set_roulette_active"):
				b.call("set_roulette_active", is_active_flag)


# @orig_method: 0x0074DA5B CTimebombRoulette::Render
func get_render_state() -> Dictionary:
	if active or slot_obj == null or current_slot < 0 or current_slot >= MAX_HUD_SLOTS:
		return {"visible": false}
	var comp: RefCounted = component
	if comp == null or not comp.has_method("get_bomber_by_slot"):
		return {"visible": false}
	var bomber: RefCounted = comp.call("get_bomber_by_slot", current_slot) as RefCounted
	if bomber == null or not bomber.has_method("is_timebomb_alive") or not bool(bomber.call("is_timebomb_alive")):
		return {"visible": false}
	return {
		"visible": true,
		"template": SLOT_TEMPLATE,
		"slot": current_slot,
		"pos": Vector2i(HUD_SLOT_X, HUD_SLOT_Y_STEP * current_slot + HUD_SLOT_Y_BASE),
	}
