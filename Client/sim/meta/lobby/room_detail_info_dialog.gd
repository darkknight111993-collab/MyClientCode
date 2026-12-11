# @orig_class: CRoomDetailInfoDialog
# @status: done
class_name RoomDetailInfoDialog
extends UIDialog

var room_id: int = -1
var room_title: String = ""
var map_name: String = ""
var game_mode: int = GameplayEnums.EGameMode.MODE_NORMAL
var player_names: Array[String] = []


# @orig_method: 0x0061F501 CRoomDetailInfoDialog::CRoomDetailInfoDialog
func _init() -> void:
	super._init()
	room_id = -1
	room_title = ""
	map_name = ""
	game_mode = GameplayEnums.EGameMode.MODE_NORMAL
	player_names = []


func inspect_room(info: Dictionary) -> void:
	room_id = int(info.get("id", -1))
	room_title = str(info.get("title", ""))
	map_name = str(info.get("map_name", "Patrit01"))
	game_mode = int(info.get("game_mode", GameplayEnums.EGameMode.MODE_NORMAL))
	player_names.clear()
	var raw_players: Variant = info.get("player_names", [])
	if raw_players is Array:
		for n in (raw_players as Array):
			player_names.append(str(n))
	create({"modal": true}, true)
