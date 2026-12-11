# @orig_class: CGuildMessageManager
# @status: done
class_name GuildMessageManager
extends RefCounted

var max_messages: int = 100
var messages: Array[Dictionary] = []
var notice_text: String = ""


# @orig_method: 0x00453718 CGuildMessageManager::CGuildMessageManager
func _init(p_max: int = 100) -> void:
	max_messages = maxi(p_max, 10)
	messages = []
	notice_text = ""


# @orig_method: 0x0045385F CGuildMessageManager::PushMessage
func push_message(sender: String, body: String, tick_idx: int = 0) -> void:
	messages.append({"sender": sender, "body": body, "tick": tick_idx})
	while messages.size() > max_messages:
		messages.pop_front()


func set_notice(text: String) -> void:
	notice_text = text.strip_edges()
