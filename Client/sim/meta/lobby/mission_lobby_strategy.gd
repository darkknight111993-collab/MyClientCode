# @orig_class: CMissionLobbyStrategy
# @status: done
class_name MissionLobbyStrategy
extends LobbyStrategy


# @orig_method: 0x006B7353 CMissionLobbyStrategy::CMissionLobbyStrategy
func _init() -> void:
	super._init("MissionLobby", GameplayEnums.EGameMode.MODE_MONSTER)
