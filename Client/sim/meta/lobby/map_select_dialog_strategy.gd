# @orig_class: CMapSelectDialogStrategy
# @status: done
class_name MapSelectDialogStrategy
extends RefCounted

var strategy_name: String = "DefaultMapSelect"
var allowed_themes: Array[String] = []
var excluded_themes: Array[String] = []
var target_mode_id: int = -1


# @orig_method: 0x0064B0A3 CMapSelectDialogStrategy::CMapSelectDialogStrategy
func _init(p_name: String = "DefaultMapSelect") -> void:
	strategy_name = p_name
	allowed_themes = []
	excluded_themes = []
	target_mode_id = -1


func filter_maps(all_maps: Array[String]) -> Array[String]:
	if allowed_themes.is_empty() and excluded_themes.is_empty():
		return all_maps.duplicate()
	var out: Array[String] = []
	for m: String in all_maps:
		var low: String = m.to_lower()
		var blocked: bool = false
		for ex: String in excluded_themes:
			if ex.to_lower() in low:
				blocked = true
				break
		if blocked:
			continue
		if allowed_themes.is_empty():
			out.append(m)
			continue
		for theme: String in allowed_themes:
			if theme.to_lower() in low:
				out.append(m)
				break
	return out
