# @orig_class: CUserDynamicInfo
# @c_ref: sub_9B768C, sub_9B9693, sub_9B9726 (character_account_shop_matrix.md §5)
# @status: done
class_name UserDynamicInfo
extends RefCounted

# All 6 client-side privilege_id values resolved from ca_unpacked.exe (character_account_shop_matrix.md §5)
const PRIV_BYPASS_MAP_ENTRY_A: int = 0   # bypass map/mode entry requirements
const PRIV_PC_ROOM_MAP_ICON: int = 9     # uses "Theme/PCmap_Icon" instead of "Theme/AuthorityAbleMapIcon"
const PRIV_BYPASS_MAP_ENTRY_B: int = 10  # bypass map/mode entry requirements
const PRIV_LUXURY_MARID: int = 12        # forces char 4 -> 10 (LuxuryMarid)
const PRIV_LUXURY_KEPHI: int = 13        # forces char 7 -> 11 (LuxuryKephi)
const PRIV_LUXURY_DAO: int = 16          # forces char 0 -> 13 (LuxuryDao)

const MAP_ICON_PC_ROOM: String = "Theme/PCmap_Icon"
const MAP_ICON_AUTHORITY: String = "Theme/AuthorityAbleMapIcon"

const RESOLVED_CLIENT_PRIVILEGE_IDS: Array[int] = [0, 9, 10, 12, 13, 16]
const SLOT_IGNORED_SENTINEL: int = 255

# Server-only extra privilege IDs and server wire framing remain Unknown (no server binary in repo)
const UNKNOWN_SERVER_PRIVILEGE_IDS: String = "unknown_server_only_privilege_ids"

var user_sn: int = 0
var user_id: String = ""
var player_nickname: String = "Player1"
var email_id: String = ""
var birthday: String = ""
var gender: int = 0
var nx_club_id: String = ""
var authen_code: int = 0
var password_change_required_flag: bool = false

var lucci: int = 0
var lucci_limit_multiplier: int = 1
var cash: int = 0
var exp: int = 0
var level: int = 1
var medal_tier: int = 0
var grade: int = 0
var selected_character_id: int = GameplayEnums.ECharacterId.CHAR_C00
var selected_rpg_character_id: int = 0

var pcbang_or_vip_privilege: int = 0
var pcbang_tier: int = 0
var honor_or_noble_grade: int = -1
var honor_or_noble_points: int = 0
var honor_or_noble_sub_flag: int = 0
var purchase_rank_or_type: int = -100
var wp: int = 0
var pc_room_active: bool = false

var restrict_mask: int = 0
var restrict_remain_a: int = 0
var restrict_remain_b: int = 0

var wins: int = 0
var losses: int = 0
var draws: int = 0
var channel72_73_win_count: int = 0
var channel74_win_count: int = 0
var ai_battle_points_4: Array[int] = [0, 0, 0, 0]
var couple_status: int = 0
var valentine_event_stage: int = 0

var inventory_slot_pages: int = 5
var extra_slot_rows: int = 0
var guild_id: int = 0
var guild_member_grade: int = 0
var guild_join_state: int = 0
var equipped_title_id: int = -1
var status_message: String = ""

var session: Dictionary = {}
var privilege_map: Dictionary = {} # privilege_id: int -> bool
# Resolved client structure (sub_9B9693 / sub_9B9726): 2 sub-maps per player slot {0: {}, 1: {}},
# storing {mapped_val: raw_val} whenever mapped_val != 255.
var equipped_or_character_maps: Dictionary = {}
var rpg_characters: Array[Dictionary] = []
var account_flags: Dictionary = {}


# @c_ref: sub_9B9693
func _init() -> void:
	privilege_map = {}
	equipped_or_character_maps = {0: {}, 1: {}}
	rpg_characters = []
	account_flags = {}
	ai_battle_points_4 = [0, 0, 0, 0]
	session = {}


func get_medal_tier() -> int:
	# @c_ref: ca_part2.c:306484 (medal_tier = level / 24)
	medal_tier = int(maxi(level, 0) / 24)
	return medal_tier


# Server-authoritative in original C++ client (EXP table unknown); local offline fallback uses level * 200
func get_required_exp_for_next_level() -> int:
	return maxi(1, level) * 200


func add_exp(amount: int) -> int:
	exp += maxi(amount, 0)
	var levels_gained: int = 0
	while exp >= get_required_exp_for_next_level():
		exp -= get_required_exp_for_next_level()
		level += 1
		levels_gained += 1
	medal_tier = int(level / 24)
	return levels_gained


func record_match_result(result: int) -> void:
	if result == GameplayEnums.EGameResult.RESULT_WIN:
		wins += 1
		channel72_73_win_count += 1
	elif result == GameplayEnums.EGameResult.RESULT_LOSE:
		losses += 1
	else:
		draws += 1


func export_summary() -> Dictionary:
	return {
		"user_sn": user_sn,
		"user_id": user_id,
		"nickname": player_nickname,
		"level": level,
		"medal_tier": get_medal_tier(),
		"exp": exp,
		"wins": wins,
		"losses": losses,
		"draws": draws,
		"title_id": equipped_title_id,
		"lucci": lucci,
	}


func apply_from_account_dict(acc: Dictionary, session_dict: Dictionary = {}) -> void:
	if not session_dict.is_empty():
		session = session_dict.duplicate(true)
	user_sn = int(acc.get("user_sn", 0))
	user_id = str(acc.get("user_id", acc.get("account_id", "")))
	player_nickname = str(acc.get("nickname", user_id if not user_id.is_empty() else "Player1"))
	email_id = str(acc.get("email_id", ""))
	birthday = str(acc.get("birthday", ""))
	gender = int(acc.get("gender", 0))
	nx_club_id = str(acc.get("nx_club_id", ""))
	authen_code = int(acc.get("authen_code", 0))
	password_change_required_flag = bool(acc.get("password_change_required_flag", false))

	var prof: Dictionary = acc.get("profile", {}) as Dictionary
	var stats_d: Dictionary = acc.get("stats", {}) as Dictionary
	var cur_d: Dictionary = acc.get("currency", {}) as Dictionary
	level = maxi(int(acc.get("level", prof.get("level", 1))), 1)
	medal_tier = int(acc.get("medal_tier", int(level / 24)))
	lucci_limit_multiplier = maxi(int(acc.get("lucci_limit_multiplier", 1)), 1)
	lucci = mini(maxi(int(acc.get("lucci", cur_d.get("lucci", 5000))), 0), 3000000 * lucci_limit_multiplier)
	cash = maxi(int(acc.get("cash", cur_d.get("cash", 0))), 0)
	selected_character_id = clampi(int(acc.get("selected_character_id", acc.get("preferred_character_id", 0))), 0, 18)
	selected_rpg_character_id = int(acc.get("selected_rpg_character_id", 0))

	exp = maxi(int(stats_d.get("exp", prof.get("exp", 0))), 0)
	channel72_73_win_count = maxi(int(stats_d.get("channel72_73_win_count", 0)), 0)
	channel74_win_count = maxi(int(stats_d.get("channel74_win_count", 0)), 0)
	var ch_wins: int = channel72_73_win_count + channel74_win_count
	wins = maxi(int(stats_d.get("wins", prof.get("wins", ch_wins))), 0)
	losses = maxi(int(stats_d.get("losses", prof.get("losses", 0))), 0)
	draws = maxi(int(stats_d.get("draws", prof.get("draws", 0))), 0)
	equipped_title_id = int(stats_d.get("equipped_title_id", prof.get("equipped_title_id", -1)))
	status_message = str(stats_d.get("status_message", prof.get("status_message", "")))
	couple_status = int(stats_d.get("couple_status", 0))
	valentine_event_stage = int(stats_d.get("valentine_event_stage", 0))
	ai_battle_points_4 = [0, 0, 0, 0]
	var raw_pts: Variant = stats_d.get("ai_battle_points_4", [])
	if raw_pts is Array:
		for i_pt: int in range(mini(4, (raw_pts as Array).size())):
			ai_battle_points_4[i_pt] = int((raw_pts as Array)[i_pt])

	var priv_d: Dictionary = acc.get("privileges", {}) as Dictionary
	pcbang_or_vip_privilege = int(priv_d.get("pcbang_or_vip_privilege", 0))
	pc_room_active = int(priv_d.get("pcbang_flag", 0)) != 0
	pcbang_tier = int(priv_d.get("pcbang_tier", 0))
	honor_or_noble_grade = int(priv_d.get("honor_or_noble_grade", -1))
	honor_or_noble_points = int(priv_d.get("honor_or_noble_points", 0))
	honor_or_noble_sub_flag = int(priv_d.get("honor_or_noble_sub_flag", 0))
	purchase_rank_or_type = int(priv_d.get("purchase_rank_or_type", -100))

	var rest_d: Dictionary = acc.get("restrictions", {}) as Dictionary
	restrict_mask = int(rest_d.get("restrict_mask", 0))
	restrict_remain_a = int(rest_d.get("restrict_remain_a", 0))
	restrict_remain_b = int(rest_d.get("restrict_remain_b", 0))

	var slots_d: Dictionary = acc.get("slots", {}) as Dictionary
	inventory_slot_pages = maxi(int(slots_d.get("inventory_slot_pages", 5)), 1)
	extra_slot_rows = maxi(int(slots_d.get("extra_slot_rows", 0)), 0)

	var guild_d: Dictionary = acc.get("guild", {}) as Dictionary
	guild_id = int(guild_d.get("guild_id", 0))
	guild_member_grade = int(guild_d.get("guild_member_grade", 0))
	guild_join_state = int(guild_d.get("guild_join_state", 0))

	rpg_characters.clear()
	var raw_rpg: Variant = acc.get("rpg_characters", [])
	if raw_rpg is Array:
		for rc in (raw_rpg as Array):
			if rc is Dictionary:
				rpg_characters.append((rc as Dictionary).duplicate(true))


# @c_ref: sub_9B768C
func has_privilege(privilege_id: int) -> bool:
	return bool(privilege_map.get(privilege_id, false))


func set_privilege(privilege_id: int, enabled: bool) -> void:
	privilege_map[privilege_id] = enabled


# @c_ref: character_account_shop_matrix.md §5 (privilege 0 / 10 bypass map entry requirements)
func can_bypass_map_entry_requirements() -> bool:
	return has_privilege(PRIV_BYPASS_MAP_ENTRY_A) or has_privilege(PRIV_BYPASS_MAP_ENTRY_B)


# @c_ref: character_account_shop_matrix.md §5 (privilege 9 -> Theme/PCmap_Icon)
func get_authority_map_icon_path() -> String:
	if has_privilege(PRIV_PC_ROOM_MAP_ICON):
		return MAP_ICON_PC_ROOM
	return MAP_ICON_AUTHORITY


# @c_ref: sub_9B9693 / sub_9B9726 (insert {mapped_val, raw_val} into player sub-map when mapped_val != 255)
func set_character_map_entry(player_slot: int, mapped_val: int, raw_val: int) -> bool:
	if player_slot < 0 or player_slot > 1 or mapped_val == SLOT_IGNORED_SENTINEL:
		return false
	if not equipped_or_character_maps.has(player_slot):
		equipped_or_character_maps[player_slot] = {}
	var sub_map: Dictionary = equipped_or_character_maps[player_slot] as Dictionary
	sub_map[mapped_val] = raw_val
	return true


func get_character_map_entry(player_slot: int, mapped_val: int, default_val: int = -1) -> int:
	if not equipped_or_character_maps.has(player_slot):
		return default_val
	var sub_map: Dictionary = equipped_or_character_maps[player_slot] as Dictionary
	return int(sub_map.get(mapped_val, default_val))


# @c_ref: sub_9B754B
func add_lucci(delta: int) -> void:
	lucci = maxi(0, lucci + delta)


# @c_ref: sub_9B635E
func set_account_flag(flag_id: int, enabled: bool = true) -> void:
	account_flags[flag_id] = enabled


func get_account_flag(flag_id: int) -> bool:
	return bool(account_flags.get(flag_id, false))


# @c_ref: sub_9B626B
func meets_honor_grade(required_grade: int) -> bool:
	if required_grade == -1:
		return true
	return honor_or_noble_grade == required_grade


# @c_ref: ca_part2.c:83663-83740
func meets_purchase_rank(req_rank: int) -> bool:
	if req_rank == -100:
		return purchase_rank_or_type < 0
	return purchase_rank_or_type == req_rank
