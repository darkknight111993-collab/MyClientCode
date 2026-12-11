# @orig_class: CMonSeasonBossHP
# @status: done
class_name MonSeasonBossHP
extends RefCounted

var boss_name: String = ""
var current_hp: int = 0
var max_hp: int = 1
var visible: bool = false
var bound_boss: GONpcObject = null


# @orig_method: 0x007DD4FE CMonSeasonBossHP::CMonSeasonBossHP
func _init() -> void:
	reset()


func reset() -> void:
	boss_name = ""
	current_hp = 0
	max_hp = 1
	visible = false
	bound_boss = null


# @orig_method: 0x007DD537 CMonSeasonBossHP::BindBoss
func bind_boss(boss: GONpcObject) -> void:
	bound_boss = boss
	if boss == null:
		reset()
		return
	boss_name = boss.monster_name
	max_hp = maxi(boss.max_hp, 1)
	current_hp = clampi(boss.hp, 0, max_hp)
	visible = boss.is_valid and boss.hp > 0


func sync_from_boss() -> void:
	if bound_boss == null:
		return
	current_hp = clampi(bound_boss.hp, 0, maxi(bound_boss.max_hp, 1))
	max_hp = maxi(bound_boss.max_hp, 1)
	visible = bound_boss.is_valid and current_hp > 0


func get_hp_ratio() -> float:
	return clampf(float(current_hp) / float(maxi(max_hp, 1)), 0.0, 1.0)
