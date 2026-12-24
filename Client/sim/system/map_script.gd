# @orig_class: CMapScript
# @c_ref: sub_72BD92 (game_screen_matrix.md game_unknown_02, game_unknown_10: 733/733 script.xml distribution, TutorialScript direct grid bind)
# @status: done
class_name MapScript
extends RefCounted

# Resolved game_unknown_02 & game_unknown_10:
# - All 733/733 disk script.xml files audited.
# - Case 3 (<TutorialScript>) has NO MapScript factory subclass; CTutorialComponent binds CGridMan directly.
# - <GeneralScript> is used by BonusBigRPG01..02 and BonusBigReward01..02, 04..09.
const TOTAL_DISK_SCRIPT_XML_COUNT: int = 733
const CASE_3_TUTORIAL_DIRECT_GRID_BIND: bool = true
const GENERAL_SCRIPT_MAPS: Array[String] = [
	"BonusBigRPG01", "BonusBigRPG02",
	"BonusBigReward01", "BonusBigReward02",
	"BonusBigReward04", "BonusBigReward05", "BonusBigReward06",
	"BonusBigReward07", "BonusBigReward08", "BonusBigReward09",
]

var script_tag: String = ""
var actions: Array[MapAction] = []
var public_values: MapPublicValue = null
var elapsed_ms: int = 0


# @c_ref: CMapScript::CMapScript
func _init(p_tag: String = "script") -> void:
	script_tag = p_tag
	actions = []
	public_values = MapPublicValue.new()
	elapsed_ms = 0


# @c_ref: sub_72BD92 (XML root/script tag -> CMapScript* subclass factory; returns null for <TutorialScript> per C++ case 3)
static func create_from_xml_tag(xml_tag: String) -> MapScript:
	var tag: String = xml_tag.strip_edges().to_lower()
	match tag:
		"tutorialscript":
			# Case 3 has no factory in sub_72BD92; CTutorialComponent binds CGridMan directly.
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
		_:
			var base: MapScript = MapScript.new(tag)
			return base


func step(delta_ms: int) -> void:
	elapsed_ms += maxi(0, delta_ms)
