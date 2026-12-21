# @orig_class: CUserDynamicInfo
# @c_ref: sub_9B768C, sub_9B9693, sub_9B9726
# @status: done
class_name UserDynamicInfo
extends RefCounted

# Confirmed privilege_id mappings from C++ sub_8B4637 (ca_part2.c:88896-88950)
const PRIV_LUXURY_MARID: int = 12 # forces char 4 -> 10
const PRIV_LUXURY_KEPHI: int = 13 # forces char 7 -> 11
const PRIV_LUXURY_DAO: int = 16   # forces char 0 -> 13

# Unknown: full server privilege_id catalog beyond confirmed {0, 9, 10, 12, 13, 16}
const UNKNOWN_PRIVILEGE_CATALOG: String = "unknown_privilege_id_table"

var lucci: int = 0
var exp: int = 0
var level: int = 1
var grade: int = 0
var honor_or_noble_grade: int = -1
var purchase_rank_or_type: int = -100
var wp: int = 0
var pc_room_active: bool = false
var privilege_map: Dictionary = {} # privilege_id: int -> bool
var equipped_or_character_maps: Dictionary = {} # Unknown wire layout (account_unknowns.jsonl)
var rpg_characters: Array[Dictionary] = []
var account_flags: Dictionary = {}


# @c_ref: sub_9B9693
func _init() -> void:
	privilege_map = {}
	equipped_or_character_maps = {}
	rpg_characters = []
	account_flags = {}


# @c_ref: sub_9B768C
func has_privilege(privilege_id: int) -> bool:
	return bool(privilege_map.get(privilege_id, false))


func set_privilege(privilege_id: int, enabled: bool) -> void:
	privilege_map[privilege_id] = enabled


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
