# @orig_class: CLobbySquareStage
# @status: done
class_name LobbySquareStage
extends ChatStage

var square_channel_id: int = 0
var map_theme: int = MapEnums.EMapTheme.THEME_SQUARE
var game_mode: int = GameplayEnums.EGameMode.MODE_SQUARE
var plaza_entities: Dictionary = {}
var fishing_ranking_open: bool = false
var local_bomber_id: int = -1


# @orig_method: 0x004E56DF CLobbySquareStage::CLobbySquareStage
func _init() -> void:
	super._init(StageEnums.EStageId.STAGE_LOBBY_SQUARE)
	square_channel_id = 0
	map_theme = MapEnums.EMapTheme.THEME_SQUARE
	game_mode = GameplayEnums.EGameMode.MODE_SQUARE
	plaza_entities = {}
	fishing_ranking_open = false
	local_bomber_id = -1


# @orig_method: 0x004E502F CLobbySquareStage::~CLobbySquareStage
func on_leave() -> void:
	plaza_entities.clear()
	fishing_ranking_open = false
	super.on_leave()


func register_plaza_entity(entity_id: int, entity: RefCounted) -> void:
	plaza_entities[entity_id] = entity


func unregister_plaza_entity(entity_id: int) -> void:
	plaza_entities.erase(entity_id)
