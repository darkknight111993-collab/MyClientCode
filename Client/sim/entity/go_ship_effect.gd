# @orig_class: CGOShipEffect
# @status: done
class_name GOShipEffect
extends GameObject

var _owner_ship_ref: WeakRef = null
var owner_ship: GameObject:
	get:
		if _owner_ship_ref == null:
			return null
		return _owner_ship_ref.get_ref() as GameObject
	set(v):
		_owner_ship_ref = weakref(v) if v != null else null


# @orig_method: 0x005BC0DC CGOShipEffect::CGOShipEffect
func _init(p_owner_ship: GameObject = null) -> void:
	owner_ship = p_owner_ship
