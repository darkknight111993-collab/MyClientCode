# @orig_class: CSquareStage
# @status: done
class_name SquareStage
extends ChatStage

var square_zone_id: int = 0
var map_theme: int = MapEnums.EMapTheme.THEME_SQUARE
var game_mode: int = GameplayEnums.EGameMode.MODE_SQUARE
var square_bombers: Dictionary = {}
var square_effects: Array[RefCounted] = []
var connecting_dialog_open: bool = false


# @orig_method: 0x0086C926 CSquareStage::CSquareStage
func _init() -> void:
	super._init(StageEnums.EStageId.STAGE_SQUARE)
	square_zone_id = 0
	map_theme = MapEnums.EMapTheme.THEME_SQUARE
	game_mode = GameplayEnums.EGameMode.MODE_SQUARE
	square_bombers = {}
	square_effects = []
	connecting_dialog_open = false


# @orig_method: 0x0086A009 CSquareStage::~CSquareStage
func on_leave() -> void:
	square_bombers.clear()
	square_effects.clear()
	connecting_dialog_open = false
	super.on_leave()


func add_square_bomber(bomber_id: int, bomber: RefCounted) -> void:
	square_bombers[bomber_id] = bomber


func remove_square_bomber(bomber_id: int) -> void:
	square_bombers.erase(bomber_id)
