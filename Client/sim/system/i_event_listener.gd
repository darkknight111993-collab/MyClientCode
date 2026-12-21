# @orig_class: IEventListener
# @c_ref: game_screen_matrix.md (IEventListener)
# @status: done
class_name IEventListener
extends RefCounted


# @c_ref: IEventListener::OnEvent
func on_game_event(_event_id: int, _payload: Dictionary = {}) -> void:
	pass
