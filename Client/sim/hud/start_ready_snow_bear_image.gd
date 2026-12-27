# @orig_class: CStartReadySnowBearImage
# @c_ref: ca_unpacked.exe:sub_58CFBF (ctor: "StageClear/StageChangeMonSnow_0%d" 1..3), sub_584189 (update >133), sub_5841B4 (draw at 0x6B=107, 0x168=360)
# @status: done
class_name StartReadySnowBearImage
extends StartReadyImage

const SPRITE_FMT: String = "StageClear/StageChangeMonSnow_0%d"
const DEFAULT_X: int = 107 # 0x6B
const DEFAULT_Y: int = 360 # 0x168

var variant_index: int = 1


# @orig_method: 0x0058CFBF CStartReadySnowBearImage::CStartReadySnowBearImage
func _init(p_variant: int = 0) -> void:
	variant_index = p_variant if (p_variant >= 1 and p_variant <= 3) else ((randi() % 3) + 1)
	super._init(SPRITE_FMT % variant_index, DEFAULT_X, DEFAULT_Y, -1)
