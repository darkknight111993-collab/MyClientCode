# @orig_class: CGameSlotAutoEmotion
# @status: done
class_name GameSlotAutoEmotion
extends RefCounted

const EMO_NONE: int = 0
const EMO_HAPPY: int = 1
const EMO_PANIC: int = 2
const EMO_CRY: int = 3
const EMO_ANGRY: int = 4

var current_emotion: int = EMO_NONE
var remaining_ticks: int = 0


# @orig_method: 0x00651616 CGameSlotAutoEmotion::CGameSlotAutoEmotion
func _init() -> void:
	current_emotion = EMO_NONE
	remaining_ticks = 0


# @orig_method: 0x00651505 CGameSlotAutoEmotion::TriggerEmotion
func trigger_emotion(emotion_id: int, duration_ticks: int = 40) -> void:
	current_emotion = emotion_id
	remaining_ticks = maxi(duration_ticks, 1)


func step_tick() -> void:
	if remaining_ticks > 0:
		remaining_ticks -= 1
		if remaining_ticks == 0:
			current_emotion = EMO_NONE
