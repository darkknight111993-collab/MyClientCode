# @orig_class: CGOGinsengEffect
# @c_ref: bomber_tree_matrix.md (CGOBomber+3352, sub_5A700B layer 7, fx/Item/GinsengEffect)
# @status: done
class_name GOGinsengEffect
extends GameObject

const SPRITE_PATH: String = "fx/Item/GinsengEffect"

var active: bool = false
var remaining_ms: int = 0
var elapsed_ms: int = 0


# @c_ref: CGOGinsengEffect::CGOGinsengEffect
func _init() -> void:
	super._init()
	template_name = "Item/GinsengEffect"
	active = false
	remaining_ms = 0
	elapsed_ms = 0


# @c_ref: CGOGinsengEffect::Activate
func activate(duration_ms: int = 5000) -> void:
	active = true
	remaining_ms = maxi(0, duration_ms)
	elapsed_ms = 0
	set_valid(true)


# @c_ref: CGOGinsengEffect::Update
func update(delta_ms: int) -> bool:
	if not active:
		return false
	elapsed_ms += maxi(0, delta_ms)
	remaining_ms -= maxi(0, delta_ms)
	if remaining_ms <= 0:
		deactivate()
		return false
	return true


func deactivate() -> void:
	active = false
	remaining_ms = 0
	set_valid(false)
