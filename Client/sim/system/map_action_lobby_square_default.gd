# @orig_class: CMapActionLobbySquareDefault
# @status: done
class_name MapActionLobbySquareDefault
extends MapAction

var zone_id: int = 0
var map_theme: int = MapEnums.EMapTheme.THEME_SQUARE
var initialized: bool = false


# @orig_method: 0x004C3829 CMapActionLobbySquareDefault::CMapActionLobbySquareDefault
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	zone_id = 0
	initialized = false


# @orig_method: 0x004C3855 CMapActionLobbySquareDefault::~CMapActionLobbySquareDefault
func dispose() -> void:
	is_bound_state = 0


func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	initialized = true
	is_bound_state = 2
	return true
