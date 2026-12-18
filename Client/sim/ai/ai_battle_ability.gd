# @orig_class: CAIBattleAbility
# @status: done
class_name AIBattleAbility
extends RefCounted

var difficulty_level: int = 2
var think_interval_ticks: int = 8
var fight_bias: float = 1.0
var item_bias: float = 0.95
var block_break_bias: float = 0.8
var push_block_bias: float = 0.45
var move_aside_bias: float = 0.35
var bomb_aggression: float = 0.75
var stupid_chance_pct: int = 5
var reaction_delay_ticks: int = 2
var bomb_cooldown_ticks: int = 45
var can_use_needle: bool = true


# @orig_method: 0x00788261 CAIBattleAbility::CAIBattleAbility
func _init(p_level: int = 2) -> void:
	configure_for_level(p_level)


# @orig_method: 0x0078831C CAIBattleAbility::ConfigureForLevel
func configure_for_level(p_level: int) -> void:
	difficulty_level = clampi(p_level, 1, 5)
	think_interval_ticks = maxi(14 - difficulty_level * 2, 2)
	fight_bias = 0.54 + float(difficulty_level) * 0.18
	item_bias = 0.70 + float(difficulty_level) * 0.13
	block_break_bias = 0.65 + float(difficulty_level) * 0.09
	push_block_bias = 0.30 + float(difficulty_level) * 0.10
	move_aside_bias = 0.45 - float(difficulty_level) * 0.04
	bomb_aggression = clampf(0.40 + float(difficulty_level) * 0.12, 0.2, 1.0)
	stupid_chance_pct = maxi(18 - difficulty_level * 4, 0) if difficulty_level < 5 else 0
	reaction_delay_ticks = maxi(4 - difficulty_level, 0)
	bomb_cooldown_ticks = maxi(72 - difficulty_level * 11, 16)
	can_use_needle = difficulty_level >= 2
