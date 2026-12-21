# @orig_class: CIconMan
# @c_ref: shop_charte_matrix.md, shop_emote_matrix.md (CIconMan, sub_889EEA, item_type 3,4,10,12,14,18,19,27,28,29)
# @status: done
class_name IconMan
extends RefCounted

# Unknown fallback icon table preserved explicitly
const UNKNOWN_FALLBACK_OFF_E48018: String = "UNKNOWN_RDATA_OFF_E48018"

# Verified item_type -> icon archive/prefix routing
const ITEM_TYPE_EMOTION: int = 3
const ITEM_TYPE_SLOT_DECO: int = 4
const ITEM_TYPE_BOMB_DECO: int = 10
const ITEM_TYPE_CHAR_DECO: int = 12
const ITEM_TYPE_ID_DECO: int = 14
const ITEM_TYPE_FANFARE: int = 18
const ITEM_TYPE_AVATAR_DECO: int = 19
const ITEM_TYPE_GRADE_DECO: int = 27
const ITEM_TYPE_LADDER_DECO: int = 28
const ITEM_TYPE_SET_ITEM: int = 29

var icon_paths: Dictionary = {}
var fx_image_lib: FxImageLib = null


# @orig_method: 0x00889EEA CIconMan::CIconMan
func _init() -> void:
	icon_paths = {}
	fx_image_lib = FxImageLib.new()


# @orig_method: 0x00889F16 CIconMan::~CIconMan
func dispose() -> void:
	icon_paths.clear()


func register_icon(icon_id: int, asset_path: String) -> void:
	icon_paths[icon_id] = fx_image_lib.resolve_path(asset_path)


func get_icon_path(icon_id: int) -> String:
	return String(icon_paths.get(icon_id, ""))


# @c_ref: CIconMan::ResolveIconByItemType (charte/Icon & emote/Icon routing)
func resolve_icon_path(item_type: int, item_code: String) -> String:
	var clean: String = item_code.strip_edges()
	if clean.is_empty():
		return ""
	var raw: String = ""
	match item_type:
		ITEM_TYPE_EMOTION:
			raw = "emote/Icon/Emotion_%sicon" % clean
		ITEM_TYPE_SLOT_DECO:
			raw = "emote/Icon/%sicon" % clean
		ITEM_TYPE_ID_DECO:
			raw = "emote/Icon/%sicon" % clean
		ITEM_TYPE_FANFARE:
			raw = "emote/Icon/%sicon" % clean
		ITEM_TYPE_BOMB_DECO, ITEM_TYPE_CHAR_DECO, ITEM_TYPE_AVATAR_DECO, ITEM_TYPE_GRADE_DECO, ITEM_TYPE_LADDER_DECO, ITEM_TYPE_SET_ITEM:
			raw = "charte/Icon/%sicon" % clean
		_:
			raw = "fx/Item/%s" % clean
	return fx_image_lib.resolve_path(raw)
