# @orig_class: IEffectRegister
# @c_ref: game_screen_matrix.md (IEffectRegister)
# @status: done
class_name IEffectRegister
extends RefCounted


# @c_ref: IEffectRegister::RegisterEffect
func register_effect(_effect: GameObject) -> bool:
	return false


func unregister_effect(_effect: GameObject) -> bool:
	return false
