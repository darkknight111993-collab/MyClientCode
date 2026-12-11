# @orig_class: CPetTrailEffectSP
# @status: done
class_name PetTrailEffectSP
extends PetTrailEffect

var sparkle_scale: float = 1.5


# @orig_method: 0x0095D3AC CPetTrailEffectSP::CPetTrailEffectSP
func _init() -> void:
	super._init()
	sparkle_scale = 1.5


# @orig_method: 0x015577AC CPetTrailEffectSP::SpawnSpecial
func spawn_special_trail(x: int, y: int, ttl_ticks: int = 18, p_scale: float = 1.5) -> void:
	sparkle_scale = maxf(p_scale, 0.5)
	spawn_trail(x, y, ttl_ticks)
