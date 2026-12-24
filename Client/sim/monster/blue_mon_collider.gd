# @orig_class: CBlueMonCollider
# @c_ref: ca_part1.c:sub_73F061 (L676076 ctor), sub_73F08F (L676088 CanCollideUser: handled = ((state - 15) <= 1), returns 0)
# @status: done
class_name BlueMonCollider
extends NpcCollideStrategy


# @orig_method: 0x0073F061 CBlueMonCollider::CBlueMonCollider
func _init(p_owner: GONpcObject = null) -> void:
	super._init(p_owner)


# @orig_method: 0x0073F08F CBlueMonCollider::CanCollideUser
# @c_ref: ca_part1.c:L676088-676092:
# *out_handled = (unsigned int)(npc.state - 15) <= 1; return 0;
# Blocks player contact during states 15..16; otherwise falls through to CBasicMonCollider.
func can_collide_user(_bomber: GOBomber) -> Dictionary:
	if owner_npc != null and (owner_npc.state == 15 or owner_npc.state == 16):
		return {"allow": false, "handled": true}
	return {"allow": false, "handled": false}
