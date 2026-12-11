# @orig_class: CGamePartyWnd
# @status: done
class_name GamePartyWnd
extends UIDialog

const MAX_PARTY_MEMBERS: int = 4

var leader_name: String = ""
var party_members: Array[String] = []


# @orig_method: 0x007E3A0E CGamePartyWnd::CGamePartyWnd
func _init() -> void:
	super._init()
	leader_name = ""
	party_members = []


func create_party(p_leader: String) -> void:
	leader_name = p_leader
	party_members = [p_leader]


func add_member(member_name: String) -> bool:
	if member_name.is_empty() or party_members.has(member_name) or party_members.size() >= MAX_PARTY_MEMBERS:
		return false
	party_members.append(member_name)
	return true


func remove_member(member_name: String) -> bool:
	if not party_members.has(member_name):
		return false
	party_members.erase(member_name)
	if leader_name == member_name:
		leader_name = party_members[0] if not party_members.is_empty() else ""
	return true
