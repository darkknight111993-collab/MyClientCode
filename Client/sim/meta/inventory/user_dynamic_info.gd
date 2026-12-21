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

var lucci: int = 0
var exp: int = 0
var level: int = 1
var grade: int = 0
var honor_or_noble_grade: int = -1
var purchase_rank_or_type: int = -100
var wp: int = 0
var pc_room_active: bool = false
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
