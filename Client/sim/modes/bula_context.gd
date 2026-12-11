# @orig_class: CBulaContext
# @status: done
class_name BulaContext
extends RefCounted

var bula_hp: int = 8
var bula_max_hp: int = 8
var rage_level: int = 0
var bats_summoned: int = 0


# @orig_method: 0x00745008 CBulaContext::CBulaContext
func _init(p_max_hp: int = 8) -> void:
	bula_max_hp = maxi(p_max_hp, 1)
	bula_hp = bula_max_hp
	rage_level = 0
	bats_summoned = 0


# @orig_method: 0x00745382 CBulaContext::ApplyDamage
func apply_damage(amount: int = 1) -> int:
	bula_hp = maxi(bula_hp - maxi(amount, 1), 0)
	if float(bula_hp) / float(bula_max_hp) <= 0.5:
		rage_level = 2
	elif float(bula_hp) / float(bula_max_hp) <= 0.75:
		rage_level = 1
	return bula_hp
