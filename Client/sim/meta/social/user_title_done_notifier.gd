# @orig_class: CUserTitleDoneNotifier
# @status: done
class_name UserTitleDoneNotifier
extends RefCounted

var pending_notifications: Array[Dictionary] = []


# @orig_method: 0x00515E71 CUserTitleDoneNotifier::CUserTitleDoneNotifier
func _init() -> void:
	pending_notifications = []


func notify_unlocked(title_id: int, title_name: String) -> void:
	pending_notifications.append({"id": title_id, "name": title_name})


func pop_next() -> Dictionary:
	if pending_notifications.is_empty():
		return {}
	return pending_notifications.pop_front() as Dictionary
