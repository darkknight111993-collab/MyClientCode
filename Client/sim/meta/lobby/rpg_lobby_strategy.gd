# @orig_class: CRPGLobbyStrategy
# @status: done
class_name RPGLobbyStrategy
extends LobbyStrategy


# @orig_method: 0x006B918A CRPGLobbyStrategy::CRPGLobbyStrategy
func _init() -> void:
	super._init("RPGLobby", GameplayEnums.EGameMode.MODE_RPG)


func make_create_dialog() -> CreateDlgRenew:
	return CreateOneGameTypeDialog.new(GameplayEnums.EGameMode.MODE_RPG)
