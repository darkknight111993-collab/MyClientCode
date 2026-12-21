# @orig_class: CSuperFighterResourceLoader
# @c_ref: game_screen_matrix.md (CSuperFighterResourceLoader)
# @status: done
class_name SuperFighterResourceLoader
extends RefCounted

var loaded_keys: Array[String] = []


func preload_keys() -> Array[String]:
	loaded_keys = ["fx/Game/SuperFighter_Ready", "fx/Game/SuperFighter_KO"]
	return loaded_keys
