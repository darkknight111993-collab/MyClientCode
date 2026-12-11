# @orig_class: CLobbyStrategy
# @status: done
class_name LobbyStrategy
extends RefCounted

var strategy_name: String = "BaseLobby"
var default_game_mode: int = GameplayEnums.EGameMode.MODE_NORMAL
var allow_room_create: bool = true
var allow_quick_join: bool = true


# @orig_method: 0x006B6FC1 CLobbyStrategy::CLobbyStrategy
func _init(p_name: String = "BaseLobby", p_mode: int = GameplayEnums.EGameMode.MODE_NORMAL) -> void:
	strategy_name = p_name
	default_game_mode = p_mode
	allow_room_create = true
	allow_quick_join = true


func filter_rooms(rooms: Array[Dictionary]) -> Array[Dictionary]:
	return rooms.duplicate(true)


func make_create_dialog() -> CreateDlgRenew:
	var dlg: CreateDlgRenew = CreateDlgRenew.new()
	dlg.game_mode = default_game_mode
	return dlg
