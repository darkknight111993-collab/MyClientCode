# @orig_class: CStartReadySeaChampImage
# @c_ref: ca_unpacked.exe:sub_58BEB1 -> sub_58AEC2 (ctor: "SeaChamp/SeaWarriorStart", pos 92,140), sub_583AE7 (update >133), sub_583B12 (draw)
# @status: done
class_name StartReadySeaChampImage
extends StartReadyImage

const SPRITE_KEY: String = "SeaChamp/SeaWarriorStart"
const DEFAULT_X: int = 92
const DEFAULT_Y: int = 140


# @orig_method: 0x0058BEB1 CStartReadySeaChampImage::CStartReadySeaChampImage
func _init() -> void:
	super._init(SPRITE_KEY, DEFAULT_X, DEFAULT_Y, -1)
