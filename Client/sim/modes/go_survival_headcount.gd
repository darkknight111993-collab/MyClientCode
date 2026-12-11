# @orig_class: CGOSurvivalHeadcount
# @status: done
class_name GOSurvivalHeadcount
extends GODisplay

var alive_players: int = 0
var total_players: int = 0


# @orig_method: 0x0074D0C0 CGOSurvivalHeadcount::CGOSurvivalHeadcount
func _init() -> void:
	super._init("ALIVE", true)
	alive_players = 0
	total_players = 0


# @orig_method: 0x0074D056 CGOSurvivalHeadcount::SetHeadcount
func set_headcount(alive: int, total: int) -> void:
	alive_players = maxi(alive, 0)
	total_players = maxi(total, alive_players)
	set_value(alive_players, "ALIVE %d/%d" % [alive_players, total_players])
