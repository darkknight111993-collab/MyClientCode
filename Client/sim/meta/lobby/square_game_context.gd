# @orig_class: CSquareGameContext
# @status: done
class_name SquareGameContext
extends RefCounted

var square_id: int = 1
var play_map: SquarePlayMap = null
var msg_cache: SquareMsgCache = null
var visitors: Dictionary = {} # player_name -> Vector2i cell


# @orig_method: 0x00866ED8 CSquareGameContext::CSquareGameContext
func _init(p_square_id: int = 1) -> void:
	square_id = p_square_id
	play_map = SquarePlayMap.new(20, 15)
	msg_cache = SquareMsgCache.new(60)
	visitors = {}


func enter_visitor(player_name: String, cell: Vector2i = Vector2i(7, 6)) -> void:
	visitors[player_name] = cell


func move_visitor(player_name: String, cell: Vector2i) -> void:
	if visitors.has(player_name):
		visitors[player_name] = cell


func leave_visitor(player_name: String) -> void:
	visitors.erase(player_name)
