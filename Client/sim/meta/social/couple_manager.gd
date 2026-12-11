# @orig_class: CCoupleManager
# @status: done
class_name CoupleManager
extends RefCounted

var partner_name: String = ""
var ring_name: String = ""
var love_points: int = 0
var days_together: int = 0


# @orig_method: 0x0090B516 CCoupleManager::CCoupleManager
func _init() -> void:
	partner_name = ""
	ring_name = ""
	love_points = 0
	days_together = 0


# @orig_method: 0x01505916 CCoupleManager::FormCouple
func form_couple(p_partner: String, p_ring: String = "Promise Ring") -> bool:
	if p_partner.strip_edges().is_empty():
		return false
	partner_name = p_partner.strip_edges()
	ring_name = p_ring
	love_points = 100
	days_together = 1
	return true


func add_love_points(amount: int) -> int:
	if partner_name.is_empty():
		return 0
	love_points += maxi(amount, 0)
	return CoupleHelper.compute_couple_level(love_points)


func is_coupled() -> bool:
	return not partner_name.is_empty()
