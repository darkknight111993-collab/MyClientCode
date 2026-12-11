# @orig_class: CSpecialTournamentLobbyStrategy
# @status: done
class_name SpecialTournamentLobbyStrategy
extends LobbyStrategy

var tournament_id: int = 0


# @orig_method: 0x006B9491 CSpecialTournamentLobbyStrategy::CSpecialTournamentLobbyStrategy
func _init(p_tournament_id: int = 1) -> void:
	super._init("SpecialTournamentLobby", GameplayEnums.EGameMode.MODE_LADDER)
	tournament_id = p_tournament_id
	allow_room_create = false
