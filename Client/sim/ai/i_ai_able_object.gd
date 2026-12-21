# @orig_class: IAIAbleObject
# @c_ref: game_screen_matrix.md (IAIAbleObject, game_unknown_11 AI vtable slot)
# @status: done
class_name IAIAbleObject
extends RefCounted

const UNKNOWN_AI_VTABLE_SLOT: String = "game_unknown_11"


func get_ai_tile() -> Vector2i:
	return Vector2i.ZERO


func is_ai_targetable() -> bool:
	return true
