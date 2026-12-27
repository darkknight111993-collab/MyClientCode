# @orig_class: CStartReadySnowyChampImage
# @c_ref: ca_unpacked.exe:sub_583362 (ctor: "SnowyChamp/WarriorStart", pos 92,140), sub_583403 (update >133), sub_58342E (draw)
# @status: done
class_name StartReadySnowyChampImage
extends StartReadyImage

const SPRITE_KEY: String = "SnowyChamp/WarriorStart"
const DEFAULT_X: int = 92
const DEFAULT_Y: int = 140


# @orig_method: 0x00583362 CStartReadySnowyChampImage::CStartReadySnowyChampImage
func _init() -> void:
	super._init(SPRITE_KEY, DEFAULT_X, DEFAULT_Y, -1)
