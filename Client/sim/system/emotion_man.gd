# @orig_class: CEmotionMan
# @status: done
class_name EmotionMan
extends RefCounted

var emotion_table: Dictionary = {}


# @orig_method: 0x005AB8C0 CEmotionMan::CEmotionMan
func _init() -> void:
	emotion_table = {}


# @orig_method: 0x005AB8EC CEmotionMan::~CEmotionMan
func dispose() -> void:
	emotion_table.clear()


func register_emotion(emotion_id: int, shortcut: String, duration_ms: int = 2000) -> void:
	emotion_table[emotion_id] = {"shortcut": shortcut, "duration_ms": maxi(duration_ms, 0)}


func find_by_shortcut(shortcut: String) -> int:
	for eid: int in emotion_table.keys():
		if String(emotion_table[eid].get("shortcut", "")) == shortcut:
			return eid
	return -1
