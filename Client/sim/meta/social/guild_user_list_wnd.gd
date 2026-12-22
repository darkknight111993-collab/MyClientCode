# @orig_class: CGuildUserListWnd
# @status: done
class_name GuildUserListWnd
extends UIDialog

const GRADE_MEMBER: int = 0
const GRADE_OFFICER: int = 1
const GRADE_MASTER: int = 2
const BTN_ID_SEARCH: int = 9000
const BTN_ID_RELOAD: int = 9001
const BTN_ID_SECEDE: int = 9002
const SPRITE_BACK: String = "MyInfo/MP_Back_GuildMemberList"
const SPRITE_BT_SEARCH: String = "MyInfo/MP_BtMemberSearch"
const SPRITE_BT_RELOAD: String = "MyInfo/MP_BtMemberReload"
const SPRITE_BT_SECEDE: String = "MyInfo/MP_BtMembersecede"
const SPRITE_BT_SCR_LEFT: String = "MyInfo/MP_BtScrLeft"
const SPRITE_BT_SCR_RIGHT: String = "MyInfo/MP_BtScrRight"
const SPRITE_BT_SCR_NUM_BACK: String = "MyInfo/MP_BtguildMBListScrNumBack"
const SPRITE_SCR_NUM: String = "MyInfo/MP_GuildScrNum"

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
