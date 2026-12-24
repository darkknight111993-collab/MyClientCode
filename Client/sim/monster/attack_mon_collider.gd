# @orig_class: CAttackMonCollider
# @c_ref: ca_part1.c:sub_73EFCD (L676035 ctor), sub_73EFFB (L676047 OnCollideUser: state == 32 -> vtable+420(slot), else handled=0 fallthrough)
# @status: done
class_name AttackMonCollider
extends NpcCollideStrategy

const STATE_CHARGE_ATTACK: int = 32


# @orig_method: 0x0073EFCD CAttackMonCollider::CAttackMonCollider
func _init(p_owner: GONpcObject = null) -> void:
	super._init(p_owner)


# @orig_method: 0x0073EFFB CAttackMonCollider::OnCollideUser
# @c_ref: ca_part1.c:L676047-676060:
# If npc.state == 32: dispatches attack-mon hit (vtable+420(slot)) and sets handled = 1.
# Otherwise sets handled = 0 so CNpcCollisionChecker falls through to CBasicMonCollider.
func on_collide_user(bomber: GOBomber) -> Dictionary:
	if owner_npc != null and owner_npc.state == STATE_CHARGE_ATTACK and bomber != null:
		return {
			"handled": true,
			"event": {
				"kind": "attack_mon_hit",
				"slot": bomber.player_slot,
				"npc": owner_npc,
			},
		}
	return {"handled": false, "event": {}}
