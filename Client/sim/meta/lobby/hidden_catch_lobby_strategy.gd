# @orig_class: CHiddenCatchLobbyStrategy
# @status: done
class_name HiddenCatchLobbyStrategy
extends LobbyStrategy


# @orig_method: 0x004B04EA CHiddenCatchLobbyStrategy::CHiddenCatchLobbyStrategy
func _init() -> void:
	super._init("HiddenCatchLobby", GameplayEnums.EGameMode.MODE_HIDDEN_CATCH)


func make_create_dialog() -> CreateDlgRenew:
	return CreateHiddenCatchDlg.new(false)
