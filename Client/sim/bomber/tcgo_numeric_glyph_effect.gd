# @orig_class: TCGONumericGlyphEffect<CGORPGDamageEffectBomber>
# @c_ref: sub_9BE92E (ctor -> CGameObject::sub_58D298)
# @status: partial
class_name TCGONumericGlyphEffect
extends GameObject

var glyph_param: int = 0 # this[36] = a2 (sub_9BE92E)
var field_39: int = 0    # this[39] = 0 (sub_9BE92E)
var field_40: int = 0    # this[40] = 0 (sub_9BE92E)


# @orig_method: 0x009BE92E TCGONumericGlyphEffect<CGORPGDamageEffectBomber>::TCGONumericGlyphEffect
func _init(p_glyph_param: int = 0) -> void:
	super._init()
	glyph_param = p_glyph_param
	field_39 = 0
	field_40 = 0
