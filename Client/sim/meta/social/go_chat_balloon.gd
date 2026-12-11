# @orig_class: CGOChatBalloon
# @status: done
class_name GOChatBalloon
extends GameObject

var speaker_slot: int = -1
var message_text: String = ""
var remaining_ticks: int = 0


# @orig_method: 0x005AB203 CGOChatBalloon::CGOChatBalloon
func _init() -> void:
	speaker_slot = -1
	message_text = ""
	remaining_ticks = 0
	set_valid(false)


func show_message(slot: int, text: String, x: int, y: int, ttl_ticks: int = 90) -> void:
	speaker_slot = slot
	message_text = text
	remaining_ticks = maxi(ttl_ticks, 1)
	set_pos(x, y - 48)
	set_valid(true)


func step_balloon(follow_x: int = -1, follow_y: int = -1) -> bool:
	if not is_valid:
		return false
	if follow_x >= 0 and follow_y >= 0:
		set_pos(follow_x, follow_y - 48)
	remaining_ticks -= 1
	if remaining_ticks <= 0:
		set_valid(false)
		return false
	return true
