# @orig_class: CComponentAddOnMonster
# @status: done
class_name ComponentAddOnMonster
extends RefCounted

var owner_monster_id: int = 0
var enrage_hp_ratio: float = 0.35
var enraged: bool = false
var bonus_speed: float = 1.5
var shield_hits: int = 0


# @orig_method: 0x007BF16D CComponentAddOnMonster::CComponentAddOnMonster
func _init(p_monster_id: int = 0, p_enrage_ratio: float = 0.35) -> void:
	owner_monster_id = p_monster_id
	enrage_hp_ratio = clampf(p_enrage_ratio, 0.05, 0.9)
	enraged = false
	bonus_speed = 1.5
	shield_hits = 0


func evaluate_enrage(monster: GONpcObject) -> bool:
	if monster == null or monster.max_hp <= 0:
		return false
	if not enraged and float(monster.hp) / float(monster.max_hp) <= enrage_hp_ratio:
		enraged = true
		monster.move_speed += bonus_speed
		return true
	return false


func absorb_hit() -> bool:
	if shield_hits > 0:
		shield_hits -= 1
		return true
	return false
