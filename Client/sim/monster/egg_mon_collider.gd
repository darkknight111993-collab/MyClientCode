# @orig_class: CEggMonCollider
# @c_ref: ca_part1.c:sub_73F27C (L676214 ctor), sub_73F2AA (L676227 CanCollideUser: state == 11 blocks), sub_73F2E4 (L676242 handled=0)
# @status: done
class_name EggMonCollider
extends NpcCollideStrategy


# @orig_method: 0x0073F27C CEggMonCollider::CEggMonCollider
func _init(p_owner: GONpcObject = null) -> void:
	super._init(p_owner)


# @orig_method: 0x0073F2AA CEggMonCollider::CanCollideUser
func can_collide_user(_bomber: GOBomber) -> Dictionary:
	if owner_npc != null and owner_npc.state == 11:
		return {"allow": false, "handled": true}
	return {"allow": true, "handled": false}
