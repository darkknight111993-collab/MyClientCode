# @orig_class: CGameSessionSlot
# @status: done
class_name GameSessionSlot
extends RefCounted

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


# @orig_method: 0x006ACAD5 CGameSessionSlot::CGameSessionSlot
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


# @orig_method: 0x006ACDFE CGameSessionSlot::SyncFromBomber
func sync_from_bomber(bomber: GOBomber) -> void:
	if bomber == null:
		return
	is_alive = not bomber.is_dead
	is_trapped = bomber.is_trapped
	team_color = bomber.team_color
	char_id = bomber.char_id


func record_kill() -> void:
	kills += 1
	score += 100


func record_rescue() -> void:
	rescues += 1
	score += 50


func record_death() -> void:
	deaths += 1
	is_alive = false
	is_trapped = false
