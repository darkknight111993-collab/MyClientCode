# @orig_class: CGOCoinEffect5
# @c_ref: game_screen_matrix.md (CGOCoinEffect5 — 7-coin burst)
# @status: done
class_name GOCoinEffect5
extends GameObject

const BURST_COIN_COUNT: int = 7

var coins: Array[GOCoinEffect] = []


func trigger_burst(origin: Vector2i, target: Vector2i) -> int:
	coins.clear()
	for i in range(BURST_COIN_COUNT):
		var c: GOCoinEffect = GOCoinEffect.new()
		c.start_parabola(origin + Vector2i((i - 3) * 6, 0), target, 5)
		coins.append(c)
	set_valid(true)
	return coins.size()
