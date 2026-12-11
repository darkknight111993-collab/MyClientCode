# @orig_class: CGOEffectEatItem
# @status: done
class_name GOEffectEatItem
extends GOEffect


# @orig_method: 0x007DCE34 CGOEffectEatItem::CGOEffectEatItem
func _init(p_owner: GameObject = null) -> void:
	super._init(p_owner, "Item/DarkHeroRewardEffect", false)
