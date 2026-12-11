# @orig_class: CWinningLobbyStrategy
# @status: done
class_name WinningLobbyStrategy
extends LobbyStrategy


# @orig_method: 0x0051748D CWinningLobbyStrategy::CWinningLobbyStrategy
func _init() -> void:
	super._init("WinningLobby", GameplayEnums.EGameMode.MODE_CONFUSED_FIGHT)
