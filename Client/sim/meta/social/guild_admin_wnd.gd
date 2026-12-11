# @orig_class: CGuildAdminWnd
# @status: done
class_name GuildAdminWnd
extends UIDialog

var pending_applicants: Array[String] = []
var auto_approve: bool = false


# @orig_method: 0x008346EB CGuildAdminWnd::CGuildAdminWnd
func _init() -> void:
	super._init()
	pending_applicants = []
	auto_approve = false


func add_applicant(player_name: String) -> void:
	if not player_name.is_empty() and not pending_applicants.has(player_name):
		pending_applicants.append(player_name)


func approve_applicant(player_name: String, user_list: GuildUserListWnd) -> bool:
	if not pending_applicants.has(player_name):
		return false
	pending_applicants.erase(player_name)
	if user_list != null:
		user_list.upsert_member(player_name, GuildUserListWnd.GRADE_MEMBER, true)
	return true
