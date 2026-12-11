# @orig_class: CMapActionSquareInit
# @status: done
class_name MapActionSquareInit
extends MapAction

var square_id: int = 0
var map_theme: int = MapEnums.EMapTheme.THEME_SQUARE
var spawn_points: Array[Vector2i] = []
var initialized: bool = false


# @orig_method: 0x008770BD CMapActionSquareInit::CMapActionSquareInit
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	square_id = 0
	spawn_points = []
	initialized = false


# @orig_method: 0x0087714C CMapActionSquareInit::~CMapActionSquareInit
func dispose() -> void:
	is_bound_state = 0


func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	initialized = true
	is_bound_state = 2
	return true
