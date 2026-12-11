# @orig_class: CEventManager
# @status: done
class_name EventManager
extends RefCounted

var active_events: Dictionary = {} # event_id -> Dictionary


# @orig_method: 0x009852D3 CEventManager::CEventManager
func _init() -> void:
	active_events = {}


# @orig_method: 0x0157F7F7 CEventManager::RegisterEvent
func register_event(event_id: int, title: String, bonus_lucci_mult: float = 1.0, active: bool = true) -> void:
	active_events[event_id] = {
		"id": event_id,
		"title": title,
		"lucci_mult": maxf(bonus_lucci_mult, 1.0),
		"active": active,
	}


func get_total_lucci_multiplier() -> float:
	var mult: float = 1.0
	for ev_val in active_events.values():
		var ev: Dictionary = ev_val as Dictionary
		if bool(ev.get("active", false)):
			mult *= float(ev.get("lucci_mult", 1.0))
	return mult
