# @orig_class: CLobbyRoomUIWnd
# @status: done
class_name LobbyRoomUIWnd
extends UIDialog

var displayed_rooms: Array[Dictionary] = []
var page_index: int = 0
var rooms_per_page: int = 8
var selected_room_id: int = -1


# @orig_method: 0x004D1618 CLobbyRoomUIWnd::CLobbyRoomUIWnd
func _init() -> void:
	super._init()
	displayed_rooms = []
	page_index = 0
	rooms_per_page = 8
	selected_room_id = -1


func refresh_page(all_rooms: Array[Dictionary], p_page: int = 0) -> void:
	var max_page: int = maxi(int((all_rooms.size() - 1) / rooms_per_page), 0) if not all_rooms.is_empty() else 0
	page_index = clampi(p_page, 0, max_page)
	displayed_rooms.clear()
	var start: int = page_index * rooms_per_page
	var end_idx: int = mini(start + rooms_per_page, all_rooms.size())
	for i in range(start, end_idx):
		displayed_rooms.append(all_rooms[i])


func select_room_at(local_idx: int) -> int:
	if local_idx < 0 or local_idx >= displayed_rooms.size():
		return -1
	selected_room_id = int(displayed_rooms[local_idx].get("id", -1))
	return selected_room_id
