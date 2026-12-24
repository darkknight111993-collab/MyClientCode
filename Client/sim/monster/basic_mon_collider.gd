# @orig_class: CBasicMonCollider
# @c_ref: ca_part1.c:sub_73FA2C (L676631 ctor), sub_73FA78 (L676649 OnCollideUser/Bomber -> CGOBomber::vtable[+488] sub_5AF0BD -> sub_71538D(slot, 1))
# @status: done
class_name BasicMonCollider
extends NpcCollideStrategy


# @orig_method: 0x0073FA2C CBasicMonCollider::CBasicMonCollider
func _init(p_owner: GONpcObject = null) -> void:
	super._init(p_owner)


# @c_ref: ca_part1.c:sub_73FA2C — allows user collision unless NPC is invalid/dead/frozen
func can_collide_user(bomber: GOBomber) -> Dictionary:
	if owner_npc == null or not owner_npc.is_valid or owner_npc.state == 1 or (owner_npc.max_hp > 0 and owner_npc.hp <= 0):
		return {"allow": false, "handled": true}
	if bomber == null or bomber.is_dead:
		return {"allow": false, "handled": true}
	return {"allow": true, "handled": true}


# @orig_method: 0x0073FA78 CBasicMonCollider::OnCollideUser
# @c_ref: ca_part1.c:sub_73FA78 (L676649-676661):
# Sets *out_handled = 1.
# When a4 == 0 (normal bomber contact): calls bomber->vtable[+488](this->npc) = CGOBomber::sub_5AF0BD -> sub_71538D(slot, 1) (instant kill + drop items).
# When a4 != 0 (special freeze hit): freezes NPC for 5000ms (sub_75D1DE) + SFX 290.
func on_collide_user(bomber: GOBomber) -> Dictionary:
	if bomber == null:
		return {"handled": true, "event": {}}
	return {
		"handled": true,
		"event": {
			"kind": "bomber_collide_npc",
			"slot": bomber.player_slot,
			"npc": owner_npc,
			"drop_items": true, # a3 = 1 in sub_5AF0BD -> sub_71538D(v4, 1)
		},
	}


# @c_ref: ca_part1.c:sub_73FA78 (L676652-676656): a4 != 0 freezes NPC for 5000ms + SFX 290
func on_collide_bomber_special(bomber: GOBomber, is_npc_side: bool) -> Dictionary:
	if is_npc_side and owner_npc is GONpcBasicMon:
		(owner_npc as GONpcBasicMon).freeze(GONpcBasicMon.FREEZE_DURATION_MS)
		return {
			"handled": true,
			"event": {
				"kind": "npc_frozen",
				"npc": owner_npc,
				"sfx_id": GONpcBasicMon.SFX_FREEZE,
			},
		}
	return on_collide_user(bomber)
