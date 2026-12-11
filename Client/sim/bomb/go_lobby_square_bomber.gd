# @orig_class: CGOLobbySquareBomber
# @status: done
class_name GOLobbySquareBomber
extends GOSquareBomber

var game_mode: int = GameplayEnums.EGameMode.MODE_SQUARE

var lobby_channel_id: int = 0
var interaction_target_id: int = -1
var balloon_active: bool = false
var lobby_idle_ms: int = 0


# @orig_method: 0x004D48F6 CGOLobbySquareBomber::CGOLobbySquareBomber
func _init() -> void:
	super._init()
	lobby_channel_id = 0
	interaction_target_id = -1
	balloon_active = false


# @orig_method: 0x004D45EB CGOLobbySquareBomber::~CGOLobbySquareBomber
func dispose() -> void:
	interaction_target_id = -1
	balloon_active = false


func begin_interaction(target_id: int) -> void:
	interaction_target_id = target_id
	balloon_active = true
	lobby_idle_ms = 0


func end_interaction() -> void:
	interaction_target_id = -1
	balloon_active = false


func update_lobby_idle(delta_ms: int) -> void:
	if delta_ms > 0:
		lobby_idle_ms += delta_ms
