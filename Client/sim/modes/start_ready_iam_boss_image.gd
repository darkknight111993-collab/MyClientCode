# @orig_class: CStartReadyIamBossImage
# @c_ref: ca_part1.c:sub_583B95 (L321238-321251 ctor -> CGameObject::sub_58D298, IamBoss/IamBossStart @ 0xC32A30)
# @status: partial
class_name StartReadyIamBossImage
extends GameObject

const SPRITE_START: String = "IamBoss/IamBossStart" # strings.txt 0xC32A30 (Drive fx/)
const DEFAULT_POS_X: int = 117 # this[38] = 117
const DEFAULT_POS_Y: int = 131 # this[39] = 131


# @orig_method: 0x00583B95 CStartReadyIamBossImage::CStartReadyIamBossImage
func _init() -> void:
	super._init()
	set_pos(DEFAULT_POS_X, DEFAULT_POS_Y)
	bind_template(SPRITE_START)
	set_valid(true)
