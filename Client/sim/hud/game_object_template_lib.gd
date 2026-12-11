# @orig_class: CGameObjectTemplateLib
# @status: done
class_name GameObjectTemplateLib
extends RefCounted

var templates_by_name: Dictionary = {}
var templates_by_id: Dictionary = {}


# @orig_method: 0x005C8265 CGameObjectTemplateLib::CGameObjectTemplateLib
func _init() -> void:
	templates_by_name = {}
	templates_by_id = {}


# @orig_method: 0x005C83A5 CGameObjectTemplateLib::RegisterTemplate
func register_template(t_name: String, t_id: int, states: Array = []) -> void:
	if t_name.is_empty():
		return
	var entry: Dictionary = {
		"name": t_name,
		"id": t_id,
		"states": states,
	}
	templates_by_name[t_name] = entry
	if t_id >= 0:
		templates_by_id[t_id] = entry


func get_by_name(t_name: String) -> Dictionary:
	return templates_by_name.get(t_name, {})


func get_by_id(t_id: int) -> Dictionary:
	return templates_by_id.get(t_id, {})


func has_template(t_name: String) -> bool:
	return templates_by_name.has(t_name)


func count() -> int:
	return templates_by_name.size()
