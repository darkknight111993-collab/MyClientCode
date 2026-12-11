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
	play_map.add_object(big_tree, 10, 7)
	play_map.add_object(quest_npc, 6, 7)
