# @orig_class: CGOCloverBomber
# @status: done
class_name GOCloverBomber
extends GOGameBomber

var clover_count: int = 0
var clover_buff_state: int = 0
var clover_timers_ms: Array[int] = [-1, -1, -1, -1]


# @orig_method: 0x007AF04E CGOCloverBomber::CGOCloverBomber
func _init(p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init(p_stage, p_ctx)
	clover_count = 0
	clover_buff_state = 0
	clover_timers_ms = [-1, -1, -1, -1]


# @orig_method: 0x007AEED2 CGOCloverBomber::~CGOCloverBomber
func dispose() -> void:
	clover_count = 0
	clover_buff_state = 0
	clover_timers_ms = [-1, -1, -1, -1]


func add_clover(amount: int = 1) -> void:
	clover_count = maxi(clover_count + amount, 0)


func start_clover_timer(slot: int, duration_ms: int) -> void:
	if slot >= 0 and slot < clover_timers_ms.size():
		clover_timers_ms[slot] = maxi(duration_ms, 0)


func update_clover_timers(delta_ms: int) -> void:
	if delta_ms <= 0:
		return
	for i: int in range(clover_timers_ms.size()):
		if clover_timers_ms[i] > 0:
			clover_timers_ms[i] = maxi(clover_timers_ms[i] - delta_ms, 0)


func step_anim() -> int:
	update_clover_timers(GameObject.TICK_MS)
	return super.step_anim()


func get_mode_render_extras() -> Dictionary:
	return {
		"mode_kind": "clover",
		"clover_count": clover_count,
	}
