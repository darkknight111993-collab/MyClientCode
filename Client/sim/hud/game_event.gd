# @orig_class: CGameEvent
# @status: done
class_name GameEvent
extends RefCounted

const EV_NONE: int = 0
const EV_MATCH_START: int = 1
const EV_HURRY_UP: int = 2
const EV_PLAYER_TRAPPED: int = 3
const EV_PLAYER_RESCUED: int = 4
const EV_PLAYER_KILLED: int = 5
const EV_ITEM_PICKUP: int = 6
const EV_BOMB_EXPLODED: int = 7
const EV_MATCH_END: int = 8

var event_type: int = EV_NONE
var actor_slot: int = -1
var target_slot: int = -1
var payload: Dictionary = {}
var tick_index: int = 0


# @orig_method: 0x015B404C CGameEvent::CGameEvent
func _init(p_type: int = EV_NONE, p_actor: int = -1, p_target: int = -1, p_payload: Dictionary = {}, p_tick: int = 0) -> void:
	event_type = p_type
	actor_slot = p_actor
	target_slot = p_target
	payload = p_payload.duplicate()
	tick_index = p_tick


# @orig_method: 0x015B4097 CGameEvent::ToDict
func to_dict() -> Dictionary:
	return {
		"type": event_type,
		"actor_slot": actor_slot,
		"target_slot": target_slot,
		"payload": payload,
		"tick": tick_index,
	}
