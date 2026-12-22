# @orig_class: CHedgehogComponent
# @status: done
class_name HedgehogComponent
extends GameComponent

var enabled: bool = false
var needle_respawn_grant: int = 99
var red_pops: int = 0
var blue_pops: int = 0
var display: GOHedgehogDisplay = null


# @orig_method: 0x0074900D CHedgehogComponent::CHedgehogComponent
func _init() -> void:
	enabled = false
	needle_respawn_grant = 99
	red_pops = 0
	blue_pops = 0
	display = GOHedgehogDisplay.new()


# @orig_method: 0x00749042 CHedgehogComponent::InitMode
func init_mode(bomber_stats: Array[Dictionary]) -> void:
	enabled = true
	red_pops = 0
	blue_pops = 0
	for st: Dictionary in bomber_stats:
		st["needles"] = needle_respawn_grant
	display.update_pop_scores(0, 0)


func record_pop(team_color: int) -> void:
	if team_color == GameplayEnums.ETeamColor.TEAM_RED:
		red_pops += 1
	else:
		blue_pops += 1
	display.update_pop_scores(red_pops, blue_pops)
