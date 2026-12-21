# @orig_class: CEmotionMan
# @c_ref: shop_myinfo_character_emote_matrix.md (UNK_03 sub_40176C==0 -> 8 slots; UNK_06 Super Bazzi/Sue item_info+60 = base_char_id)
# @status: done
class_name EmotionMan
extends RefCounted

# Resolved UNK_03: sub_40176C() is compile-time `return 0;` in VN binary -> ALWAYS 8 hotkey slots (0..7)
const SUB_40176C_VN_VALUE: int = 0
const VN_HOTKEY_SLOT_COUNT: int = 8

# Resolved UNK_06: Emotion items for Super Bazzi (14) / Super Sue (15) store item_info+60 = base_char_id
# (5 -> C06, 8 -> C08) and pass item_info+60 directly to CGOEmotionActor::sub_5AC3C8 (disk has C00..C11 only).
const EMOTE_DISK_MAX_CHAR_CODE: int = 11

# Verified anomaly on disk: EmotionH041 uses C00..C07_EmotionH041Layer* (no second underscore before Layer)
const EMOTION_H041_ID: int = 41

var emotion_table: Dictionary = {}
var use_eight_slots: bool = true # Always true in VN (sub_40176C() == 0)


# @orig_method: 0x005AB8C0 CEmotionMan::CEmotionMan
func _init() -> void:
	emotion_table = {}
	use_eight_slots = (SUB_40176C_VN_VALUE == 0)


# @orig_method: 0x005AB8EC CEmotionMan::~CEmotionMan
func dispose() -> void:
	emotion_table.clear()


# @c_ref: sub_970B60 (UI ownership & icon remap: all upgraded 10..15 map to base char)
static func remap_char_id_for_ui(char_id: int) -> int:
	return GOAvatar.get_base_char_id(char_id)


# @c_ref: CGOEmotionActor::sub_5AC3C8 (UNK_06: Super Bazzi 14 & Super Sue 15 items store base_char_id at item_info+60)
static func resolve_emotion_item_char_id(item_char_id: int) -> int:
	match item_char_id:
		12:
			return 6 # Super Uni -> Uni
		13:
			return 0 # Luxury Dao -> Dao
		14:
			return 5 # Super Bazzi item_info+60 -> Bazzi (BomberAttr[5] = C06)
		15:
			return 8 # Super Sue item_info+60 -> Sue (BomberAttr[8] = C08)
		_:
			return item_char_id


# @c_ref: CGOEmotionActor / CEmotionMan render remap (only 12->6 and 13->0 on raw char_id)
static func remap_char_id_for_render(char_id: int) -> int:
	match char_id:
		12:
			return 6 # Super Uni -> Uni
		13:
			return 0 # Luxury Dao -> Dao
		_:
			return char_id


# @c_ref: CEmotionMan::FormatEmotionSpritePath (EmoTEObjectTable + EmotionH041 anomaly)
static func format_emotion_sprite_base(char_id: int, emotion_num: int, for_ui: bool = false) -> String:
	var mapped_id: int = remap_char_id_for_ui(char_id) if for_ui else remap_char_id_for_render(char_id)
	var char_code: String = "C%02d" % clampi(mapped_id, 0, 99)
	return "Character/%s_EmotionH%03d" % [char_code, maxi(0, emotion_num)]


# @c_ref: CEmotionMan::FormatEmotionLayerPaths (handles C00..C07_EmotionH041Layer* anomaly)
static func format_emotion_layer_paths(char_id: int, emotion_num: int, for_ui: bool = false) -> Dictionary:
	var base: String = format_emotion_sprite_base(char_id, emotion_num, for_ui)
	# Both normal and H041 resolve LayerStatic / LayerAdjust directly on base;
	# mark anomaly explicitly so callers never insert an extra underscore for H041.
	return {
		"base": base,
		"static": "%sLayerStatic" % base,
		"adjust": "%sLayerAdjust" % base,
		"is_h041_anomaly": emotion_num == EMOTION_H041_ID,
	}


# @c_ref: CEmotionMan::FormatEmotionSoundPath (fx/Wave/Emotion*)
static func format_emotion_sound_path(emotion_num: int) -> String:
	return "fx/Wave/Emotion%03d" % maxi(0, emotion_num)


func get_slot_count() -> int:
	return VN_HOTKEY_SLOT_COUNT if use_eight_slots else 7


func register_emotion(emotion_id: int, shortcut: String, duration_ms: int = 2000, sound_path: String = "") -> void:
	emotion_table[emotion_id] = {
		"shortcut": shortcut,
		"duration_ms": maxi(duration_ms, 0),
		"sound_path": sound_path if not sound_path.is_empty() else format_emotion_sound_path(emotion_id),
	}


func find_by_shortcut(shortcut: String) -> int:
	for eid: int in emotion_table.keys():
		if String(emotion_table[eid].get("shortcut", "")) == shortcut:
			return eid
	return -1
