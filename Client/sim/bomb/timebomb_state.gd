# @orig_class: CTimebombState
# @status: done
class_name TimebombState
extends RefCounted

const STATE_NONDETERMINED: int = 0
const STATE_DETERMINING: int = 1
const STATE_ROULETTE_STOPPING: int = 2
const STATE_DETERMINED: int = 3

var _component_ref: WeakRef = null
var component: RefCounted:
	get:
		if _component_ref == null:
			return null
		return _component_ref.get_ref() as RefCounted
	set(v):
		_component_ref = weakref(v) if v != null else null


# @orig_method: 0x0074F033 CTimebombState::CTimebombState
func _init(p_component: RefCounted = null) -> void:
	component = p_component


func enter(_remaining_ms: int = 0) -> void:
	pass


func exit() -> void:
	pass


# @orig_method: 0x0074F955 CTimebombState::HandleTransitionToDetermining
func on_packet(sub_op: int, _payload: Variant = null) -> bool:
	var comp: RefCounted = component
	if comp == null or sub_op != 1:
		return false
	if comp.has_method("set_state"):
		comp.call("set_state", STATE_DETERMINING)
	return true


# @orig_method: 0x0074F087 CTimebombState::Update
func update(_remaining_ms: int = 0) -> void:
	pass


# @orig_method: 0x0074F088 CTimebombState::Render
func get_render_state() -> Dictionary:
	return {}
