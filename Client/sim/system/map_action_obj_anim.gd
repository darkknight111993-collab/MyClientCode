# @orig_class: CMapActionObjAnim
# @status: done
class_name MapActionObjAnim
extends MapAction

var target_object_id: int = -1
var anim_id: int = 0
var loop_anim: bool = false
var started: bool = false


# @orig_method: 0x00772B03 CMapActionObjAnim::CMapActionObjAnim
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	target_object_id = -1
	anim_id = 0
	loop_anim = false
	started = false


# @orig_method: 0x00772B3E CMapActionObjAnim::~CMapActionObjAnim
func dispose() -> void:
	is_bound_state = 0


func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	started = true
	is_bound_state = 2
	return true
