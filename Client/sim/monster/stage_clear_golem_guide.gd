# @orig_class: CStageClearGolemGuide
# @c_ref: ca_unpacked.exe:sub_582A3B (ctor: "StageClear/Guide_MonGolem"), sub_582AC8 (update >133), sub_582AF3 (draw at 0x6B=107, 0x168=360)
# @status: done
class_name StageClearGolemGuide
extends StartReadyImage

const SPRITE_KEY: String = "StageClear/Guide_MonGolem"
const DEFAULT_X: int = 107 # 0x6B
const DEFAULT_Y: int = 360 # 0x168

var target_tile: Vector2i = Vector2i.ZERO
var visible: bool = false


# @orig_method: 0x00582A3B CStageClearGolemGuide::CStageClearGolemGuide
func _init() -> void:
	super._init(SPRITE_KEY, DEFAULT_X, DEFAULT_Y, -1)
	visible = true


func show_guide(p_tile: Vector2i = Vector2i.ZERO) -> void:
	target_tile = p_tile
	visible = true
	elapsed_ticks = 0
	set_valid(true)


func hide_guide() -> void:
	visible = false
	set_valid(false)
