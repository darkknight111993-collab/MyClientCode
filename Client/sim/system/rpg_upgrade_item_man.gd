# @orig_class: CRPGUpgradeItemMan
# @status: done
class_name RPGUpgradeItemMan
extends RefCounted

var upgrade_recipes: Dictionary = {}


# @orig_method: 0x0056FFF5 CRPGUpgradeItemMan::CRPGUpgradeItemMan
func _init() -> void:
	upgrade_recipes = {}


# @orig_method: 0x00570064 CRPGUpgradeItemMan::~CRPGUpgradeItemMan
func dispose() -> void:
	upgrade_recipes.clear()


func register_recipe(item_id: int, target_level: int, cost: int, success_rate_pct: int) -> void:
	upgrade_recipes["%d_%d" % [item_id, target_level]] = {
		"item_id": item_id,
		"level": target_level,
		"cost": maxi(cost, 0),
		"rate": clampi(success_rate_pct, 0, 100),
	}


func get_recipe(item_id: int, target_level: int) -> Dictionary:
	return upgrade_recipes.get("%d_%d" % [item_id, target_level], {})
