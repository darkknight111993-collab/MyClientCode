# @orig_class: CResultIamBossImage
# @c_ref: ca_part1.c:sub_583CE4 (L321313-321330 ctor -> CGameObject::sub_58D298, IamBoss/result_win @ 0xC32AF0, IamBoss/result_lose @ 0xC32A48)
# @status: partial
class_name ResultIamBossImage
extends GameObject

const SPRITE_WIN: String = "IamBoss/result_win"   # strings.txt 0xC32AF0 (Drive fx/)
const SPRITE_LOSE: String = "IamBoss/result_lose" # strings.txt 0xC32A48 (Drive fx/)
const DEFAULT_POS_X: int = 187 # this[39] = 187
const DEFAULT_POS_Y: int = 442 # this[40] = 442

var is_win: int = 0 # this[41] = a2


# @orig_method: 0x00583CE4 CResultIamBossImage::CResultIamBossImage
func _init(p_is_win: int = 0) -> void:
	super._init()
	is_win = p_is_win
	set_pos(DEFAULT_POS_X, DEFAULT_POS_Y)
	bind_template(SPRITE_WIN if is_win == 1 else SPRITE_LOSE)
	set_valid(true)
