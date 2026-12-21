# @orig_class: CNpcCollideStrategyFactory
# @c_ref: sub_95E8C8 (game_screen_matrix.md: 3-condition NPC collide check & strategy factory)
# @status: done
class_name NpcCollideStrategyFactory
extends RefCounted


# @c_ref: sub_95E8C8 (3-condition collide check: both valid, not frozen/invuln, hitbox overlap)
static func check_npc_bomber_collide(npc_valid: bool, bomber_alive: bool, npc_frozen: bool, npc_rect: Rect2i, bomber_rect: Rect2i) -> bool:
	if not npc_valid or not bomber_alive:
		return false
	if npc_frozen:
		return false
	return npc_rect.intersects(bomber_rect)
