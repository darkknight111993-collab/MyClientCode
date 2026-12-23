# @orig_class: CMainWnd
# @c_ref: sub_8F9800, sub_8F8855, sub_8F8893, sub_8F889A, sub_8F88A1, sub_8F88C5, sub_8F88D3, sub_8F88E3, sub_8F88EA, sub_8F8B61, sub_8F8B99, sub_8F8BEE, sub_8F8C5B, sub_8F8EEC, sub_8F939A, sub_8F995D
# @port_phase: P2_UI_CORE
class_name CAMainWnd
extends CAWndView

# Direct port of CMainWnd (ca_part2.c:146478-147457).
# Top-level Crazy Arcade window orchestrating:
#   - Active CStage lifecycle (this[53] active_stage, this[54] current_stage_id, this[55] prev_stage_id)
#   - Transition guard (this[58] is_transitioning) and enabled flag (this[57])
#   - Embedded command queue (this[56] CCommandQueue, sub_941D4E)
#   - Coordination with CAWindowManagerView (CWindowMan root window, modal-first event routing)
#   - Verified packet hook (sub_8F995D): when current_stage_id == 11 and packet_id == 117 -> stage 12
#
# UNKNOWN (preserved from C binary, never invented):
#   - The full integer-to-CStage switch table after JUMPOUT(0x138E546) in CMainWnd::ChangeStage
#     (sub_8F8EEC, ca_part2.c:146819-146910) is obfuscated in the decompiled C output.
#     Callers explicitly register stage factories/instances via register_stage_factory().

signal stage_changed(old_stage_id: int, new_stage_id: int, new_stage: CAStageBaseView)
signal stage_factory_missing(target_stage_id: int)
signal app_activated(is_active: bool)

const STAGE_ID_NONE: int = 23 # sub_8F9800 & sub_8F88EA: this[54] = 23, this[55] = 23
const STAGE_ID_HOOK_SOURCE: int = 11 # sub_8F995D (ca_part2.c:147400-147457)
const PACKET_ID_STAGE11_TRIGGER: int = 117
const STAGE_ID_HOOK_TARGET: int = 12

static var active_instance: CAMainWnd = null

var active_stage: CAStageBaseView = null # this[53]
var current_stage_id: int = STAGE_ID_NONE # this[54]
var prev_stage_id: int = STAGE_ID_NONE # this[55]
var enabled_flag: bool = true # this[57]
var is_transitioning: bool = false # this[58]

var window_man_view: CAWindowManagerView = null
var stage_host: Control = null
var command_queue: Array[Dictionary] = [] # this[56] CCommandQueue

var _stage_factories: Dictionary = {} # int -> Callable() -> CAStageBaseView
var _stage_instances: Dictionary = {} # int -> CAStageBaseView
var _clear_modals_on_stage_change: bool = true


# @c_ref: sub_8F9800 (ca_part2.c:147260-147320)
func _init(p_win_man: CAWindowManagerView = null) -> void:
	super._init(0, Vector2.ZERO, Vector2(800.0, 600.0))
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	active_stage = null
	current_stage_id = STAGE_ID_NONE
	prev_stage_id = STAGE_ID_NONE
	enabled_flag = true
	is_transitioning = false
	command_queue = []

	stage_host = Control.new()
	stage_host.position = Vector2.ZERO
	stage_host.size = Vector2(800.0, 600.0)
	stage_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stage_host)

	window_man_view = p_win_man if p_win_man != null else CAWindowManagerView.new()
	if window_man_view.get_parent() == null:
		add_child(window_man_view)
	window_man_view.set_root_window(self)
	window_man_view.set_active_window(self)
	window_man_view.set_focused_window(self)
	active_instance = self


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		if active_instance == self:
			active_instance = null


# @c_ref: sub_8F88C5 (ca_part2.c:146523-146528)
func get_active_stage() -> CAStageBaseView:
	return active_stage


# @c_ref: sub_8F8855 (ca_part2.c:146478-146485)
func has_active_stage() -> bool:
	return active_stage != null and is_instance_valid(active_stage)


# @c_ref: sub_8F8893 (ca_part2.c:146495-146500)
func get_stage_id() -> int:
	return current_stage_id


# @c_ref: sub_8F889A (ca_part2.c:146502-146507)
func get_prev_stage_id() -> int:
	return prev_stage_id


# @c_ref: sub_8F88A1 (ca_part2.c:146509-146514)
func get_is_transitioning() -> bool:
	return is_transitioning


# @c_ref: sub_8F88D3, sub_8F88E3 (ca_part2.c:146530-146542)
func set_enabled_flag(v: bool) -> void:
	enabled_flag = v


func is_enabled_flag() -> bool:
	return enabled_flag


# @c_ref: sub_8F88EA (ca_part2.c:146544-146552)
func reset_stage_id() -> void:
	current_stage_id = STAGE_ID_NONE
	prev_stage_id = STAGE_ID_NONE


func register_stage_factory(stage_id: int, factory: Callable) -> void:
	if factory.is_valid():
		_stage_factories[stage_id] = factory


func register_stage_instance(stage_id: int, stage_view: CAStageBaseView) -> void:
	if stage_view != null:
		_stage_instances[stage_id] = stage_view


func has_stage_registration(stage_id: int) -> bool:
	return _stage_instances.has(stage_id) or _stage_factories.has(stage_id)


# @c_ref: sub_8F8EEC (ca_part2.c:146819-146910)
# Note: C switch-case body after JUMPOUT(0x138E546) is obfuscated (unknown);
# stage lookup uses caller-registered factories/instances.
func change_stage(target_stage_id: int, force_reenter: bool = false) -> CAStageBaseView:
	if not force_reenter and target_stage_id == current_stage_id and has_active_stage():
		return active_stage
	if is_transitioning:
		return active_stage

	var next_stage: CAStageBaseView = _resolve_stage_view(target_stage_id)
	if next_stage == null and target_stage_id != STAGE_ID_NONE:
		stage_factory_missing.emit(target_stage_id)
		return active_stage

	is_transitioning = true
	var old_id: int = current_stage_id
	prev_stage_id = old_id

	if _clear_modals_on_stage_change and window_man_view != null:
		window_man_view.close_all_modals()

	if active_stage != null and is_instance_valid(active_stage):
		active_stage.on_stage_exit()
		if active_stage.get_parent() == stage_host:
			stage_host.remove_child(active_stage)

	active_stage = next_stage
	current_stage_id = target_stage_id

	if active_stage != null:
		if active_stage.get_parent() != stage_host:
			stage_host.add_child(active_stage)
		var cb := Callable(self, "_on_stage_transition_requested")
		if active_stage.has_signal("stage_transition_requested") and not active_stage.is_connected("stage_transition_requested", cb):
			active_stage.connect("stage_transition_requested", cb)
		active_stage.on_stage_enter()

	if window_man_view != null and window_man_view.get_parent() == self:
		move_child(window_man_view, get_child_count() - 1)

	is_transitioning = false
	stage_changed.emit(old_id, current_stage_id, active_stage)
	return active_stage


# Synchronizes CMainWnd stage tracking when an external host (StageRouter + StageFlowUI)
# owns the stage node lifecycle, without reparenting the stage view.
func sync_external_stage(target_stage_id: int, stage_view: CAStageBaseView = null) -> void:
	var old_id: int = current_stage_id
	if target_stage_id != current_stage_id:
		prev_stage_id = old_id
		current_stage_id = target_stage_id
	active_stage = stage_view
	if window_man_view != null and window_man_view.get_parent() == self:
		move_child(window_man_view, get_child_count() - 1)
	if old_id != current_stage_id:
		stage_changed.emit(old_id, current_stage_id, active_stage)


func _resolve_stage_view(stage_id: int) -> CAStageBaseView:
	if stage_id == STAGE_ID_NONE:
		return null
	if _stage_instances.has(stage_id):
		var inst: Variant = _stage_instances[stage_id]
		if inst != null and is_instance_valid(inst):
			return inst as CAStageBaseView
		_stage_instances.erase(stage_id)
	if _stage_factories.has(stage_id):
		var fac: Callable = _stage_factories[stage_id] as Callable
		if fac.is_valid():
			var created: Variant = fac.call()
			if created is CAStageBaseView:
				return created as CAStageBaseView
	return null


func _on_stage_transition_requested(target_stage_id: int) -> void:
	change_stage(target_stage_id)


# @c_ref: sub_941D4E (CCommandQueue at this[56])
func enqueue_command(cmd_id: int, payload: Dictionary = {}) -> void:
	command_queue.append({"id": cmd_id, "payload": payload})


func dequeue_command() -> Dictionary:
	if command_queue.is_empty():
		return {}
	return command_queue.pop_front() as Dictionary


func get_queued_command_count() -> int:
	return command_queue.size()


# @c_ref: sub_8F8C5B (ca_part2.c:146690-146720)
# Checks CWindowMan loading/modal override/top modal before falling back to CMainWnd.
func get_event_target() -> Control:
	if window_man_view != null:
		var target: Control = window_man_view.resolve_input_target()
		if target != null:
			return target
	return self


# @c_ref: sub_8F8B61, sub_8F8B99, sub_8F8BEE (ca_part2.c:146620-146688)
func dispatch_escape() -> bool:
	if not enabled_flag:
		return false
	if window_man_view != null and window_man_view.handle_escape():
		return true
	if active_stage != null and is_instance_valid(active_stage) and active_stage.has_method("on_escape_pressed"):
		return bool(active_stage.call("on_escape_pressed"))
	return false


# @c_ref: sub_A783C5, sub_8F8B61
func on_app_activate(is_active: bool) -> void:
	app_activated.emit(is_active)
	if window_man_view != null:
		var top: Control = window_man_view.get_top_modal()
		if top != null and top.has_method("on_app_activate"):
			top.call("on_app_activate", is_active)
			return
	if active_stage != null and is_instance_valid(active_stage) and active_stage.has_method("on_app_activate"):
		active_stage.call("on_app_activate", is_active)


# @c_ref: sub_8F995D, sub_8F939A (ca_part2.c:147080-147457)
# Verified C hook: when current_stage_id == 11 and packet_id == 117, triggers transition to stage 12.
func dispatch_packet(packet_id: int, payload: Dictionary = {}) -> bool:
	if current_stage_id == STAGE_ID_HOOK_SOURCE and packet_id == PACKET_ID_STAGE11_TRIGGER:
		if has_stage_registration(STAGE_ID_HOOK_TARGET):
			change_stage(STAGE_ID_HOOK_TARGET)
			return true
		stage_factory_missing.emit(STAGE_ID_HOOK_TARGET)
		return false
	if active_stage != null and is_instance_valid(active_stage) and active_stage.has_method("on_packet_received"):
		return bool(active_stage.call("on_packet_received", packet_id, payload))
	return false
