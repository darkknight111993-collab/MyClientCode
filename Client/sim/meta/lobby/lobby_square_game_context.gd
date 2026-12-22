# @orig_class: CLobbySquareGameContext
# @status: done
class_name LobbySquareGameContext
extends SquareGameContext

var big_tree: GOLobbySquareBigTree = null
var quest_npc: GOLobbySquareQuestNpc = null


# @orig_method: 0x004BE67D CLobbySquareGameContext::CLobbySquareGameContext
func _init() -> void:
	super._init(0)
	big_tree = GOLobbySquareBigTree.new()
	quest_npc = GOLobbySquareQuestNpc.new(201, "Lobby Quest Guide")
	var npc_anchor: Vector2i = TileGrid.grid_to_pixel_anchor(6, 7)
	quest_npc.set_pos(npc_anchor.x, npc_anchor.y)
	play_map.add_object(big_tree, 10, 7)
