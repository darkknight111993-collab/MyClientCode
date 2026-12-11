# @orig_class: CGOTimebombDisplay
# @status: done
class_name GOTimebombDisplay
extends GameObject

const DIALOG_ASSET: String = "Dialog/DlgMissionTimebomb"
const MESSAGE_KEY: String = "MissionTimbombMsg"
const DEFAULT_DURATION: int = 35
const POS_VARIANT_2: Vector2i = Vector2i(175, 266)
const POS_DEFAULT: Vector2i = Vector2i(157, 86)

var label_text: String = ""
var display_duration: int = 0
var variant: int = 0
var display_x: int = 0
var display_y: int = 0
var dialog_asset: String = ""
var aux_49: int = 0
var aux_50: int = 0
var aux_51: int = 0


# @orig_method: 0x0074EEB5 CGOTimebombDisplay::CGOTimebombDisplay
func _init(p_y_or_owner: int = 0, p_variant: int = 0) -> void:
	label_text = ""
	display_duration = 0
	variant = s32(p_variant)
	display_x = 0
	display_y = s32(p_y_or_owner)
	dialog_asset = ""
	aux_49 = 0
	aux_50 = 0
	aux_51 = 0


# @orig_method: 0x0074EF42 CGOTimebombDisplay::Init
func init_display(p_variant: int = -1) -> void:
	if p_variant >= 0:
		variant = s32(p_variant)
	dialog_asset = DIALOG_ASSET
	label_text = MESSAGE_KEY
	display_duration = DEFAULT_DURATION
	if variant == 2:
		display_x = POS_VARIANT_2.x
		display_y = POS_VARIANT_2.y
	else:
		display_x = POS_DEFAULT.x
		display_y = POS_DEFAULT.y
	set_pos(display_x, display_y)
	set_valid(true)
