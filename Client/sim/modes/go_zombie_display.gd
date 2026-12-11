# @orig_class: CGOZombieDisplay
# @status: done
class_name GOZombieDisplay
extends GODisplay

var human_count: int = 0
var zombie_count: int = 0


# @orig_method: 0x007AC02C CGOZombieDisplay::CGOZombieDisplay
func _init() -> void:
	super._init("ZOMBIE", true)
	human_count = 0
	zombie_count = 0


# @orig_method: 0x007AC067 CGOZombieDisplay::UpdateCounts
func update_counts(humans: int, zombies: int) -> void:
	human_count = maxi(humans, 0)
	zombie_count = maxi(zombies, 0)
	set_value(human_count, "HUMANS:%d ZOMBIES:%d" % [human_count, zombie_count])
