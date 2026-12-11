# @orig_class: CCoupleHelper
# @status: done
class_name CoupleHelper
extends RefCounted


# @orig_method: 0x0090AD37 CCoupleHelper::ComputeCoupleLevel
static func compute_couple_level(love_points: int) -> int:
	return 1 + mini(int(maxi(love_points, 0) / 500), 9)


# @orig_method: 0x01505137 CCoupleHelper::GetBonusExpPercent
static func get_bonus_exp_percent(love_points: int) -> int:
	return compute_couple_level(love_points) * 5
