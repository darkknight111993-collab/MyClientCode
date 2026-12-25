# @orig_class: CGameSlotAutoEmotion
# @c_ref: ca_part1.c:482001-482047 (code_0234.c: sub_651505 ctor, sub_651616 dtor)
# @status: partial
class_name GameSlotAutoEmotion
extends GameSlot

const EMO_NONE: int = 0
const EMO_HAPPY: int = 1
const EMO_PANIC: int = 2
const EMO_CRY: int = 3
const EMO_ANGRY: int = 4

# Local-server / HUD auto-emotion helper state.
# TODO_VERIFY: sub_651505 initializes 3 emote lists (this+1050/1056/1060) and picks random emote via dword_E60844/dword_C4890C.
var current_emotion: int = EMO_NONE
var remaining_ticks: int = 0
var c_field_1064: int = 0 # this[1064] = sub_8F2ADB(dword_E6092C)
var c_field_1065: int = 0 # this[1065] = 0
var c_field_1067: int = 0 # this[1067] = 0


# @orig_method: 0x00651505 CGameSlotAutoEmotion::CGameSlotAutoEmotion
# @c_ref: ca_part1.c:482001-482037 (sub_651505)
func _init() -> void:
	super._init(-1, false)
	current_emotion = EMO_NONE
	remaining_ticks = 0
	c_field_1064 = 0
	c_field_1065 = 0
	c_field_1067 = 0


# @orig_method: 0x00651616 CGameSlotAutoEmotion::~CGameSlotAutoEmotion
# @c_ref: ca_part1.c:482040-482047 (sub_651616)
func dispose() -> void:
	current_emotion = EMO_NONE
	remaining_ticks = 0
	super.dispose()


# TODO_VERIFY: local HUD helper (not CGameSlotAutoEmotion ctor 0x00651505).
func trigger_emotion(emotion_id: int, duration_ticks: int = 40) -> void:
	current_emotion = emotion_id
	remaining_ticks = maxi(duration_ticks, 1)


func step_tick() -> void:
	if remaining_ticks > 0:
		remaining_ticks -= 1
		if remaining_ticks == 0:
			current_emotion = EMO_NONE
