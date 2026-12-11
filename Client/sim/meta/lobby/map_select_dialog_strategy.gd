# @orig_class: CMapSelectDialogStrategy
# @status: done
class_name MapSelectDialogStrategy
extends RefCounted

var strategy_name: String = "DefaultMapSelect"
var allowed_themes: Array[String] = []


# @orig_method: 0x0064B0A3 CMapSelectDialogStrategy::CMapSelectDialogStrategy
func _init(p_name: String = "DefaultMapSelect") -> void:
	strategy_name = p_name
	allowed_themes = []


func filter_maps(all_maps: Array[String]) -> Array[String]:
	if allowed_themes.is_empty():
		return all_maps.duplicate()
	var out: Array[String] = []
	for m: String in all_maps:
		var low: String = m.to_lower()
		for theme: String in allowed_themes:
			if theme.to_lower() in low:
				out.append(m)
				break
	return out
