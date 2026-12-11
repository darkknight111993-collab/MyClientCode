# @orig_class: CIDDecoMan
# @status: done
class_name IDDecoMan
extends RefCounted

var deco_styles: Dictionary = {}


# @orig_method: 0x00904F81 CIDDecoMan::CIDDecoMan
func _init() -> void:
	deco_styles = {}


# @orig_method: 0x00904FAD CIDDecoMan::~CIDDecoMan
func dispose() -> void:
	deco_styles.clear()


func register_style(deco_id: int, color_argb: int, badge_key: String = "") -> void:
	deco_styles[deco_id] = {"color": color_argb, "badge": badge_key}


func get_style(deco_id: int) -> Dictionary:
	return deco_styles.get(deco_id, {})
