# @orig_class: CMapSelectDialog
# @c_ref: myinfo_dialog_matrix.md §2.4 (sub_648692, sub_648F3F)
# @status: done
class_name MapSelectDialog
extends UIDialog

const BTN_ID_CLEAR_MAP: int = 1202
const SPRITE_MR_STAGE: String = "MyInfo/MR_Stage"
const SPRITE_BT_CLEAR_MAP: String = "MyInfo/MP_DigRANKBt_ClearMap"

var strategy: MapSelectDialogStrategy = null
var mode_id: int = GameplayEnums.EGameMode.MODE_NORMAL
var full_catalog_maps: Array[String] = []
var available_maps: Array[String] = []
var selected_map_name: String = "Patrit01"
var random_selected: bool = false


# @orig_method: 0x00647953 CMapSelectDialog::CMapSelectDialog
func _init(p_strategy: MapSelectDialogStrategy = null) -> void:
	super._init()
	strategy = p_strategy if p_strategy != null else MapSelectNormalStrategy.new()
	mode_id = GameplayEnums.EGameMode.MODE_NORMAL
	full_catalog_maps = []
	available_maps = []
	selected_map_name = "Patrit01"
	random_selected = false


func load_catalog(all_maps: Array[String]) -> void:
	full_catalog_maps = all_maps.duplicate()
	available_maps = strategy.filter_maps(all_maps) if strategy != null else all_maps.duplicate()
	if available_maps.is_empty():
		available_maps = all_maps.duplicate()
	if not available_maps.is_empty() and not available_maps.has(selected_map_name):
		selected_map_name = available_maps[0]


func load_filtered_catalog(mode_maps: Array[String], all_maps: Array[String] = [], p_mode_id: int = -1) -> void:
	if p_mode_id >= 0:
		mode_id = p_mode_id
	if not all_maps.is_empty():
		full_catalog_maps = all_maps.duplicate()
	available_maps = mode_maps.duplicate() if not mode_maps.is_empty() else full_catalog_maps.duplicate()
	if not available_maps.is_empty() and not available_maps.has(selected_map_name) and not full_catalog_maps.has(selected_map_name):
		selected_map_name = available_maps[0]


func select_map(map_name: String) -> bool:
	if not available_maps.has(map_name) and not full_catalog_maps.has(map_name):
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
