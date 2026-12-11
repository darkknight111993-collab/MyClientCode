# @orig_class: CLobbyStageWithSquareUI
# @status: done
class_name LobbyStageWithSquareUI
extends LobbyStage

var square_ctx: LobbySquareGameContext = null
var square_minimap: LobbySquareMiniMap = null
var left_side_ui: LobbySquareLeftSideUI = null
var top_wnd: LobbyTopWnd = null
var room_ui_wnd: LobbyRoomUIWnd = null
var lobby_strategy: LobbyStrategy = null


# @orig_method: 0x004C1F4D CLobbyStageWithSquareUI::CLobbyStageWithSquareUI
func _init() -> void:
	super._init()
	square_ctx = LobbySquareGameContext.new()
	square_minimap = LobbySquareMiniMap.new()
	left_side_ui = LobbySquareLeftSideUI.new()
	top_wnd = LobbyTopWnd.new()
	room_ui_wnd = LobbyRoomUIWnd.new()
	lobby_strategy = NormalLobbyStrategy.new()


func apply_strategy(p_strategy: LobbyStrategy) -> void:
	if p_strategy != null:
		lobby_strategy = p_strategy


func refresh_lobby_ui() -> void:
	var visible_rooms: Array[Dictionary] = lobby_strategy.filter_rooms(get_visible_rooms())
	room_ui_wnd.refresh_page(visible_rooms, lobby_page_index)
	square_minimap.sync_from_context(square_ctx)
