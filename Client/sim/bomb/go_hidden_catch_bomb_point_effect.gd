# @orig_class: CGOHiddenCatchBombPointEffect
# @status: done
class_name GOHiddenCatchBombPointEffect
extends GOBomberEffect

const EFFECT_PATH: String = "HiddenCatch/HC_BomberPoint"
const MANIFEST_EFFECT_PATH: String = "HiddenCatch/HC_Point"


# @orig_method: 0x00576D04 CGOHiddenCatchBombPointEffect::CGOHiddenCatchBombPointEffect
func _init(p_owner: GameObject = null, p_persist: bool = true) -> void:
	super._init(p_owner, EFFECT_PATH, p_persist)
