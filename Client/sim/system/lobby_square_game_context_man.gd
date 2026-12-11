# @orig_class: CLobbySquareGameContextMan
# @status: done
class_name LobbySquareGameContextMan
extends RefCounted

var active_minigame_id: int = -1
var participant_ids: Array[int] = []
var context_data: Dictionary = {}


# @orig_method: 0x004BEA8C CLobbySquareGameContextMan::CLobbySquareGameContextMan
func _init() -> void:
	active_minigame_id = -1
	participant_ids = []
	context_data = {}


# @orig_method: 0x004BEBA4 CLobbySquareGameContextMan::~CLobbySquareGameContextMan
func dispose() -> void:
	participant_ids.clear()
	context_data.clear()
	active_minigame_id = -1


func join_minigame(game_id: int, user_id: int) -> void:
	active_minigame_id = game_id
	if not participant_ids.has(user_id):
		participant_ids.append(user_id)
