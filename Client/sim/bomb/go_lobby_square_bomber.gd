# @orig_class: CGOLobbySquareBomber
# @c_ref: ca_part1.c:sub_4D48F6, sub_4D45EB (extends CGOSquareBomber sub_8651F6)
# @status: done
class_name GOLobbySquareBomber
extends GOSquareBomber

## Verified ctor fields in sub_4D48F6:
## - +12728 = -1, +12732 = -1 (interaction/target IDs)
## - +12736 (byte) = 0, +12740 = 0, +12756 = 0
## - +12772 sub_43B6FE / +13752 sub_429AD3 embedded helpers (destroyed in sub_4D45EB)
## - +14052 = 0, +14056 = 0, +14060 = -1, +14064 = -1

var game_mode: int = GameplayEnums.EGameMode.MODE_SQUARE
var square_target_a: int = -1      # +12728 = -1 in sub_4D48F6
var square_target_b: int = -1      # +12732 = -1 in sub_4D48F6
var square_flag_12736: bool = false  # +12736 = 0 in sub_4D48F6
var square_aux_14060: int = -1     # +14060 = -1 in sub_4D48F6
var square_aux_14064: int = -1     # +14064 = -1 in sub_4D48F6

# Runtime adapters for Client/view/stage/lobby/lobby_square_view.gd
var interaction_target_id: int = -1
var balloon_active: bool = false
var lobby_idle_ms: int = 0


# @orig_method: 0x004D48F6 CGOLobbySquareBomber::CGOLobbySquareBomber
func _init() -> void:
	super._init()
	square_target_a = -1
	square_target_b = -1
	square_flag_12736 = false
	square_aux_14060 = -1
	square_aux_14064 = -1
	interaction_target_id = -1
	balloon_active = false
	lobby_idle_ms = 0


# @orig_method: 0x004D45EB CGOLobbySquareBomber::~CGOLobbySquareBomber
func dispose() -> void:
	square_target_a = -1
	square_target_b = -1
	square_flag_12736 = false
	interaction_target_id = -1
	balloon_active = false


# Runtime adapter for lobby_square_view.gd:184, 291
func begin_interaction(target_id: int) -> void:
	square_target_a = target_id
	interaction_target_id = target_id
	balloon_active = true
	lobby_idle_ms = 0


# Runtime adapter for lobby_square_view.gd:230
func end_interaction() -> void:
	square_target_a = -1
	interaction_target_id = -1
	balloon_active = false


# Runtime adapter for lobby_square_view.gd:202
func update_lobby_idle(delta_ms: int) -> void:
	if delta_ms > 0:
		lobby_idle_ms += delta_ms
