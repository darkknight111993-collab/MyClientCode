# @orig_class: CExchangeLobbyStrategy
# @status: done
class_name ExchangeLobbyStrategy
extends LobbyStrategy


# @orig_method: 0x006B602C CExchangeLobbyStrategy::CExchangeLobbyStrategy
func _init() -> void:
	super._init("ExchangeLobby", GameplayEnums.EGameMode.MODE_SQUARE)
	allow_quick_join = false
