# @orig_class: CCharacterNameMan
# @c_ref: sub_652B84, sub_652CD6, sub_652D7E, sub_65286E, sub_6528F6 (ca_part1.c:482940-483889)
# @status: done
class_name CharacterNameMan
extends RefCounted

# Direct port of CCharacterNameMan (dword_E608AC, sub_652D7E).
# Verified against ca_part1.c:483431-483889, GameplayEnums.ECharacterId, and assets_compact.txt.
# IDs 0 ("Dao"), 2 ("Mos"), 6 ("Uni") correspond to 4-byte NUL-terminated .rdata strings
# misclassified as off_C48FFC/off_C48FF0/off_C3E6C4 by IDA (cross-verified by CHAR_C00/C03/C02
# and LuxuryDao=13, SuperUni=12). AI NPC keys (20..39, aAibattlenpcnam.._18) are NOT in
# fx/Etc/FxLang/data.json; C resolves them via sub_98DB56 -> CSysStr (CSysStr.ssd, synced
# by server packet type 2 in sub_8E2DEC ca_part2.c:130256-130260) and remain UNKNOWN_VALUE.

const NOT_FOUND_SENTINEL: String = "NotFound"
const UNKNOWN_VALUE: String = "unknown"

# @c_ref: sub_652D7E (this + 3, ca_part1.c:483431-483502)
const DEFAULT_NAMES_BY_ID: Dictionary = {
	0: "Dao",            # off_C48FFC ("Dao\0", CHAR_C00)
	1: "Dizini",         # aDizini
	2: "Mos",            # off_C48FF0 ("Mos\0", CHAR_C03)
	3: "Ethi",           # aEthi
	4: "Marid",          # aMarid
	5: "Bazzi",          # aBazzi
	6: "Uni",            # off_C3E6C4 ("Uni\0", CHAR_C02)
	7: "Kephi",          # aKephi
	8: "Sue",            # aSue
	9: "Hoou",           # aHoou
	10: "LuxuryMarid",   # aLuxurymarid
	11: "LuxuryKephi",   # aLuxurykephi
	12: "SuperUni",      # aSuperuni
	13: "LuxuryDao",     # aLuxurydao
	14: "SuperBazzi",    # aSuperbazzi
	15: "SuperSue",      # aSupersue
	16: "Lodumani",      # aLodumani
	17: "Santa",         # aSanta
}

# @c_ref: sub_65286E (this + 7, ca_part1.c:483503-483578) — verified in assets_compact.txt (fx/Etc/SelChara*)
const ETC_SEL_CHARA_SPRITES: Dictionary = {
	0: "Etc/SelChara00",
	1: "Etc/SelChara01",
	2: "Etc/SelChara02",
	3: "Etc/SelChara03",
	4: "Etc/SelChara04",
	5: "Etc/SelChara05",
	6: "Etc/SelChara06",
	7: "Etc/SelChara07",
	8: "Etc/SelChara14",
	9: "Etc/SelChara15",
	10: "Etc/SelChara10",
	11: "Etc/SelChara11",
	12: "Etc/SelChara06",
	13: "Etc/SelChara13",
	14: "Etc/SelChara05",
	15: "Etc/SelChara14",
	16: NOT_FOUND_SENTINEL,
	17: NOT_FOUND_SENTINEL,
	99: "Etc/SelChara99",
}

# @c_ref: sub_6528F6 (this + 11, ca_part1.c:483579-483654) — verified in assets_compact.txt (fx/Shop/S_SelChara*)
const SHOP_SEL_CHARA_SPRITES: Dictionary = {
	0: "Shop/S_SelChara00",
	1: "Shop/S_SelChara01",
	2: "Shop/S_SelChara02",
	3: "Shop/S_SelChara03",
	4: "Shop/S_SelChara04",
	5: "Shop/S_SelChara05",
	6: "Shop/S_SelChara06",
	7: "Shop/S_SelChara07",
	8: "Shop/S_SelChara14",
	9: "Shop/S_SelChara15",
	10: "Shop/S_SelChara10",
	11: "Shop/S_SelChara11",
	12: "Shop/S_SelChara06",
	13: "Shop/S_SelChara13",
	14: "Shop/S_SelChara05",
	15: "Shop/S_SelChara14",
	16: NOT_FOUND_SENTINEL,
	17: NOT_FOUND_SENTINEL,
	99: "Shop/S_SelChara99",
}

# @c_ref: sub_652D7E (this + 15, ca_part1.c:483655-483726) — verified in assets_compact.txt (fx/Shop/S_Chara*)
const SHOP_CHARA_SPRITES: Dictionary = {
	0: "Shop/S_Chara00",
	1: "Shop/S_Chara01",
	2: "Shop/S_Chara03",
	3: "Shop/S_Chara05",
	4: "Shop/S_Chara04",
	5: "Shop/S_Chara06",
	6: "Shop/S_Chara02",
	7: "Shop/S_Chara07",
	8: "Shop/S_Chara14",
	9: "Shop/S_Chara15",
	10: "Shop/S_Chara10",
	11: "Shop/S_Chara11",
	12: "Shop/S_Chara02",
	13: "Shop/S_Chara13",
	14: "Shop/S_Chara06",
	15: "Shop/S_Chara14",
	16: NOT_FOUND_SENTINEL,
	17: NOT_FOUND_SENTINEL,
}

# @c_ref: sub_652D7E (this + 23, ca_part1.c:483807-483889) — verified in assets_compact.txt (fx/Etc/ChaInfo_*)
const CHA_INFO_SPRITES: Dictionary = {
	0: "Etc/ChaInfo_Char00",
	1: "Etc/ChaInfo_Char01",
	2: "Etc/ChaInfo_Char02",
	3: "Etc/ChaInfo_Char03",
	4: "Etc/ChaInfo_Char04",
	5: "Etc/ChaInfo_Char05",
	6: "Etc/ChaInfo_Char06",
	7: "Etc/ChaInfo_Char07",
	8: "Etc/ChaInfo_Char08",
	9: "Etc/ChaInfo_Char09",
	10: "Etc/ChaInfo_Char10",
	11: "Etc/ChaInfo_Char11",
	12: "Etc/ChaInfo_Char06",
	13: "Etc/ChaInfo_Char13",
	14: "Etc/ChaInfo_Char05",
	15: "Etc/ChaInfo_Char08",
	16: "Etc/ChaInfo_Random",
	17: "Etc/ChaInfo_Random",
	19: "Etc/ChaInfo_Random",
	99: "Etc/ChaInfo_Random",
}

var names_by_id: Dictionary = {}
var etc_sel_chara_by_id: Dictionary = {}
var shop_sel_chara_by_id: Dictionary = {}
var shop_chara_by_id: Dictionary = {}
var ai_npc_names_by_id: Dictionary = {}
var chainfo_by_id: Dictionary = {}


# @orig_method: 0x00652B84 CCharacterNameMan::CCharacterNameMan
func _init() -> void:
	init_default_tables()


# @c_ref: sub_652D7E (ca_part1.c:483184-483889)
func init_default_tables() -> void:
	names_by_id = DEFAULT_NAMES_BY_ID.duplicate()
	etc_sel_chara_by_id = ETC_SEL_CHARA_SPRITES.duplicate()
	shop_sel_chara_by_id = SHOP_SEL_CHARA_SPRITES.duplicate()
	shop_chara_by_id = SHOP_CHARA_SPRITES.duplicate()
	chainfo_by_id = CHA_INFO_SPRITES.duplicate()
	ai_npc_names_by_id = {}
	for npc_id: int in range(20, 40):
		# aAibattlenpcnam..aAibattlenpcnam_18 string table values are not inline in ca_part1.c
		ai_npc_names_by_id[npc_id] = UNKNOWN_VALUE


# @orig_method: 0x00652CD6 CCharacterNameMan::~CCharacterNameMan
func dispose() -> void:
	names_by_id.clear()
	etc_sel_chara_by_id.clear()
	shop_sel_chara_by_id.clear()
	shop_chara_by_id.clear()
	ai_npc_names_by_id.clear()
	chainfo_by_id.clear()


func set_character_name(char_id: int, char_name: String) -> void:
	names_by_id[char_id] = char_name


func get_character_name(char_id: int = GameplayEnums.ECharacterId.CHAR_C00) -> String:
	return String(names_by_id.get(char_id, ""))


# @c_ref: sub_65286E (ca_part1.c:482940-482949)
func get_etc_sel_chara_sprite(char_id: int) -> String:
	return String(etc_sel_chara_by_id.get(char_id, ""))


# @c_ref: sub_6528F6 (ca_part1.c:482966-482975)
func get_shop_sel_chara_sprite(char_id: int) -> String:
	return String(shop_sel_chara_by_id.get(char_id, ""))


func get_shop_chara_sprite(char_id: int) -> String:
	return String(shop_chara_by_id.get(char_id, ""))


func get_chainfo_sprite(char_id: int) -> String:
	return String(chainfo_by_id.get(char_id, ""))


func get_ai_npc_name(npc_id: int) -> String:
	return String(ai_npc_names_by_id.get(npc_id, ""))

