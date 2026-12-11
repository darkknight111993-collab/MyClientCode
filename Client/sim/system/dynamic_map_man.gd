# @orig_class: CDynamicMapMan
# @status: done
class_name DynamicMapMan
extends RefCounted

var actions: Array[MapAction] = []
var current_index: int = 0
var elapsed_ms: int = 0
var running: bool = false


# @orig_method: 0x006DFF98 CDynamicMapMan::CDynamicMapMan
func _init() -> void:
	actions = []
	current_index = 0
	elapsed_ms = 0
	running = false


# @orig_method: 0x006E00C0 CDynamicMapMan::~CDynamicMapMan
func dispose() -> void:
	actions.clear()
	current_index = 0
	running = false


func add_action(action: MapAction) -> void:
	if action != null:
		actions.append(action)


func step(delta_ms: int) -> void:
	if not running or current_index >= actions.size():
		return
	elapsed_ms += maxi(delta_ms, 0)
	var act: MapAction = actions[current_index]
	if act != null and act.has_method("execute"):
		if bool(act.call("execute", delta_ms)):
			current_index += 1
