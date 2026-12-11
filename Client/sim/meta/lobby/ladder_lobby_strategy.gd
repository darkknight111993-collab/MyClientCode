# @orig_class: CLadderLobbyStrategy
# @status: done
class_name LadderLobbyStrategy
extends LobbyStrategy


# @orig_method: 0x006B67CD CLadderLobbyStrategy::CLadderLobbyStrategy
func _init() -> void:
	super._init("LadderLobby", GameplayEnums.EGameMode.MODE_LADDER)


func make_create_dialog() -> CreateDlgRenew:
	return CreateLadderDlg.new(2)
