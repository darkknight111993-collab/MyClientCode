# @orig_class: CMapScript
# @c_ref: sub_72BD92 (game_screen_matrix.md: 9 CMapScript* classes + XML tag factory including <snowyfieldscript>)
# @status: done
class_name MapScript
extends RefCounted

const UNKNOWN_SCRIPT_SAMPLES_733: String = "game_unknown_10"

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


# @c_ref: sub_72BD92 (XML root/script tag -> CMapScript* subclass factory)
static func create_from_xml_tag(xml_tag: String) -> MapScript:
	match xml_tag.strip_edges().to_lower():
		"sprinklerscript", "bombsprinkler":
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
			g.script_tag = xml_tag.strip_edges().to_lower()
			return g
		_:
			var base: MapScript = MapScript.new(xml_tag.strip_edges().to_lower())
			return base


func step(delta_ms: int) -> void:
	elapsed_ms += maxi(0, delta_ms)
