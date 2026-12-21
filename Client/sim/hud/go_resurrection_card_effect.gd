# @orig_class: CGOResurrectionCardEffect
# @c_ref: game_screen_matrix.md (game_unknown_17: aItemDarkherore 0x00C330D4 -> ObjectTable id:521 -> Item/DarkEventRewardEffect)
# @status: done
class_name GOResurrectionCardEffect
extends GameObject

const DARK_HERO_REWARD_TEMPLATE: String = "Item/DarkHeroRewardEffect" # aItemDarkherore @ 0x00C330D4
const DARK_HERO_OBJECT_TABLE_ID: int = 521
const DARK_EVENT_REWARD_SPRITE: String = "Item/DarkEventRewardEffect"

var target_slot: int = -1
var remaining_ticks: int = 45


func trigger(p_slot: int, x: int, y: int) -> void:
	target_slot = p_slot
	remaining_ticks = 45
	template_name = DARK_HERO_REWARD_TEMPLATE
	set_pos(x, y)
	set_valid(true)
