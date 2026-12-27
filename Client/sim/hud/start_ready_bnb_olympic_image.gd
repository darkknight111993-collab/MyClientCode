# @orig_class: CStartReadyBnbOlympicImage
# @c_ref: ca_unpacked.exe:sub_58BE08 -> sub_58AEC2 (ctor: "bnbolympic/bnbOlympicStart", pos 92,140), sub_583AE7 (update >133), sub_583B12 (draw)
# @status: done
class_name StartReadyBnbOlympicImage
extends StartReadyImage

const SPRITE_KEY: String = "bnbolympic/bnbOlympicStart"
const DEFAULT_X: int = 92
const DEFAULT_Y: int = 140

var phase: int = 0 # 0=Ready, 1=Go


# @orig_method: 0x0058BE08 CStartReadyBnbOlympicImage::CStartReadyBnbOlympicImage
func _init() -> void:
	super._init(SPRITE_KEY, DEFAULT_X, DEFAULT_Y, -1)
	phase = 0


func trigger_phase(p_phase: int) -> void:
	phase = p_phase
	elapsed_ticks = 0
	set_valid(true)
