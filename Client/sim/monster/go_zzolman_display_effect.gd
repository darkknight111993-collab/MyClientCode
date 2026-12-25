# @orig_class: CGOZzolmanDisplayEffect
# @c_ref: ca_part1.c:sub_7BD071 (L788274 ctor -> CGameObject::sub_58D298, Game/ZzollStart @ 0xC66A08)
# @status: partial
class_name GOZzolmanDisplayEffect
extends GameObject

const SPRITE_ZZOLL_START: String = "Game/ZzollStart" # strings.txt 0xC66A08 (Drive fx/)


# @orig_method: 0x007BD071 CGOZzolmanDisplayEffect::CGOZzolmanDisplayEffect
func _init() -> void:
	super._init()
	bind_template(SPRITE_ZZOLL_START)
