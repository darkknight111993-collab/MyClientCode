# @orig_class: CEffectMan
# @status: done
class_name EffectMan
extends RefCounted

var object_category: int = AssetEnums.EObjectCategory.OBJ_EFFECT
var active_effects: Array[RefCounted] = []
var spawned_total: int = 0


# @orig_method: 0x006E170D CEffectMan::CEffectMan
func _init() -> void:
	active_effects = []
	spawned_total = 0


# @orig_method: 0x006E177A CEffectMan::~CEffectMan
func dispose() -> void:
	active_effects.clear()


func register_effect(effect: RefCounted) -> void:
	if effect != null:
		active_effects.append(effect)
		spawned_total += 1


func unregister_effect(effect: RefCounted) -> void:
	active_effects.erase(effect)


func get_active_count() -> int:
	return active_effects.size()
