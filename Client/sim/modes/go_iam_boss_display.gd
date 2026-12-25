# @orig_class: CGOIamBossDisplay
# @status: done
class_name GOIamBossDisplay
extends GODisplay

var boss_hp: int = 0
var boss_max_hp: int = 1
var survivors_left: int = 0


# @orig_method: 0x004A6A1D CGOIamBossDisplay::CGOIamBossDisplay
func _init() -> void:
	super._init("I AM BOSS", true)
	boss_hp = 0
	boss_max_hp = 1
	survivors_left = 0


# @c_ref: ca_part1.c:sub_4A6A58 (dtor ~CGOIamBossDisplay, L135459-135464)
# TODO_VERIFY: exact HUD update helper (previously mis-anchored to dtor 0x004A6A58).
func update_boss_hud(p_hp: int, p_max_hp: int, p_survivors: int) -> void:
	boss_hp = maxi(p_hp, 0)
	boss_max_hp = maxi(p_max_hp, 1)
	survivors_left = maxi(p_survivors, 0)
	set_value(boss_hp, "BOSS HP:%d/%d | HUMANS:%d" % [boss_hp, boss_max_hp, survivors_left])
