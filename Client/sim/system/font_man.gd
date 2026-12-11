# @orig_class: CFontMan
# @status: done
class_name FontMan
extends RefCounted

var loaded_fonts: Dictionary = {}
var default_font_id: int = 0


# @orig_method: 0x00A33220 CFontMan::CFontMan
func _init() -> void:
	loaded_fonts = {}
	default_font_id = 0


# @orig_method: 0x00A332B0 CFontMan::~CFontMan
func dispose() -> void:
	loaded_fonts.clear()


func register_font(font_id: int, family: String, size_px: int) -> void:
	loaded_fonts[font_id] = {"family": family, "size": maxi(size_px, 6)}


func get_font(font_id: int) -> Dictionary:
	return loaded_fonts.get(font_id, loaded_fonts.get(default_font_id, {}))
