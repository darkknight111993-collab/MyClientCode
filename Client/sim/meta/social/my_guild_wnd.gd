# @orig_class: CMyGuildWnd
# @status: done
class_name MyGuildWnd
extends GuildWnd

var local_member_grade: int = GuildUserListWnd.GRADE_MEMBER


# @orig_method: 0x0083CC28 CMyGuildWnd::CMyGuildWnd
func _init() -> void:
	super._init()
	local_member_grade = GuildUserListWnd.GRADE_MEMBER


func can_access_admin() -> bool:
	return local_member_grade >= GuildUserListWnd.GRADE_OFFICER
