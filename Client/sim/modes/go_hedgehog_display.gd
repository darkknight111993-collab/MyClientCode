# @orig_class: CGOHedgehogDisplay
# @status: done
class_name GOHedgehogDisplay
extends GODisplay

var pop_score_red: int = 0
var pop_score_blue: int = 0


# @orig_method: 0x0074AA71 CGOHedgehogDisplay::CGOHedgehogDisplay
func _init() -> void:
	super._init("HEDGEHOG", true)
	pop_score_red = 0
	pop_score_blue = 0


# @orig_method: 0x0074AAAC CGOHedgehogDisplay::UpdatePopScores
func update_pop_scores(p_red: int, p_blue: int) -> void:
	pop_score_red = maxi(p_red, 0)
	pop_score_blue = maxi(p_blue, 0)
	set_value(pop_score_red, "NEEDLE POP R:%d B:%d" % [pop_score_red, pop_score_blue])
