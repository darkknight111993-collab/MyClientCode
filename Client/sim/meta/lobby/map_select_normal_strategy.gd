# @orig_class: CMapSelectNormalStrategy
# @status: done
class_name MapSelectNormalStrategy
extends MapSelectDialogStrategy


# @orig_method: 0x0064B166 CMapSelectNormalStrategy::CMapSelectNormalStrategy
func _init() -> void:
	super._init("NormalMapSelect")
	allowed_themes = ["patrit", "village", "pirate", "forest", "factory", "ice", "camp", "desert", "mine"]
