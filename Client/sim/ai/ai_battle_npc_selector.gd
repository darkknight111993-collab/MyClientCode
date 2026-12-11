# @orig_class: CAIBattleNpcSelector
# @status: done
class_name AIBattleNpcSelector
extends RefCounted

const NPC_ROSTER: Array[Dictionary] = [
	{"npc_id": 100, "char_id": 0, "name": "BazziBot", "tier": 1},
	{"npc_id": 101, "char_id": 1, "name": "DaoBot", "tier": 1},
	{"npc_id": 102, "char_id": 2, "name": "MaridBot", "tier": 2},
	{"npc_id": 103, "char_id": 3, "name": "CappiBot", "tier": 2},
	{"npc_id": 104, "char_id": 4, "name": "UniBot", "tier": 3},
	{"npc_id": 105, "char_id": 5, "name": "KephiBot", "tier": 3},
	{"npc_id": 106, "char_id": 6, "name": "SuBot", "tier": 4},
	{"npc_id": 107, "char_id": 7, "name": "HooUUBot", "tier": 5},
]

var selected_npcs: Array[Dictionary] = []
var seed_value: int = 42


# @orig_method: 0x006BB5ED CAIBattleNpcSelector::CAIBattleNpcSelector
func _init(p_seed: int = 42) -> void:
	seed_value = p_seed
	selected_npcs = []


# @orig_method: 0x006BBFF5 CAIBattleNpcSelector::SelectNpcs
func select_npcs(count: int, target_tier: int = 2, exclude_char_id: int = -1) -> Array[Dictionary]:
	selected_npcs.clear()
	var clamped_count: int = clampi(count, 0, NPC_ROSTER.size())
	var candidates: Array[Dictionary] = []
	for entry: Dictionary in NPC_ROSTER:
		if int(entry["char_id"]) == exclude_char_id:
			continue
		if absi(int(entry["tier"]) - target_tier) <= 2:
			candidates.append(entry)
	if candidates.size() < clamped_count:
		candidates = NPC_ROSTER.duplicate()
	var idx: int = absi(seed_value) % maxi(candidates.size(), 1)
	for _i in range(clamped_count):
		if candidates.is_empty():
			break
		var pick: Dictionary = candidates[idx % candidates.size()]
		selected_npcs.append(pick.duplicate())
		candidates.remove_at(idx % candidates.size())
		idx += 1
	return selected_npcs
