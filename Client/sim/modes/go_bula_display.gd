# @orig_class: CGOBulaDisplay
# @status: done
class_name GOBulaDisplay
extends GODisplay

var boss_hp: int = 8


# @orig_method: 0x00746A19 CGOBulaDisplay::CGOBulaDisplay
func _init() -> void:
	super._init("BULA", true)
	boss_hp = 8


# @orig_method: 0x00746A54 CGOBulaDisplay::UpdateBulaHp
func update_bula_hp(p_hp: int, p_max: int) -> void:
	boss_hp = maxi(p_hp, 0)
	set_value(boss_hp, "BULA HP:%d/%d" % [boss_hp, maxi(p_max, 1)])
