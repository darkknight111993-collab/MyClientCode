# @orig_class: CNormalLobbyStrategy
# @status: done
class_name NormalLobbyStrategy
extends LobbyStrategy


# @orig_method: 0x006B8011 CNormalLobbyStrategy::CNormalLobbyStrategy
func _init() -> void:
	super._init("NormalLobby", GameplayEnums.EGameMode.MODE_NORMAL)
