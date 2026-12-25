# @orig_class: CGameSessionSlot
# @c_ref: ca_part1.c:553827-553977 (code_0275.c: sub_6ACAD5 dtor, sub_6ACBB5/sub_6ACCE2 packet decode, sub_6ACDFE ctor)
# @status: partial
class_name GameSessionSlot
extends RefCounted

# Local-server match session tracking fields (kept for MatchController / LobbyStageView / tests).
# TODO_VERIFY: CGameSessionSlot in ca.exe stores encrypted room-slot members (this+9..this+51) decoded by sub_6ACBB5/sub_6ACCE2.
var slot_index: int = -1
var nickname: String = ""
var team_color: int = GameplayEnums.ETeamColor.TEAM_NONE
var char_id: int = 0
var is_ai: bool = false
var is_alive: bool = true
var is_trapped: bool = false
var kills: int = 0
var deaths: int = 0
var rescues: int = 0
var score: int = 0

var c_field_9: int = 0 # this[9] set to 1 in sub_6ACBB5 / sub_6ACCE2
var c_field_18: int = 0 # this[18] slot id
var c_field_19: int = 0 # this[19] byte
var c_field_22: int = 0 # this[22] byte
var c_field_23: int = 0 # this[23] byte
var c_field_26: int = 0 # this[26] byte (0 in sub_6ACCE2)
var c_field_29: int = 0 # this[29] byte (255 in sub_6ACCE2)
var c_field_32: int = 0 # this[32] byte
var c_field_35: int = 0 # this[35] byte
var c_field_38: int = 0 # this[38] byte
var c_field_44: int = 0 # this[44] word/dword
var c_field_50: int = 0 # this[50] byte initialized to 0 in sub_6ACDFE


# @orig_method: 0x006ACDFE CGameSessionSlot::CGameSessionSlot
# @c_ref: ca_part1.c:553937-553977 (sub_6ACDFE)
func _init(p_slot: int = -1, p_name: String = "", p_team: int = GameplayEnums.ETeamColor.TEAM_NONE, p_char_id: int = 0, p_is_ai: bool = false) -> void:
	slot_index = p_slot
	nickname = p_name
	team_color = p_team
	char_id = p_char_id
	is_ai = p_is_ai
	is_alive = true
	is_trapped = false
	kills = 0
	deaths = 0
	rescues = 0
	score = 0
	c_field_9 = 0
	c_field_18 = p_slot
	c_field_19 = 0
	c_field_22 = 0
	c_field_23 = 0
	c_field_26 = 0
	c_field_29 = 0
	c_field_32 = 0
	c_field_35 = 0
	c_field_38 = 0
	c_field_44 = 0
	c_field_50 = 0


# @orig_method: 0x006ACAD5 CGameSessionSlot::~CGameSessionSlot
# @c_ref: ca_part1.c:553827-553844 (sub_6ACAD5)
func dispose() -> void:
	nickname = ""
	c_field_9 = 0
	c_field_18 = 0
	c_field_22 = 0
	c_field_50 = 0


# @orig_method: 0x006ACBB5 CGameSessionSlot::DecodePacketV1
# @c_ref: ca_part1.c:553847-553891 (sub_6ACBB5)
func decode_slot_v1(p_slot_id: int, pkt: Dictionary) -> void:
	c_field_18 = p_slot_id
	slot_index = p_slot_id
	nickname = str(pkt.get("nickname", nickname))
	c_field_19 = int(pkt.get("f19", 0)) & 0xFF
	c_field_22 = int(pkt.get("f22", 0)) & 0xFF
	c_field_26 = int(pkt.get("f26", 0)) & 0xFF
	c_field_29 = int(pkt.get("f29", 0)) & 0xFF
	c_field_32 = int(pkt.get("f32", 0)) & 0xFF
	c_field_35 = int(pkt.get("f35", 0)) & 0xFF
	c_field_38 = int(pkt.get("f38", 0)) & 0xFF
	c_field_9 = 1
	c_field_23 = int(pkt.get("f23", 0)) & 0xFF
	c_field_44 = int(pkt.get("f44", 0))
	c_field_50 = int(pkt.get("f50", 0)) & 0xFF


# @orig_method: 0x006ACCE2 CGameSessionSlot::DecodePacketV2
# @c_ref: ca_part1.c:553894-553934 (sub_6ACCE2)
func decode_slot_v2(p_slot_id: int, pkt: Dictionary) -> void:
	c_field_18 = p_slot_id
	slot_index = p_slot_id
	nickname = str(pkt.get("nickname", nickname))
	c_field_19 = int(pkt.get("f19", 0)) & 0xFF
	c_field_22 = int(pkt.get("f22", 0)) & 0xFF
	c_field_32 = int(pkt.get("f32", 0)) & 0xFF
	c_field_35 = int(pkt.get("f35", 0)) & 0xFF
	c_field_26 = 0
	c_field_29 = 255
	c_field_38 = int(pkt.get("f38", 0)) & 0xFF
	c_field_9 = 1
	c_field_23 = int(pkt.get("f23", 0)) & 0xFF
	c_field_44 = int(pkt.get("f44", 0))
	c_field_50 = int(pkt.get("f50", 0)) & 0xFF


# TODO_VERIFY: local-server helper (not a CGameSessionSlot method in ca.exe).
func sync_from_bomber(bomber: GOBomber) -> void:
	if bomber == null:
		return
	is_alive = not bomber.is_dead
	is_trapped = bomber.is_trapped
	team_color = bomber.team_color
	char_id = bomber.char_id


# TODO_VERIFY: local-server scoring helper (server-authoritative in ca.exe).
func record_kill() -> void:
	kills += 1
	score += 100


# TODO_VERIFY: local-server scoring helper (server-authoritative in ca.exe).
func record_rescue() -> void:
	rescues += 1
	score += 50


# TODO_VERIFY: local-server tracking helper.
func record_death() -> void:
	deaths += 1
	is_alive = false
	is_trapped = false
