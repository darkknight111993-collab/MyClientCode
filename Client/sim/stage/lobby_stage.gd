# @orig_class: CLobbyStage
# @status: done
class_name LobbyStage
extends ChatStage

var room_list: Array[Dictionary] = []
var selected_room_id: int = -1
var lobby_page_index: int = 0
var filter_waiting_only: bool = false
var lobby_users: Array[Dictionary] = []
var event_widget: RefCounted = null


# @orig_method: 0x006B3EDD CLobbyStage::CLobbyStage
func _init() -> void:
	super._init(StageEnums.EStageId.STAGE_LOBBY)
	room_list = []
	selected_room_id = -1
	lobby_page_index = 0
	filter_waiting_only = false
	lobby_users = []


# @orig_method: 0x006B3B7E CLobbyStage::~CLobbyStage
func on_leave() -> void:
	room_list.clear()
	lobby_users.clear()
	selected_room_id = -1
	super.on_leave()


func upsert_room(room_id: int, title: String, room_state: int = StageEnums.ERoomState.ROOM_WAITING, players: int = 1, max_players: int = 8, priority: bool = false) -> void:
	for room: Dictionary in room_list:
		if int(room.get("id", -1)) == room_id:
			room["title"] = title
			room["state"] = room_state
			room["players"] = players
			room["max_players"] = max_players
			room["priority"] = priority
			return
	room_list.append({
		"id": room_id,
		"title": title,
		"state": room_state,
		"players": players,
		"max_players": max_players,
		"priority": priority,
	})


func remove_room(room_id: int) -> void:
	for i: int in range(room_list.size() - 1, -1, -1):
		if int(room_list[i].get("id", -1)) == room_id:
			room_list.remove_at(i)
	if selected_room_id == room_id:
		selected_room_id = -1


func get_visible_rooms() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for room: Dictionary in room_list:
		if not filter_waiting_only or int(room.get("state", 0)) == StageEnums.ERoomState.ROOM_WAITING:
			out.append(room)
	# [TU DINH NGHIA]: Item/RoomTicket rooms float to the top of the lobby list.
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var pa: bool = bool(a.get("priority", false))
		var pb: bool = bool(b.get("priority", false))
		if pa != pb:
			return pa
		return int(a.get("id", 0)) < int(b.get("id", 0))
	)
	return out
