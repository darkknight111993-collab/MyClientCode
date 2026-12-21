# @orig_class: CGOEffectEatItem
# @c_ref: 0x007DCE34, game_unknown_17 (aItemDarkherore 0x00C330D4 -> ObjectTable id:521 -> Item/DarkEventRewardEffect)
# @status: done
class_name GOEffectEatItem
extends GOEffect

const ORIG_OBJECT_TABLE_ID: int = 521
const TEMPLATE_DARK_HERO_REWARD: String = "Item/DarkHeroRewardEffect"
const RESOLVED_SPRITE_PATH: String = "Item/DarkEventRewardEffect"


# @orig_method: 0x007DCE34 CGOEffectEatItem::CGOEffectEatItem
func _init(p_owner: GameObject = null) -> void:
	super._init(p_owner, TEMPLATE_DARK_HERO_REWARD, false)
