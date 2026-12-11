# @orig_class: CBombMissileCollider
# @status: done
class_name BombMissileCollider
extends RefCounted

var _missile_ref: WeakRef = null
var missile: RefCounted:
	get:
		if _missile_ref == null:
			return null
		return _missile_ref.get_ref() as RefCounted
	set(v):
		_missile_ref = weakref(v) if v != null else null


# @orig_method: 0x0073F4F3 CBombMissileCollider::CBombMissileCollider
func _init(p_missile: RefCounted = null) -> void:
	missile = p_missile


# @orig_method: 0x00952297 CNpcCollideStrategy::HookA
func on_collide_hook_a() -> int:
	return 0


# @orig_method: 0x009522A6 CNpcCollideStrategy::HookB
func on_collide_hook_b() -> int:
	return 0


# @orig_method: 0x0073F521 CBombMissileCollider::OnCollide
func on_collide(_target: Variant = null) -> Dictionary:
	var m: RefCounted = missile
	var impact_triggered: bool = false
	if m != null and m.has_method("can_detonate") and bool(m.call("can_detonate")):
		if m.has_method("on_impact"):
			m.call("on_impact")
		impact_triggered = true
	return {
		"handled": true,
		"impact_triggered": impact_triggered,
	}
