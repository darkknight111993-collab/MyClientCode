# @orig_class: CGOTutorialBomber
# @status: done
class_name GOTutorialBomber
extends GOGameBomber

var game_mode: int = GameplayEnums.EGameMode.MODE_PRACTICE

var tutorial_step_state: int = 0
var tutorial_timers_ms: Array[int] = [-1, -1, -1]
var tutorial_completed: bool = false


# @orig_method: 0x0079C1CF CGOTutorialBomber::CGOTutorialBomber
func _init(p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init(p_stage, p_ctx)
	tutorial_step_state = 0
	tutorial_timers_ms = [-1, -1, -1]
	tutorial_completed = false


# @orig_method: 0x0079BFF9 CGOTutorialBomber::~CGOTutorialBomber
func dispose() -> void:
	tutorial_step_state = 0
	tutorial_timers_ms = [-1, -1, -1]


func advance_tutorial_step() -> void:
	tutorial_step_state += 1


func start_tutorial_timer(slot: int, duration_ms: int) -> void:
	if slot >= 0 and slot < tutorial_timers_ms.size():
		tutorial_timers_ms[slot] = maxi(duration_ms, 0)


func update_tutorial_timers(delta_ms: int) -> void:
	if delta_ms <= 0:
		return
	for i: int in range(tutorial_timers_ms.size()):
		if tutorial_timers_ms[i] > 0:
			tutorial_timers_ms[i] = maxi(tutorial_timers_ms[i] - delta_ms, 0)


func step_anim() -> int:
	update_tutorial_timers(GameObject.TICK_MS)
	return super.step_anim()


func get_mode_render_extras() -> Dictionary:
	return {
		"mode_kind": "practice",
		"tutorial_step": tutorial_step_state,
	}
