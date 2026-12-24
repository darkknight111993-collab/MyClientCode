# @orig_class: CNpcCollisionChecker
# @c_ref: ca_part2.c:sub_953D7A (L226525 ctor), sub_953BFF (L226455 register strategy), sub_953086..sub_9532F6 (strategy chain dispatch), sub_953586 (L226113 bomber special), sub_953675 (L226165 user AABB collide), sub_953739 (solid npc), sub_954148 (L226807 Update); ca_part1.c:sub_5A0083 (L344941 bomber rect), sub_75D02A (L703336 npc rect), sub_44B99D (AABB overlap)
# @status: done
class_name NpcCollisionChecker
extends RefCounted

var owner_npc: GONpcObject = null
var strategies: Array[NpcCollideStrategy] = []


# @orig_method: 0x00953D7A CNpcCollisionChecker::CNpcCollisionChecker
func _init(p_npc: GONpcObject = null) -> void:
	owner_npc = p_npc
	strategies = []


# @orig_method: 0x00953BFF CNpcCollisionChecker::AddStrategy
# Note: in C++ strategies are evaluated in stack order (most recently registered / subclass strategy first, base CBasicMonCollider fallback last).
func add_strategy(strategy: NpcCollideStrategy) -> void:
	if strategy == null:
		return
	if strategy.owner_npc == null:
		strategy.owner_npc = owner_npc
	strategies.push_front(strategy)


func clear_strategies() -> void:
	strategies.clear()


# @orig_method: 0x0044B99D RectIntersectsInclusive
# @c_ref: ca_part1.c:sub_44B99D: a.right >= b.left && b.right >= a.left && a.bottom >= b.top && b.bottom >= a.top
static func rects_overlap(a: Rect2i, b: Rect2i) -> bool:
	if a.size.x <= 0 or a.size.y <= 0 or b.size.x <= 0 or b.size.y <= 0:
		return false
	var a_right: int = a.position.x + a.size.x
	var a_bottom: int = a.position.y + a.size.y
	var b_right: int = b.position.x + b.size.x
	var b_bottom: int = b.position.y + b.size.y
	return a_right >= b.position.x and b_right >= a.position.x and a_bottom >= b.position.y and b_bottom >= a.position.y


# @orig_method: 0x005A0083 CGOBomber::GetCollisionRect
# @c_ref: ca_part1.c:sub_5A0083 (L344941-344966):
# normal: Rect2i(pos_x + 10, pos_y - 29, 20, 20)
# small/riding (vtable+392): Rect2i(cx - 3, cy - 3, 6, 6)
static func get_bomber_collision_rect(bomber: GOBomber) -> Rect2i:
	if bomber == null:
		return Rect2i()
	return Rect2i(bomber.pos_x + 10, bomber.pos_y - 29, 20, 20)


# @orig_method: 0x0075D02A CGONpcBasicMon::GetCollisionRect
# @c_ref: ca_part1.c:sub_75D02A (L703336-703354):
# left = pos_x + collisionBase.x
# top  = pos_y - collisionBase.y - collisionSize.y
# size = (collisionSize.x, collisionSize.y)
static func get_npc_collision_rect(npc: GONpcObject) -> Rect2i:
	if npc == null:
		return Rect2i()
	return npc.get_collision_rect()


# @orig_method: 0x00953184 CNpcCollisionChecker::CanCollideUser
func _can_collide_user(bomber: GOBomber) -> bool:
	for strat: NpcCollideStrategy in strategies:
		if strat == null:
			continue
		var res: Dictionary = strat.can_collide_user(bomber)
		if bool(res.get("handled", false)):
			return bool(res.get("allow", false))
	return false


# @orig_method: 0x00953205 CNpcCollisionChecker::OnCollideUser
func _on_collide_user(bomber: GOBomber) -> Dictionary:
	for strat: NpcCollideStrategy in strategies:
		if strat == null:
			continue
		var res: Dictionary = strat.on_collide_user(bomber)
		if bool(res.get("handled", false)):
			return res.get("event", {}) as Dictionary
	return {}


# @orig_method: 0x00953086 CNpcCollisionChecker::CanCollideBomberSpecial
func _can_collide_bomber_special(bomber: GOBomber, is_npc_side: bool) -> bool:
	for strat: NpcCollideStrategy in strategies:
		if strat == null:
			continue
		var res: Dictionary = strat.can_collide_bomber_special(bomber, is_npc_side)
		if bool(res.get("handled", false)):
			return bool(res.get("allow", false))
	return false


# @orig_method: 0x0095310A CNpcCollisionChecker::OnCollideBomberSpecial
func _on_collide_bomber_special(bomber: GOBomber, is_npc_side: bool) -> Dictionary:
	for strat: NpcCollideStrategy in strategies:
		if strat == null:
			continue
		var res: Dictionary = strat.on_collide_bomber_special(bomber, is_npc_side)
		if bool(res.get("handled", false)):
			return res.get("event", {}) as Dictionary
	return {}


# @orig_method: 0x00953675 CNpcCollisionChecker::CheckUserCollisions
# @c_ref: ca_part2.c:sub_953675 (L226165-226204):
# Guards: bomber valid (vtable+232), !sub_59C61B (not hidden/removed), !sub_596CE4 (not invuln), !(bomber+381)->vtable[+132](-1) (not dead).
# Note: does NOT exclude trapped-in-bubble (+152); touching an NPC while trapped still triggers OnCollideUser -> sub_5AF0BD -> instant die.
# Checks pixel AABB overlap sub_44B99D(bomber_rect, npc_rect) -> sub_953184 -> sub_953205.
func check_user_collisions(bombers: Array[GOBomber]) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if owner_npc == null or not owner_npc.is_valid or owner_npc.state == 1 or (owner_npc.max_hp > 0 and owner_npc.hp <= 0):
		return events
	if owner_npc is GONpcBasicMon and (owner_npc as GONpcBasicMon).is_frozen:
		return events
	var npc_rect: Rect2i = get_npc_collision_rect(owner_npc)
	if npc_rect.size.x <= 0 or npc_rect.size.y <= 0:
		return events
	for bomber: GOBomber in bombers:
		if bomber == null or not bomber.is_valid:
			continue
		if bomber.is_dead:
			continue
		if bomber.invuln_timer > 0 or int(bomber.buff_timers.get("shield", 0)) > 0:
			continue
		var bomber_rect: Rect2i = get_bomber_collision_rect(bomber)
		if not rects_overlap(bomber_rect, npc_rect):
			continue
		if _can_collide_user(bomber):
			var ev: Dictionary = _on_collide_user(bomber)
			if not ev.is_empty():
				events.append(ev)
	return events


# @orig_method: 0x00954148 CNpcCollisionChecker::Update
# @c_ref: ca_part2.c:sub_954148 (L226807-226832):
# 1. If collision_flames != 0 -> flame/melee/collidingObj checks (handled by explosion/combat pipeline)
# 2. sub_953586: bomber special interactions
# 3. If collision_user != 0 -> sub_953675 (user pixel AABB overlap -> strategy chain -> CGOBomber::OnCollideNpc)
# 4. If collision_solid != 0 -> sub_953739 (NPC-vs-NPC solid)
func update(bombers: Array[GOBomber]) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if owner_npc == null or not owner_npc.is_valid or owner_npc.state == 1 or (owner_npc.max_hp > 0 and owner_npc.hp <= 0):
		return events
	# L226821: *sub_5B8F5F(npc) == collision_user
	if owner_npc.collision_user != 0:
		var user_events: Array[Dictionary] = check_user_collisions(bombers)
		for ev: Dictionary in user_events:
			events.append(ev)
	return events
