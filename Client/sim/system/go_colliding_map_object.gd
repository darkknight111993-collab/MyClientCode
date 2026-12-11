# @orig_class: CGOCollidingMapObject
# @status: done
class_name GOCollidingMapObject
extends GameObject

var collider_tile: Vector2i = Vector2i.ZERO
var solid: bool = true
var hp: int = 1


# @orig_method: 0x0057B4A1 CGOCollidingMapObject::CGOCollidingMapObject
func _init(p_tile: Vector2i = Vector2i.ZERO, p_hp: int = 1) -> void:
	super._init()
	collider_tile = p_tile
	solid = true
	hp = maxi(p_hp, 1)


func hit(damage: int = 1) -> bool:
	hp = maxi(hp - maxi(damage, 0), 0)
	if hp == 0:
		solid = false
		return true
	return false
