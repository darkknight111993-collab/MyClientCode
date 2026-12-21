# @orig_class: GOCoinEffect3UnknownC3087C
# @c_ref: off_C3087C (game_screen_matrix.md: 588 B 3-coin burst, game_unknown_12)
# @status: done
class_name GOCoinEffect3UnknownC3087C
extends GameObject

const UNKNOWN_RTTI_OFF_C3087C: String = "game_unknown_12_UNKNOWN_RTTI_OFF_C3087C"
const BURST_COIN_COUNT: int = 3

var coins: Array[GOCoinEffect] = []


func trigger_burst(origin: Vector2i, target: Vector2i) -> int:
	coins.clear()
	for i in range(BURST_COIN_COUNT):
		var c: GOCoinEffect = GOCoinEffect.new()
		c.start_parabola(origin + Vector2i((i - 1) * 8, 0), target, 3)
		coins.append(c)
	set_valid(true)
	return coins.size()
