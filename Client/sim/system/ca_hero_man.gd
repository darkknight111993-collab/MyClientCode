# @orig_class: CCAHeroMan
# @status: done
class_name CAHeroMan
extends RefCounted

var heroes: Dictionary = {}
var selected_hero_id: int = -1


# @orig_method: 0x0041D608 CCAHeroMan::CCAHeroMan
func _init() -> void:
	heroes = {}
	selected_hero_id = -1


# @orig_method: 0x0041D6FF CCAHeroMan::~CCAHeroMan
func dispose() -> void:
	heroes.clear()
	selected_hero_id = -1


func register_hero(hero_id: int, stats: Dictionary) -> void:
	heroes[hero_id] = stats.duplicate(true)


func select_hero(hero_id: int) -> bool:
	if not heroes.has(hero_id):
		return false
	selected_hero_id = hero_id
	return true
