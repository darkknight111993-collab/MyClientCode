# @orig_class: CGOWriggleDisplay
# @status: done
class_name GOWriggleDisplay
extends GODisplay

var defeated_wriggles: int = 0


# @orig_method: 0x007A4EA2 CGOWriggleDisplay::CGOWriggleDisplay
func _init() -> void:
	super._init("WRIGGLE", true)
	defeated_wriggles = 0


# @orig_method: 0x007A4EDD CGOWriggleDisplay::UpdateCount
func update_count(p_defeated: int, p_target: int) -> void:
	defeated_wriggles = maxi(p_defeated, 0)
	set_value(defeated_wriggles, "WRIGGLE %d/%d" % [defeated_wriggles, maxi(p_target, 1)])
