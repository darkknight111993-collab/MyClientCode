# @orig_class: CMapSelectDialog
# @status: done
class_name MapSelectDialog
extends UIDialog

var strategy: MapSelectDialogStrategy = null
var available_maps: Array[String] = []
var selected_map_name: String = "Patrit01"
var random_selected: bool = false


# @orig_method: 0x00647953 CMapSelectDialog::CMapSelectDialog
func _init(p_strategy: MapSelectDialogStrategy = null) -> void:
	super._init()
	strategy = p_strategy if p_strategy != null else MapSelectNormalStrategy.new()
	available_maps = []
	selected_map_name = "Patrit01"
	random_selected = false


func load_catalog(all_maps: Array[String]) -> void:
	available_maps = strategy.filter_maps(all_maps)
	if available_maps.is_empty():
		available_maps = all_maps.duplicate()
	if not available_maps.is_empty() and not available_maps.has(selected_map_name):
		selected_map_name = available_maps[0]


func select_map(map_name: String) -> bool:
	if not available_maps.has(map_name):
		return false
	selected_map_name = map_name
	random_selected = false
	close()
	return true


func select_random(seed_index: int = 0) -> String:
	if available_maps.is_empty():
		return selected_map_name
	random_selected = true
	selected_map_name = available_maps[posmod(seed_index, available_maps.size())]
	close()
	return selected_map_name
