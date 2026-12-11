# @orig_class: CMapScriptSquare
# @status: done
class_name MapScriptSquare
extends RefCounted

var script_name: String = "SquareDefault"
var spawn_points: Array[Vector2i] = []
var portals: Dictionary = {} # Vector2i -> target_stage_name


# @orig_method: 0x00877E20 CMapScriptSquare::CMapScriptSquare
func _init(p_name: String = "SquareDefault") -> void:
	script_name = p_name
	spawn_points = [Vector2i(7, 6), Vector2i(5, 6), Vector2i(9, 6)]
	portals = {}


func add_portal(cell: Vector2i, target_name: String) -> void:
	portals[cell] = target_name


func query_portal(cell: Vector2i) -> String:
	return str(portals.get(cell, ""))
