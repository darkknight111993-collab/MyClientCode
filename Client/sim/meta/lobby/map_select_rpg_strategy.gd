# @orig_class: CMapSelectRPGStrategy
# @status: done
class_name MapSelectRPGStrategy
extends MapSelectDialogStrategy


# @orig_method: 0x0064D664 CMapSelectRPGStrategy::CMapSelectRPGStrategy
func _init() -> void:
	super._init("RPGMapSelect")
	allowed_themes = ["rpg", "boss", "monster", "dungeon"]
