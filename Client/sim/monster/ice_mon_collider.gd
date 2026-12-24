# @orig_class: CIceMonCollider
# @c_ref: ca_part1.c:sub_73F0D5 (L676101 ctor), sub_73FB58 (L676691 CanCollideUser), sub_73FBAC (L676711 OnCollideUser)
# @status: done
class_name IceMonCollider
extends NpcCollideStrategy


# @orig_method: 0x0073F0D5 CIceMonCollider::CIceMonCollider
func _init(p_owner: GONpcObject = null) -> void:
	super._init(p_owner)


# @orig_method: 0x0073FB58 CIceMonCollider::CanCollideUser
# @c_ref: ca_part1.c:L676691-676708: blocks user collision when state in {19, 22, 23}; else handled=0 fallthrough.
func can_collide_user(_bomber: GOBomber) -> Dictionary:
	if owner_npc != null and (owner_npc.state == 19 or owner_npc.state == 22 or owner_npc.state == 23):
		return {"allow": false, "handled": true}
	return {"allow": true, "handled": false}


# @orig_method: 0x0073FBAC CIceMonCollider::OnCollideUser
# @c_ref: ca_part1.c:L676711-676741: when state in {20, 21}, handles ice-mon special collision; else handled=0 fallthrough to CBasicMonCollider.
func on_collide_user(bomber: GOBomber) -> Dictionary:
	if owner_npc != null and (owner_npc.state == 20 or owner_npc.state == 21) and bomber != null:
		return {
			"handled": true,
			"event": {
				"kind": "ice_mon_special",
				"slot": bomber.player_slot,
				"npc": owner_npc,
			},
		}
	return {"handled": false, "event": {}}
