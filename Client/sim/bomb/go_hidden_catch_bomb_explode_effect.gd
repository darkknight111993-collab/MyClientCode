# @orig_class: CGOHiddenCatchBombExplodeEffect
# @status: done
class_name GOHiddenCatchBombExplodeEffect
extends GameObject

const DEFAULT_EFFECT_PATH: String = "Game/SnowExplode"

var effect_path: String = DEFAULT_EFFECT_PATH
var persist: bool = false


# @orig_method: 0x00440820 CGOHiddenCatchBombExplodeEffect::CGOHiddenCatchBombExplodeEffect
func _init(p_persist: bool = false, p_path: String = DEFAULT_EFFECT_PATH) -> void:
	effect_path = p_path
	persist = p_persist


# @orig_method: 0x0044072F CGOHiddenCatchBombExplodeEffect::Init
func init_at(x: int, y: int, states: Array = []) -> bool:
	bind_template(effect_path, -1, states)
	if not has_template():
		set_valid(false)
		return false
	set_pos(x, y)
	set_valid(true)
	sync_last_update_pos()
	return true


# @orig_method: 0x0043F7B5 CGOHiddenCatchBombExplodeEffect::StepAnim
func step_anim() -> int:
	var result: int = super.step_anim()
	if not persist and result == 2:
		set_valid(false)
		return 2
	return result
