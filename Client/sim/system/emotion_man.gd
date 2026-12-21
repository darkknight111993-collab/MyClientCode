# @orig_class: CEmotionMan
# @c_ref: shop_myinfo_character_emote_matrix.md (CEmotionMan, sub_970B60, render remap 12->6 & 13->0, EmotionH041)
# @status: done
class_name EmotionMan
extends RefCounted

# Unknown flags / tables preserved explicitly from matrix
const UNKNOWN_HAS_8_SLOTS_FLAG: String = "UNKNOWN_SUB_40176C"
const UNKNOWN_CHAR_EMOTE_FOLDERS_C14_C15: String = "UNKNOWN_EMOTE_C14_C15"

# Verified anomaly on disk: EmotionH041 uses C00..C07_EmotionH041Layer* (no second underscore before Layer)
const EMOTION_H041_ID: int = 41

var emotion_table: Dictionary = {}
var use_eight_slots: bool = true # Controlled by sub_40176C() (Unknown region/feature flag)


# @orig_method: 0x005AB8C0 CEmotionMan::CEmotionMan
func _init() -> void:
	emotion_table = {}


# @orig_method: 0x005AB8EC CEmotionMan::~CEmotionMan
func dispose() -> void:
	emotion_table.clear()


# @c_ref: sub_970B60 (UI ownership & icon remap: all upgraded 10..15 map to base char)
static func remap_char_id_for_ui(char_id: int) -> int:
	return GOAvatar.get_base_char_id(char_id)


# @c_ref: CGOEmotionActor / CEmotionMan render remap (only 12->6 and 13->0)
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
	return 8 if use_eight_slots else 7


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
