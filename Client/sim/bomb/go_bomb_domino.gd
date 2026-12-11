# @orig_class: CGOBombDomino
# @status: done
class_name GOBombDomino
extends GOBomb

const TOOLTIP_WIDE_ASSET: String = "Square/SQ_DominoToolTip00"
const TOOLTIP_NARROW_ASSET: String = "Square/SQ_DominoToolTip01"

var domino_text: String = ""
var tooltip_wide_asset: String = TOOLTIP_WIDE_ASSET
var tooltip_narrow_asset: String = TOOLTIP_NARROW_ASSET


# @orig_method: 0x00875FE9 CGOBombDomino::CGOBombDomino
func _init() -> void:
	super._init()
	mode_flag_100 = 0
	domino_text = ""
	tooltip_wide_asset = TOOLTIP_WIDE_ASSET
	tooltip_narrow_asset = TOOLTIP_NARROW_ASSET


# @orig_method: 0x008744A9 CDominoText::GetText
func get_domino_text() -> String:
	return domino_text


# @orig_method: 0x00876110 CGOBombDomino::RenderDominoText
func get_tooltip_layout(text_width: int = 0) -> Dictionary:
	if domino_text.is_empty():
		return {"visible": false}
	var is_wide: bool = domino_text.length() >= 4
	var offset: Vector2i = Vector2i(-4, -66) if is_wide else Vector2i(2, -66)
	var asset: String = tooltip_wide_asset if is_wide else tooltip_narrow_asset
	return {
		"visible": true,
		"asset": asset,
		"offset": offset,
		"draw_pos": Vector2i(pos_x + offset.x, pos_y + offset.y),
		"text": domino_text,
		"text_pos": Vector2i(pos_x - int(text_width / 2) + 20, pos_y - 60),
		"text_color": Color8(0, 255, 255, 255),
		"outline_color": Color8(0, 0, 0, 255),
	}


# @orig_method: 0x008761FB CGOBombDomino::Render
func get_render_info(text_width: int = 0) -> Dictionary:
	return {
		"bomb_visible": can_draw(),
		"tooltip": get_tooltip_layout(text_width),
	}
