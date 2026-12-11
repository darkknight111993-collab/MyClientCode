# @orig_class: CGOGoldFlagDisplay
# @status: done
class_name GOGoldFlagDisplay
extends GODisplay

var holder_slot: int = -1
var hold_ticks: int = 0


# @orig_method: 0x007ACCFF CGOGoldFlagDisplay::CGOGoldFlagDisplay
func _init() -> void:
	super._init("GOLD FLAG", true)
	holder_slot = -1
	hold_ticks = 0


# @orig_method: 0x007ACD3A CGOGoldFlagDisplay::UpdateFlag
func update_flag(p_holder: int, p_hold_ticks: int) -> void:
	holder_slot = p_holder
	hold_ticks = maxi(p_hold_ticks, 0)
	set_value(hold_ticks, "FLAG HOLDER:%s (%d)" % [("P%d" % (holder_slot + 1)) if holder_slot >= 0 else "NONE", hold_ticks])
