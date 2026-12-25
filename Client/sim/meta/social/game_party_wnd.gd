# @orig_class: CGamePartyWnd
# @c_ref: ca_part1.c:823895-823908 (code_0405.c: sub_7E3A0E ctor)
# @status: partial
class_name GamePartyWnd
extends GameWnd

const MAX_AVATAR_SLOTS: int = 12 # sub_9DC18E(this + 195, 1288, 12, sub_58EC45, sub_58E548) in sub_7E3A0E
# Verified in ca_part1.c (aRpgRpgPartybg1/2/3, L823933-824139) and assets_compact.txt: fx/RPG/RPG_PartyBg_1P..3P/ [FIMST].
const PARTY_BG_KEYS: Array[String] = [
	"RPG/RPG_PartyBg_1P", # fx/RPG/RPG_PartyBg_1P/ [FIMST]
	"RPG/RPG_PartyBg_2P", # fx/RPG/RPG_PartyBg_2P/ [FIMST]
	"RPG/RPG_PartyBg_3P", # fx/RPG/RPG_PartyBg_3P/ [FIMST]
]

var c_field_188: int = -1 # this[188] = -1 in sub_7E3A0E
var c_field_189_194: Array[int] = [0, 0, 0, 0, 0, 0] # this[189..194]
var avatar_slots: Array[GOAvatar] = [] # this+195: 12 x CGOAvatar (sub_58EC45)

# TODO_VERIFY: local party-list helper retained for existing social tests (distinct from 12-avatar RPG party HUD).
const MAX_PARTY_MEMBERS: int = 4
var leader_name: String = ""
var party_members: Array[String] = []


# @orig_method: 0x007E3A0E CGamePartyWnd::CGamePartyWnd
# @c_ref: ca_part1.c:823895-823908 (sub_7E3A0E)
func _init() -> void:
	super._init(false)
	c_field_188 = -1
	c_field_189_194 = [0, 0, 0, 0, 0, 0]
	avatar_slots = []
	avatar_slots.resize(MAX_AVATAR_SLOTS)
	leader_name = ""
	party_members = []


func dispose() -> void:
	avatar_slots.clear()
	party_members.clear()
	super.dispose()


# TODO_VERIFY: local party management helper (not a CGamePartyWnd method in ca.exe).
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
