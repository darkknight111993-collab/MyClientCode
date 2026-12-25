# @orig_class: CGolemRunLifeUI
# @c_ref: ca_part1.c:sub_7DD0C7 (L818022-818032 ctor, Game/BonusLife @ 0xC1C198, Game/BonusLife_Bg @ 0xC1ED98), sub_7B5B87 (sp_counted_impl_p)
# @status: partial
class_name GolemRunLifeUI
extends RefCounted

const SPRITE_BONUS_LIFE: String = "Game/BonusLife"       # strings.txt 0xC1C198 (Drive fx/)
const SPRITE_BONUS_LIFE_BG: String = "Game/BonusLife_Bg" # strings.txt 0xC1ED98 (Drive fx/)

var target_owner: Variant = null # this[1] = a2


# @orig_method: 0x007DD0C7 CGolemRunLifeUI::CGolemRunLifeUI
func _init(p_owner: Variant = null) -> void:
	target_owner = p_owner
