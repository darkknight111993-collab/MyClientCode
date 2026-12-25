# @orig_class: CHedgehogComponent
# @c_ref: ca_part1.c:685028-685042 (code_0340.c: sub_74900D ctor, sub_749042 dtor)
# @status: partial
class_name HedgehogComponent
extends GameComponent

# TODO_VERIFY: local needle-grant & pop counter helpers (server-authoritative in ca.exe).
var enabled: bool = false
var needle_respawn_grant: int = 99
var red_pops: int = 0
var blue_pops: int = 0
var display: GOHedgehogDisplay = null


# @orig_method: 0x0074900D CHedgehogComponent::CHedgehogComponent
# @c_ref: ca_part1.c:685028-685034 (sub_74900D -> sub_73D1FF(11))
func _init() -> void:
	super._init(11, "CHedgehogComponent")
	enabled = false
	needle_respawn_grant = 99
	red_pops = 0
	blue_pops = 0
	display = GOHedgehogDisplay.new()


# @orig_method: 0x00749042 CHedgehogComponent::~CHedgehogComponent
# @c_ref: ca_part1.c:685037-685042 (sub_749042 -> sub_73D26E)
func dispose() -> void:
	display = null


# @c_ref: ca_part1.c:sub_7493E8/sub_749445/sub_7494A5: hedgehog mode bomber action states 63..66, 67..70, 71..74
const HEDGEHOG_STATE_MIN: int = 63
const HEDGEHOG_STATE_WALK_MAX: int = 66
const HEDGEHOG_STATE_ALT_BASE: int = 67
const HEDGEHOG_STATE_SPECIAL_BASE: int = 71


# @orig_method: 0x007493E8 CHedgehogComponent::IsHedgehogWalkState
static func is_hedgehog_walk_state_c(state_id: int) -> bool:
	return state_id >= HEDGEHOG_STATE_MIN and state_id <= HEDGEHOG_STATE_WALK_MAX


# TODO_VERIFY: local helper (NOT dtor 0x00749042).
func init_mode(bomber_stats: Array[Dictionary]) -> void:
	enabled = true
	red_pops = 0
	blue_pops = 0
	for st: Dictionary in bomber_stats:
		st["needles"] = needle_respawn_grant
	if display != null:
		display.update_pop_scores(0, 0)


func record_pop(team_color: int) -> void:
	if team_color == GameplayEnums.ETeamColor.TEAM_RED:
		red_pops += 1
	else:
		blue_pops += 1
	if display != null:
		display.update_pop_scores(red_pops, blue_pops)

