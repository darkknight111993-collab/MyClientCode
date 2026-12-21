# @orig_class: CWriteRLEModifyHLS
# @c_ref: shop_charte_matrix.md (CWriteRLEModifyHLS)
# @status: done
class_name WriteRLEModifyHLS
extends RefCounted

# Adapter for C++ HLS color-tint pass applied to LayerAdjust sprites (13-color cycle % 13).
const COLOR_CYCLE_COUNT: int = 13

var hue_delta: float = 0.0
var lightness_delta: float = 0.0
var saturation_delta: float = 0.0
var team_color_index: int = 0


# @c_ref: CWriteRLEModifyHLS::CWriteRLEModifyHLS
func _init(p_hue: float = 0.0, p_lightness: float = 0.0, p_saturation: float = 0.0) -> void:
	hue_delta = p_hue
	lightness_delta = p_lightness
	saturation_delta = p_saturation


# @c_ref: CWriteRLEModifyHLS::SetTeamColorIndex
func set_team_color_index(color_idx: int) -> void:
	team_color_index = posmod(color_idx, COLOR_CYCLE_COUNT)


# @c_ref: CWriteRLEModifyHLS::ModifyColor
func modify_color(src: Color) -> Color:
	var h: float = fposmod(src.h + hue_delta, 1.0)
	var s: float = clampf(src.s + saturation_delta, 0.0, 1.0)
	var v: float = clampf(src.v + lightness_delta, 0.0, 1.0)
	return Color.from_hsv(h, s, v, src.a)
