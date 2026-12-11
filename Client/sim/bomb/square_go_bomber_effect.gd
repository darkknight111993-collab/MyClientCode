# @orig_class: CSquareGOBomberEffect
# @status: done
class_name SquareGOBomberEffect
extends GOBomberEffect

var square_effect_param: int = 0
var elapsed_ms: int = 0
var is_active: bool = true


# @orig_method: 0x00576209 CSquareGOBomberEffect::CSquareGOBomberEffect
func _init(p_param: int = 0) -> void:
	super._init()
	square_effect_param = p_param
	is_active = true


func update(delta_ms: int) -> void:
	if not is_active or delta_ms <= 0:
		return
	elapsed_ms += delta_ms


func stop() -> void:
	is_active = false
