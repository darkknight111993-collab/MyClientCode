# @orig_class: CSuperFighter2ResourceLoader
# @c_ref: game_screen_matrix.md (CSuperFighter2ResourceLoader)
# @status: done
class_name SuperFighter2ResourceLoader
extends SuperFighterResourceLoader


func preload_keys() -> Array[String]:
	loaded_keys = ["fx/Game/SuperFighter2_Ready", "fx/Game/SuperFighter2_KO"]
	return loaded_keys
