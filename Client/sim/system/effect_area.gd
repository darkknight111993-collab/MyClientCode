# @orig_class: CEffectArea
# @c_ref: game_screen_matrix.md (CEffectArea)
# @status: done
class_name EffectArea
extends RefCounted

var rect: Rect2i = Rect2i()
var effect_kind: int = 0
var remaining_ms: int = 0


# @c_ref: CEffectArea::CEffectArea
func _init(p_rect: Rect2i = Rect2i(), p_kind: int = 0, p_duration_ms: int = 0) -> void:
	rect = p_rect
	effect_kind = p_kind
	remaining_ms = maxi(0, p_duration_ms)


func contains_point(pt: Vector2i) -> bool:
	return rect.has_point(pt)
