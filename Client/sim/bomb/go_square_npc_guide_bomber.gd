# @orig_class: CGOSquareNPCGuideBomber
# @status: done
class_name GOSquareNPCGuideBomber
extends GOSquareBomber

var game_mode: int = GameplayEnums.EGameMode.MODE_SQUARE

var npc_guide_id: int = 0
var menu_open: bool = false
var menu_button_ids: Array[int] = []
var active_guide_step: int = 0


# @orig_method: 0x008665C5 CGOSquareNPCGuideBomber::CGOSquareNPCGuideBomber
func _init() -> void:
	super._init()
	npc_guide_id = 0
	menu_open = false
	menu_button_ids = []
	active_guide_step = 0


# @orig_method: 0x00866672 CGOSquareNPCGuideBomber::~CGOSquareNPCGuideBomber
func dispose() -> void:
	menu_button_ids.clear()
	menu_open = false


func open_guide_menu(button_ids: Array[int]) -> void:
	menu_button_ids = button_ids.duplicate()
	menu_open = true


func close_guide_menu() -> void:
	menu_open = false


func select_guide_step(step_index: int) -> void:
	active_guide_step = maxi(step_index, 0)
