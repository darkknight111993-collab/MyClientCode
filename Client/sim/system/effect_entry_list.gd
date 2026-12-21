# @orig_class: CEffectEntryList
# @c_ref: game_screen_matrix.md (CEffectEntryList)
# @status: done
class_name EffectEntryList
extends IEffectRegister

var entries: Array[GameObject] = []


# @c_ref: CEffectEntryList::CEffectEntryList
func _init() -> void:
	entries = []


func register_effect(effect: GameObject) -> bool:
	if effect == null or entries.has(effect):
		return false
	entries.append(effect)
	return true


func unregister_effect(effect: GameObject) -> bool:
	var idx: int = entries.find(effect)
	if idx < 0:
		return false
	entries.remove_at(idx)
	return true
