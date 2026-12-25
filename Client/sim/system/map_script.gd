# @orig_class: CMapScript
# @c_ref: ca_part1.c:sub_71DD99 (L647495, base ctor: IXMLParser, map_ptr +144, script_type +148, difficulty=1 +152, sub_param=0 +164)
# @c_ref: ca_part1.c:sub_71DE8D (L647539, base dtor -> tears down containers & CEncryptInt members)
# @c_ref: ca_part1.c:sub_71CA34 (L646572, has_trigger_entries: this[10] != this[11])
# @c_ref: ca_part1.c:sub_71CBFC (L646626, set encrypted difficulty at +152) / sub_71CC0B (L646632, set sub_param at +164)
# @c_ref: ca_part1.c:sub_72BD92 (L660699-660832, 9 XML tags -> script type IDs 0..8, case 3 TutorialScript omitted, mode 130 difficulty bind)
# @status: verified
class_name MapScript
extends RefCounted

# @c_ref: ca_part1.c:sub_72BD92 (L660719-660801): exact C++ script type IDs 0..8
const SCRIPT_TYPE_SPRINKLER: int = 0       # <Time> -> sub_7DFB3C
const SCRIPT_TYPE_STAGE_CLEAR: int = 1     # <StageClearScript> -> sub_7DFB75
const SCRIPT_TYPE_RABBIT_CATCH: int = 2    # <RabbitCatchScript> -> sub_7DFBAE
const SCRIPT_TYPE_TUTORIAL: int = 3        # <TutorialScript> -> NO factory case in switch!
const SCRIPT_TYPE_SQUARE: int = 4          # <SquareScript> -> sub_7DFBE7
const SCRIPT_TYPE_LOBBY_SQUARE: int = 5    # <LobbySquareScript> -> sub_7DFC20
const SCRIPT_TYPE_WRIGGLE: int = 6         # <WriggleScript> -> sub_7DFC59
const SCRIPT_TYPE_GENERAL: int = 7         # <GeneralScript> -> sub_7DFC92
const SCRIPT_TYPE_RPG: int = 8             # <RPGScript> -> sub_7DFCCB

# @c_ref: ca_part1.c:sub_71DD99 (L647527-647528), sub_72BD92 (L660809)
const DIFFICULTY_DEFAULT: int = 1
const SUB_PARAM_DEFAULT: int = 0
const SPECIAL_MODE_DYNAMIC_MAP: int = 130

# Preserved game_screen_matrix.md audit constants (used by test_matrix_batches_004_019.gd:322-326)
const TOTAL_DISK_SCRIPT_XML_COUNT: int = 733
const CASE_3_TUTORIAL_DIRECT_GRID_BIND: bool = true
const GENERAL_SCRIPT_MAPS: Array[String] = [
	"BonusBigRPG01", "BonusBigRPG02",
	"BonusBigReward01", "BonusBigReward02",
	"BonusBigReward04", "BonusBigReward05", "BonusBigReward06",
	"BonusBigReward07", "BonusBigReward08", "BonusBigReward09",
]

# @c_ref: ca_part1.c:sub_71DD99 (L647501-647528)
var map_owner: Variant = null             # this[36] (+144)
var script_type_id: int = -1              # this[37] (+148)
var difficulty: int = DIFFICULTY_DEFAULT  # this[38..40] (+152, CEncryptInt init=1)
var sub_param: int = SUB_PARAM_DEFAULT    # this[41..43] (+164, CEncryptInt init=0)
var trigger_entries: Array = []           # this[10..12] (queried by sub_71CA34)

var script_tag: String = ""
var actions: Array[MapAction] = []
var public_values: MapPublicValue = null
var elapsed_ms: int = 0


# @c_ref: ca_part1.c:sub_71DD99 (L647495): initializes containers, map_ptr, script_type_id, difficulty=1, sub_param=0
func _init(p_tag: String = "script", p_map_owner: Variant = null, p_script_type_id: int = -1) -> void:
	script_tag = p_tag
	map_owner = p_map_owner
	script_type_id = p_script_type_id
	difficulty = DIFFICULTY_DEFAULT
	sub_param = SUB_PARAM_DEFAULT
	trigger_entries = []
	actions = []
	public_values = MapPublicValue.new()
	elapsed_ms = 0


# @c_ref: ca_part1.c:sub_71DE8D (L647539) / sub_71E0AF (L647614): base teardown
func dispose() -> void:
	trigger_entries.clear()
	actions.clear()
	map_owner = null
	difficulty = DIFFICULTY_DEFAULT
	sub_param = SUB_PARAM_DEFAULT
	elapsed_ms = 0


# @c_ref: ca_part1.c:sub_71CA34 (L646572): returns this[10] != this[11]
func has_trigger_entries() -> bool:
	return not trigger_entries.is_empty()


# @c_ref: ca_part1.c:sub_71CBFC (L646626): sets encrypted difficulty (this + 38)
func set_difficulty(p_difficulty: int) -> void:
	difficulty = p_difficulty


# @c_ref: ca_part1.c:sub_71CC0B (L646632): sets encrypted sub_param (this + 41)
func set_sub_param(p_sub_param: int) -> void:
	sub_param = p_sub_param


# @c_ref: ca_part1.c:sub_72BD92 (L660719-660763): maps XML root tag -> script type ID (0..8, or -1 if unknown)
static func resolve_script_type_from_xml_tag(xml_tag: String) -> int:
	var tag: String = xml_tag.strip_edges().to_lower()
	match tag:
		"time", "sprinklerscript", "bombsprinkler":
			return SCRIPT_TYPE_SPRINKLER
		"stageclearscript":
			return SCRIPT_TYPE_STAGE_CLEAR
		"rabbitcatchscript":
			return SCRIPT_TYPE_RABBIT_CATCH
		"tutorialscript":
			return SCRIPT_TYPE_TUTORIAL
		"squarescript":
			return SCRIPT_TYPE_SQUARE
		"lobbysquarescript":
			return SCRIPT_TYPE_LOBBY_SQUARE
		"wrigglescript":
			return SCRIPT_TYPE_WRIGGLE
		"generalscript", "snowyfieldscript":
			return SCRIPT_TYPE_GENERAL
		"rpgscript":
			return SCRIPT_TYPE_RPG
		_:
			return -1


# @c_ref: ca_part1.c:sub_72BD92 (L660769-660801): factory switch; case 3 (TutorialScript) intentionally omitted -> null
static func create_from_xml_tag(xml_tag: String) -> MapScript:
	var tag: String = xml_tag.strip_edges().to_lower()
	match tag:
		"tutorialscript":
			return null
		"time", "sprinklerscript", "bombsprinkler":
			return MapScriptSprinkler.new()
		"stageclearscript":
			return MapScriptStageClear.new()
		"rabbitcatchscript":
			return MapScriptRabbitCatch.new()
		"lobbysquarescript":
			return MapScriptLobbySquare.new()
		"wrigglescript":
			return MapScriptWriggle.new()
		"rpgscript":
			return MapScriptRPG.new()
		"snowyfieldscript", "generalscript":
			var g: MapScriptGeneral = MapScriptGeneral.new()
			g.script_tag = tag
			return g
		"squarescript":
			var sq: MapScript = MapScript.new(tag, null, SCRIPT_TYPE_SQUARE)
			return sq
		_:
			return MapScript.new(tag)


func step(delta_ms: int) -> void:
	elapsed_ms += maxi(0, delta_ms)
