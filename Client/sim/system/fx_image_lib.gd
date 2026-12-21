# @orig_class: CFxImageLib
# @c_ref: shop_charte_matrix.md (CFxImageLib, Small_LD, Big_LD, disk typo aliases)
# @status: done
class_name FxImageLib
extends RefCounted

# Canonical ladder badge sprite paths in fx/Ladder/
const PATH_SMALL_LD: String = "fx/Ladder/Small_LD"
const PATH_BIG_LD: String = "fx/Ladder/Big_LD"

# Verified real-disk typo & casing alias map from 9 matrix audits & _report.json.
# Keys are normalized lowercase logical paths; values are verified exact disk casing.
const DISK_TYPO_ALIASES: Dictionary = {
	"fx/item/bomber13": "fx/Item/bomber13",
	"charte/avatardeco/a10_60_0009_0layerstatic": "charte/AvatarDeco/A10_60_0009_0LayerStaitc",
	"charte/chardeco/chardeco_a0052up": "charte/CharDeco/CharDeco_A0052up",
	"charte/icon/chardeco_a0118icon": "charte/Icon/charDeco_A0118icon",
	"fx/monsterseason2/monaction_06_hidden_createobj": "fx/MonsterSeason2/MonAction_06_Hddein_CreateObj",
	"fx/map/forest21": "fx/Map/forest21",
	"fx/map/iamboss07": "fx/Map/iamboss07",
	"fx/map/mine23": "fx/Map/mine23",
	"fx/map/pangland13": "fx/Map/Pangland13",
	"fx/map/pangland14": "fx/Map/Pangland14",
	"fx/map/patrit19": "fx/Map/patrit19",
	"fx/map/xmas15": "fx/Map/xmas15",
	"fx/map/xmas16": "fx/Map/xmas16",
}

var _case_index: Dictionary = {} # lower_path -> exact_path


# @c_ref: CFxImageLib::CFxImageLib
func _init() -> void:
	_case_index = {}
	for k: String in DISK_TYPO_ALIASES.keys():
		_case_index[k] = str(DISK_TYPO_ALIASES[k])


# @c_ref: CFxImageLib::GetLadderIconPath
static func get_ladder_icon_path(is_big: bool) -> String:
	return PATH_BIG_LD if is_big else PATH_SMALL_LD


# @c_ref: CFxImageLib::ResolveAlias
func resolve_path(logical_path: String) -> String:
	var clean: String = logical_path.replace("\\", "/").strip_edges()
	var low: String = clean.to_lower()
	if _case_index.has(low):
		return str(_case_index[low])
	if DISK_TYPO_ALIASES.has(low):
		return str(DISK_TYPO_ALIASES[low])
	return clean


# @c_ref: CFxImageLib::RegisterDiskEntry
func register_disk_entry(exact_path: String) -> void:
	var clean: String = exact_path.replace("\\", "/").strip_edges()
	if not clean.is_empty():
		_case_index[clean.to_lower()] = clean
