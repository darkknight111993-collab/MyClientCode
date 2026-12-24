# @orig_class: CNpcCollideStrategyFactory
# @c_ref: ca_part1.c:sub_742527..sub_742AD9 (L679243-679520); ca_part2.c:sub_953D7A, sub_954148
# @status: done
class_name NpcCollideStrategyFactory
extends RefCounted


# @orig_method: 0x00742527 CNpcCollideStrategyFactory::CreateForBasicMon
static func create_for_basic_mon(npc: GONpcObject) -> BasicMonCollider:
	return BasicMonCollider.new(npc)


# @orig_method: 0x00742578 CNpcCollideStrategyFactory::CreateForAttackMon
static func create_for_attack_mon(npc: GONpcObject) -> AttackMonCollider:
	return AttackMonCollider.new(npc)


# @orig_method: 0x007425C9 CNpcCollideStrategyFactory::CreateForBlueMon
static func create_for_blue_mon(npc: GONpcObject) -> BlueMonCollider:
	return BlueMonCollider.new(npc)


# @orig_method: 0x0074261A CNpcCollideStrategyFactory::CreateForIceMon
static func create_for_ice_mon(npc: GONpcObject) -> IceMonCollider:
	return IceMonCollider.new(npc)


# @orig_method: 0x0074270D CNpcCollideStrategyFactory::CreateForEggMon
static func create_for_egg_mon(npc: GONpcObject) -> EggMonCollider:
	return EggMonCollider.new(npc)


# @orig_method: 0x00742851 CNpcCollideStrategyFactory::CreateForBounceMon
static func create_for_bounce_mon(npc: GONpcObject) -> BounceMonCollider:
	return BounceMonCollider.new(npc)


# @orig_method: 0x00742944 CNpcCollideStrategyFactory::CreateForMiniGolemMon
static func create_for_mini_golem_mon(npc: GONpcObject) -> MiniGolemCollider:
	return MiniGolemCollider.new(npc)


# @orig_method: 0x007429E6 CNpcCollideStrategyFactory::CreateForRabbit
static func create_for_rabbit(npc: GONpcObject) -> RabbitCollider:
	return RabbitCollider.new(npc)


# @orig_method: 0x00742A37 CNpcCollideStrategyFactory::CreateForWriggle
static func create_for_wriggle(npc: GONpcObject) -> WriggleCollider:
	return WriggleCollider.new(npc)


# @c_ref: ca_part2.c:sub_953675 + ca_part1.c:sub_44B99D — pixel AABB overlap helper
static func check_npc_bomber_collide(npc_valid: bool, bomber_alive: bool, npc_frozen: bool, npc_rect: Rect2i, bomber_rect: Rect2i) -> bool:
	if not npc_valid or not bomber_alive:
		return false
	if npc_frozen:
		return false
	return NpcCollisionChecker.rects_overlap(npc_rect, bomber_rect)
