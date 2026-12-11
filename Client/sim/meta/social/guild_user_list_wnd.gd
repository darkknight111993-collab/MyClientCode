# @orig_class: CGuildUserListWnd
# @status: done
class_name GuildUserListWnd
extends UIDialog

const GRADE_MEMBER: int = 0
const GRADE_OFFICER: int = 1
const GRADE_MASTER: int = 2

var members: Array[Dictionary] = []


# @orig_method: 0x00839E10 CGuildUserListWnd::CGuildUserListWnd
func _init() -> void:
	super._init()
	members = []


func upsert_member(member_name: String, grade: int = GRADE_MEMBER, online: bool = true) -> void:
	for m: Dictionary in members:
		if str(m["name"]) == member_name:
			m["grade"] = grade
			m["online"] = online
			return
	members.append({"name": member_name, "grade": grade, "online": online})


func remove_member(member_name: String) -> bool:
	for i in range(members.size() - 1, -1, -1):
		if str(members[i]["name"]) == member_name:
			members.remove_at(i)
			return true
	return false


func count_online() -> int:
	var n: int = 0
	for m: Dictionary in members:
		if bool(m["online"]):
			n += 1
	return n
