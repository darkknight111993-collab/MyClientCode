# @orig_class: CIconMan
# @c_ref: shop_charte_matrix.md, shop_emote_matrix.md (CIconMan, sub_889EEA, off_E48018 @ 0x00E48018)
# @status: done
class_name IconMan
extends RefCounted

# Resolved .rdata table off_E48018 (0x00E48018, const char*[8] for emotion categories 'A'..'H')
const EMOTION_FALLBACK_OFF_E48018: Array[String] = [
	"Shop/EmotSmile",   # 'A'
	"Shop/EmotAngry",   # 'B'
	"Shop/EmotLove",    # 'C'
	"Shop/EmotSad",     # 'D'
	"Shop/EmotGreet",   # 'E'
	"Shop/EmotShy",     # 'F'
	"Shop/EmotDance",   # 'G'
	"Shop/EmotSpecial", # 'H'
]

# Verified item_type -> icon archive/prefix routing
const ITEM_TYPE_EMOTION: int = 3
const ITEM_TYPE_FANFARE: int = 4 # Verified: sub_4FF7A9/sub_7F95F9/sub_840959/sub_802111/sub_91FABF
const ITEM_TYPE_SLOT_DECO: int = -1 # shortcut: slot deco item_type not yet isolated from type 4
const ITEM_TYPE_BOMB_DECO: int = 10
const ITEM_TYPE_CHAR_DECO: int = 12
const ITEM_TYPE_ID_DECO: int = 14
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


# @c_ref: off_E48018 (0x00E48018, shop_emote_matrix.md §3, UNK_05)
static func get_emotion_fallback_icon(category_char: String) -> String:
	if category_char.is_empty():
		return ""
	var code: int = category_char.to_upper().unicode_at(0) - 65 # 'A' = 65
	if code < 0 or code >= EMOTION_FALLBACK_OFF_E48018.size():
		return ""
	return EMOTION_FALLBACK_OFF_E48018[code]


# @c_ref: CIconMan::ResolveIconByItemType (charte/Icon & emote/Icon routing)
func resolve_icon_path(item_type: int, item_code: String) -> String:
	var clean: String = item_code.strip_edges()
	if clean.is_empty():
		return ""
	var raw: String = ""
	match item_type:
		ITEM_TYPE_EMOTION:
			raw = "emote/Icon/Emotion_%sicon" % clean
		ITEM_TYPE_ID_DECO, ITEM_TYPE_FANFARE:
			raw = "emote/Icon/%sicon" % clean
		ITEM_TYPE_BOMB_DECO, ITEM_TYPE_CHAR_DECO, ITEM_TYPE_AVATAR_DECO, ITEM_TYPE_GRADE_DECO, ITEM_TYPE_LADDER_DECO, ITEM_TYPE_SET_ITEM:
			raw = "charte/Icon/%sicon" % clean
		_:
			raw = "fx/Item/%s" % clean
	return fx_image_lib.resolve_path(raw)
