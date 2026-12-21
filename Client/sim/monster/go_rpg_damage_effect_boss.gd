# @orig_class: CGORPGDamageEffectBoss
# @c_ref: game_screen_matrix.md (CGORPGDamageEffectBoss)
# @status: done
class_name GORPGDamageEffectBoss
extends GameObject

var damage_amount: int = 0
var is_critical: bool = false
var remaining_ticks: int = 24


func trigger(p_damage: int, p_crit: bool, x: int, y: int) -> void:
	damage_amount = maxi(0, p_damage)
	is_critical = p_crit
	remaining_ticks = 24
	set_pos(x, y)
	set_valid(true)
