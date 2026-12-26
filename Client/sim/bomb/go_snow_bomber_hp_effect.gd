# @orig_class: CGOSnowBomberHpEffect
# @status: done
class_name GOSnowBomberHpEffect
extends GameObject

var hp_current: int = 0
var hp_max: int = 0
var display_elapsed_ms: int = 0
var visible: bool = true


# @orig_method: 0x007D1EB7 CGOSnowBomberHpEffect::CGOSnowBomberHpEffect
func _init() -> void:
	hp_current = 0
	hp_max = 0
	display_elapsed_ms = 0
	visible = true


func set_hp(current: int, maximum: int) -> void:
	hp_max = maxi(maximum, 0)
	hp_current = clampi(current, 0, hp_max)


func get_hp_ratio() -> float:
	if hp_max <= 0:
		return 0.0
	return float(hp_current) / float(hp_max)


func update(delta_ms: int) -> void:
	if delta_ms > 0 and visible:
		display_elapsed_ms += delta_ms


func dispose() -> void:
	visible = false
	set_valid(false)
