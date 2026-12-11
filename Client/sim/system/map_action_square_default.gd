# @orig_class: CMapActionSquareDefault
# @status: done
class_name MapActionSquareDefault
extends MapAction

var square_id: int = 0
var map_theme: int = MapEnums.EMapTheme.THEME_SQUARE
var ready: bool = false


# @orig_method: 0x0087630A CMapActionSquareDefault::CMapActionSquareDefault
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	square_id = 0
	ready = false


# @orig_method: 0x0087633D CMapActionSquareDefault::~CMapActionSquareDefault
func dispose() -> void:
	is_bound_state = 0


func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	ready = true
	is_bound_state = 2
	return true
