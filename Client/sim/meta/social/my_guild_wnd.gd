# @orig_class: CMyGuildWnd
# @c_ref: myinfo_dialog_matrix.md §2.7 (sub_83FC49, sub_83F24F)
# @status: done
class_name MyGuildWnd
extends GuildWnd

const SPRITE_BACK_MYINFO_GUILD: String = "MyInfo/MP_Back_MyinfoGuild"
const SPRITE_BACK_USER_GUILD: String = "MyInfo/UP_Back_Guild"
const SPRITE_BT_INVITE: String = "MyInfo/MP_BtGuildinvite"
const SPRITE_BT_ENTRY: String = "MyInfo/MP_BtGuildentry"
const SPRITE_BT_MAKE: String = "MyInfo/MP_BtGuildMake"
const SPRITE_BT_WAIT_CANCEL: String = "MyInfo/MP_Btwaitcancel"

var local_member_grade: int = GuildUserListWnd.GRADE_MEMBER


# @orig_method: 0x0083CC28 CMyGuildWnd::CMyGuildWnd
func _init() -> void:
	super._init()
	local_member_grade = GuildUserListWnd.GRADE_MEMBER


func can_access_admin() -> bool:
	return local_member_grade >= GuildUserListWnd.GRADE_OFFICER
