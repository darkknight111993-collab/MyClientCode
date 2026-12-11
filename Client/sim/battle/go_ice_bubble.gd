# @orig_class: CGOIceBubble
# @status: done
class_name GOIceBubble
extends GOBubble

var frost_level: int = 1


# @orig_method: 0x007D1E22 CGOIceBubble::CGOIceBubble
func _init(p_slot: int = -1, p_duration: int = 180) -> void:
	super._init(p_slot, p_duration)
	frost_level = 1
	bind_template("Bomb/IceBubble", -1, [])


func shatter() -> void:
	frost_level = 0
	pop()
