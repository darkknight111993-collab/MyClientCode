# @orig_class: CMonSeason2HpUI
# @status: done
class_name MonSeason2HpUI
extends RefCounted

var max_hp: int = 3
var current_hp: int = 3
var visible: bool = true


# @orig_method: 0x007DD438 CMonSeason2HpUI::CMonSeason2HpUI
func _init(p_max_hp: int = 3) -> void:
	max_hp = maxi(p_max_hp, 1)
	current_hp = max_hp
	visible = true


# @orig_method: 0x007DD4B3 CMonSeason2HpUI::SetHp
func set_hp(p_current: int, p_max: int = -1) -> void:
	if p_max > 0:
		max_hp = p_max
	current_hp = clampi(p_current, 0, max_hp)


func get_ratio() -> float:
	return clampf(float(current_hp) / float(maxi(max_hp, 1)), 0.0, 1.0)
