# @orig_class: CGOCoinEffect3
# @c_ref: off_C3087C, TD 0x00E2DA98 (game_screen_matrix.md: 588 B, 3 child coins, 5-tick delay, arg4=-1, game_unknown_12)
# @status: done
class_name GOCoinEffect3
extends GameObject

const ORIG_VTABLE_ADDR: int = 0x00C3087C
const ORIG_RTTI_TD_ADDR: int = 0x00E2DA98
const ORIG_SIZE_BYTES: int = 588
const BURST_COIN_COUNT: int = 3
const CHILD_SPAWN_DELAY_TICKS: int = 5
const DEFAULT_ARG4: int = -1

var coins: Array[GOCoinEffect] = []
var child_delays: Array[int] = []
var arg4_param: int = DEFAULT_ARG4


# @c_ref: CGOCoinEffect3::CGOCoinEffect3
func _init(p_arg4: int = DEFAULT_ARG4) -> void:
	super._init()
	coins = []
	child_delays = []
	arg4_param = p_arg4


func trigger_burst(origin: Vector2i, target: Vector2i) -> int:
	coins.clear()
	child_delays.clear()
	for i in range(BURST_COIN_COUNT):
		var c: GOCoinEffect = GOCoinEffect.new()
		c.start_parabola(origin + Vector2i((i - 1) * 8, 0), target, 3)
		coins.append(c)
		child_delays.append(i * CHILD_SPAWN_DELAY_TICKS)
	set_valid(true)
	return coins.size()
