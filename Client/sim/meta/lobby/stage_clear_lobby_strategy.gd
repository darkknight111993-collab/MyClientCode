# @orig_class: CStageClearLobbyStrategy
# @status: done
class_name StageClearLobbyStrategy
extends LobbyStrategy


# @orig_method: 0x006B9A5B CStageClearLobbyStrategy::CStageClearLobbyStrategy
func _init() -> void:
	super._init("StageClearLobby", GameplayEnums.EGameMode.MODE_MONSTER_SEASON2)
