# @orig_class: CAIBattleNpcSelector
# @status: done
class_name AIBattleNpcSelector
extends RefCounted

# Authentic ca.exe selectable AI Battle NPCs (sub_96F4AE + sub_5E86FC + dword_E34048):
#   Season 0/1 (Classic)    : 20..23 (N01..N04, AIBattle_SelChara00..03)
#   Season 2   (Girl Idols) : 28..31 (N09..N12, AIBattleSeason2_SelChara_Girl01..04)
#   Season 3   (Boy Idols)  : 32..35 (N13..N16, AIBattleSeason2_SelChara_Boy01..04)
# Event NPCs (24 N05, 25 N06, 26 DarkHero, 27 FortuneStar, 36 FatStalker,
# 37 FighterOfLegend, 38 WhiteAngel, 39 Santa) are server-spawned and excluded here.
const NPC_ROSTER: Array[Dictionary] = [
	{"npc_id": 20, "char_id": 20, "code": "N01", "name": "N01", "season": 1, "unlock_score": 0, "tier": 1},
	{"npc_id": 21, "char_id": 21, "code": "N02", "name": "Gorill", "season": 1, "unlock_score": 0, "tier": 1},
	{"npc_id": 22, "char_id": 22, "code": "N03", "name": "KongKong", "season": 1, "unlock_score": 500, "tier": 2},
	{"npc_id": 23, "char_id": 23, "code": "N04", "name": "N04", "season": 1, "unlock_score": 1000, "tier": 2},
	{"npc_id": 28, "char_id": 28, "code": "N09", "name": "Girl01", "season": 2, "unlock_score": 0, "tier": 2},
	{"npc_id": 29, "char_id": 29, "code": "N10", "name": "SexyGirl2", "season": 2, "unlock_score": 30, "tier": 3},
	{"npc_id": 30, "char_id": 30, "code": "N11", "name": "Girl03", "season": 2, "unlock_score": 230, "tier": 3},
	{"npc_id": 31, "char_id": 31, "code": "N12", "name": "Girl04", "season": 2, "unlock_score": 730, "tier": 4},
	{"npc_id": 32, "char_id": 32, "code": "N13", "name": "Boy01", "season": 3, "unlock_score": 0, "tier": 3},
	{"npc_id": 33, "char_id": 33, "code": "N14", "name": "Boy02", "season": 3, "unlock_score": 400, "tier": 4},
	{"npc_id": 34, "char_id": 34, "code": "N15", "name": "BadBoy3", "season": 3, "unlock_score": 1000, "tier": 4},
	{"npc_id": 35, "char_id": 35, "code": "N16", "name": "Boy04", "season": 3, "unlock_score": 2000, "tier": 5},
]

var selected_npcs: Array[Dictionary] = []
var seed_value: int = 42


# @orig_method: 0x006BB5ED CAIBattleNpcSelector::CAIBattleNpcSelector
func _init(p_seed: int = 42) -> void:
	seed_value = p_seed
	selected_npcs = []


# @c_ref: ca_part1.c:sub_6BBFF5 (L566052-566062 is dtor ~CAIBattleNpcSelector)
# TODO_VERIFY: exact selection helper (previously mis-anchored to dtor 0x006BBFF5).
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


# Exact ca.exe season/score lineup selection matching CAIBattleUtil::sub_96F4AE.
func select_season_npcs(season: int, score: int = 9999, count: int = 4) -> Array[Dictionary]:
	selected_npcs.clear()
	var lineup: Array[int] = AIBattleUtil.get_season_unlock_lineup(season, score)
	var clamped_count: int = clampi(count, 0, lineup.size())
	for i in range(clamped_count):
		var cid: int = lineup[i]
		for entry: Dictionary in NPC_ROSTER:
			if int(entry["char_id"]) == cid:
				selected_npcs.append(entry.duplicate())
				break
	return selected_npcs

