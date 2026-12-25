# @orig_class: CGONpcCaptainChatWindow
# @c_ref: ca_part1.c:sub_4438EE (L53866 ctor -> CGameObject::sub_58D298), sub_4437A2 (L53814 dtor)
# @status: partial
class_name GONpcCaptainChatWindow
extends GameObject

const SPRITE_RIGHT: String = "WhiteAngel/ChatWindow_Right"           # 0xC15740 (Drive fx/)
const SPRITE_DARK_HERO: String = "WhiteAngel/ChatWindow_DarkHero"    # 0xC1575C (Drive fx/)
const SPRITE_LEFT: String = "WhiteAngel/ChatWindow_Left"             # 0xC1577C (Drive fx/)
const SPRITE_WHITE_ANGEL: String = "WhiteAngel/ChatWindow_WhiteAngel" # 0xC15798 (Drive fx/)


# @orig_method: 0x004438EE CGONpcCaptainChatWindow::CGONpcCaptainChatWindow
func _init() -> void:
	super._init()
