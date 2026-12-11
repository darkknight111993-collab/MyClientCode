# @orig_class: CGOSurvivalDisplay
# @status: done
class_name GOSurvivalDisplay
extends GODisplay

var rank_position: int = 1


# @orig_method: 0x0074CED8 CGOSurvivalDisplay::CGOSurvivalDisplay
func _init() -> void:
	super._init("SURVIVAL", true)
	rank_position = 1


# @orig_method: 0x0074CF13 CGOSurvivalDisplay::UpdateRank
func update_rank(p_rank: int) -> void:
	rank_position = maxi(p_rank, 1)
	set_value(rank_position, "SURVIVAL RANK #%d" % rank_position)
