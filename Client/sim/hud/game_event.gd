# @orig_class: CGameEvent
# @c_ref: ca_part2.c:308735-308824 (code_0597.c: sub_9B9BB2, sub_9B9C06, sub_9B9C4C, sub_9B9C93, sub_9B9C97, sub_9B9CE4, sub_9B9D03, sub_9B9D35)
# @status: verified
class_name GameEvent
extends RefCounted

# Server-scheduled Event Manager base entry (NOT an in-match combat event bus).
# Field layout from sub_9B9C97 (ca_part2.c:308775-308786):
#   +0x00: vftable (CGameEvent::vftable)
#   +0x0C (this[3]): event_type = -1
#   +0x10..0x24 (this+4..9): std::string (cap=15, len=0, "")
#   +0x2C (this[11]): field_0x2C = 0
#   +0x30 (this+12): schedule_info (initialized by sub_9B9BB2, 133 bytes copied by sub_9B9D35)

var event_type: int = -1 # this[3]
var target_name: String = "" # this+4 (std::string)
var field_0x2c: int = 0 # this[11]
var schedule_info: Dictionary = {} # this+12 (sub_9B9BB2 / sub_9B9D35)


# @orig_method: 0x009B9C97 CGameEvent::CGameEvent
# @c_ref: ca_part2.c:308775-308786 (sub_9B9C97), sub_9B9BB2 (308735-308749)
func _init() -> void:
	event_type = -1
	target_name = ""
	field_0x2c = 0
	schedule_info = _make_default_schedule_info()


# @orig_method: 0x009B9C4C CGameEvent::~CGameEvent
# @c_ref: ca_part2.c:308760-308766 (sub_9B9C4C), sub_9B9C06 (308752-308757)
func dispose() -> void:
	schedule_info.clear()
	target_name = ""
	event_type = -1
	field_0x2c = 0


# @orig_method: 0x009B9C93 CGameEvent::GetEventType
# @c_ref: ca_part2.c:308769-308772 (sub_9B9C93)
func get_event_type() -> int:
	return -1


# @orig_method: 0x009B9D03 CGameEvent::GetTargetName
# @c_ref: ca_part2.c:308798-308802 (sub_9B9D03)
func get_target_name() -> String:
	return target_name


# @orig_method: 0x009B9BB2 CGameEventSchedule::CGameEventSchedule
# @c_ref: ca_part2.c:308735-308749 (sub_9B9BB2)
static func _make_default_schedule_info() -> Dictionary:
	return {
		"field_0x00": 0,
		"field_0x04": 0,
		"text_0x08": "", # this+2 (offset +8)
		"rect_0x24": Rect2i(0, 0, 0, 0), # offset +36 (sub_A208E0)
		"rect_0x34": Rect2i(0, 0, 0, 0), # offset +52 (sub_A208E0)
		"text_0x44": "", # this+17 (offset +68)
		"text_0x60": "", # this+24 (offset +96)
		"field_0x7c": 0, # offset +124
		"field_0x80": 0, # offset +128
		"flag_0x84": 0, # offset +132 (byte)
	}


# @orig_method: 0x009B9D35 CGameEventSchedule::CopyFrom
# @c_ref: ca_part2.c:308805-308824 (sub_9B9D35)
func copy_schedule_info(src: Dictionary) -> void:
	schedule_info = {
		"field_0x00": int(src.get("field_0x00", 0)),
		"field_0x04": int(src.get("field_0x04", 0)),
		"text_0x08": str(src.get("text_0x08", "")),
		"rect_0x24": src.get("rect_0x24", Rect2i(0, 0, 0, 0)),
		"rect_0x34": src.get("rect_0x34", Rect2i(0, 0, 0, 0)),
		"text_0x44": str(src.get("text_0x44", "")),
		"text_0x60": str(src.get("text_0x60", "")),
		"field_0x7c": int(src.get("field_0x7c", 0)),
		"field_0x80": int(src.get("field_0x80", 0)),
		"flag_0x84": int(src.get("flag_0x84", 0)) & 0xFF,
	}
