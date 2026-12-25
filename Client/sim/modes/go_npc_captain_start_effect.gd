# @orig_class: CGONpcCaptainStartEffect
# @c_ref: ca_part1.c:sub_442EFB (L53340 ctor -> CGameObject::sub_58D298, WhiteAngel/Start @ 0xC155E4), sub_442F4B (L53351 dtor)
# @status: partial
class_name GONpcCaptainStartEffect
extends GameObject

const SPRITE_START: String = "WhiteAngel/Start" # strings.txt 0xC155E4 (Drive OT=True)


# @orig_method: 0x00442EFB CGONpcCaptainStartEffect::CGONpcCaptainStartEffect
func _init() -> void:
	super._init()
	bind_template(SPRITE_START)
