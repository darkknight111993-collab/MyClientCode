# @orig_class: CSquareMsgCache
# @status: done
class_name SquareMsgCache
extends RefCounted

var max_messages: int = 60
var messages: Array[Dictionary] = []


# @orig_method: 0x008670B4 CSquareMsgCache::CSquareMsgCache
func _init(p_max: int = 60) -> void:
	max_messages = maxi(p_max, 5)
	messages = []


func push_message(sender: String, body: String, tick_idx: int = 0) -> void:
	messages.append({"sender": sender, "body": body, "tick": tick_idx})
	while messages.size() > max_messages:
		messages.pop_front()


func clear() -> void:
	messages.clear()
