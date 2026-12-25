# @orig_class: CGORPGDamageEffectBossCritical
# @c_ref: ca_part2.c:sub_9BF899 (L314165 ctor -> TCGONumericGlyphEffect::sub_9BF3BE -> CGameObject::sub_58D298), sub_9BF8D1 (L314174 dtor)
# @status: partial
class_name GORPGDamageEffectBossCritical
extends GameObject

var glyph_param: int = 0 # this[36] = a2 (sub_9BF3BE)
var field_39: int = 0    # this[39] = 0
var field_40: int = 0    # this[40] = 0


# @orig_method: 0x009BF899 CGORPGDamageEffectBossCritical::CGORPGDamageEffectBossCritical
func _init(p_glyph_param: int = 0) -> void:
	super._init()
	glyph_param = p_glyph_param
	field_39 = 0
	field_40 = 0
