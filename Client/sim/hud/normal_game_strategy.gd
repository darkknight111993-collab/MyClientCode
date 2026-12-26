# @orig_class: CNormalGameStrategy
# @c_ref: ca_part1.c:826481-826504 (sub_7E6DBD/sub_7E6DF2 factories), 828099-828103 (sub_7E8B4E), 828499-828512 (sub_7E923A dtor), 828641-828704 (sub_7E94B8), 828707-828770 (sub_7E9613 ctor), 828773-828840 (sub_7E979D), 830283-830309 (sub_7EBA12)
# @status: verified
class_name NormalGameStrategy
extends GameStrategy

const MAX_PORTRAIT_SLOTS: int = 12 # sub_7E94B8 (v17 > 12 -> 12)

var local_player_count: int = 1 # this[46] = sub_99AEE3(dword_E60880)
var super_fighter_variant: int = 0 # this[47] = a2 (0 via sub_7E6DBD, 1 via sub_7E6DF2)

# CNormalGameStrategy HUD/layout fields initialized in sub_7E9613 / sub_7E979D.
# Primary Godot HUD rendering lives in GameStageView / GameStageHudView.
var field_404_412: Array[int] = [0, 0, 0, 0, 0, 0, 0, 0, 0] # this[404..412]
var field_491: int = -1 # this[491]
var slot_cooldowns: Array[int] = [0, 0] # this[492..493]
var field_494: int = -1 # this[494]
var field_495: int = -1 # this[495]
var field_583_588: Array[int] = [0, 0, 0, 0, 0, 0] # this[583..588]

var timer_bg_key: String = "" # this+509 (sub_7E979D: aGameTimer; sub_7E68DF: ConfusedFight/TimerBG)
var timer_number_key: String = "" # this+502 (sub_7E979D: ""; sub_7E68DF: ConfusedFight/TimerNumber)
var item_box_key: String = "" # this+523 (sub_7E979D: aGameItembox00/01; sub_7E68DF: "")
var stage_item_key: String = "" # this+530 (sub_7E979D: aGameGamestagei; sub_7E68DF: ConfusedFight/GameStageItem)
var timer_bg_pos: Vector2i = Vector2i.ZERO # this[516], this[517]
var timer_min_pos: Vector2i = Vector2i(715, 77) # this[518], this[519] (sub_7E979D)
var timer_sec_pos: Vector2i = Vector2i(747, 77) # this[520], this[521] (sub_7E979D)
var timer_digit_step: int = 14 # this[522] (sub_7E979D)
var item_box_size: Vector2i = Vector2i.ZERO # this[557], this[558]
var portrait_coords: Array[Vector2i] = [] # this[559..582] (12 x Vector2i)
var portrait_slots: Array[int] = [] # v18[12] in sub_7E94B8

# @c_ref: ida:sub_7E8AD3 (0x007E8AD3) = CNormalPortraitWnd ctor (vtable 0xC6BCF8); sub_A7BFDD wait/HUD subobjects (this+48, this+226) remain stubbed.
var hud_subobject_reset_cb: Callable = Callable()


# @orig_method: 0x007E9613 CNormalGameStrategy::CNormalGameStrategy
# @c_ref: ca_part1.c:828707-828770 (sub_7E9613); factories sub_7E6DBD(0) / sub_7E6DF2(1)
func _init(p_variant: int = 0, p_local_player_count: int = 1) -> void:
	super._init()
	super_fighter_variant = p_variant
	local_player_count = p_local_player_count
	field_404_412 = [0, 0, 0, 0, 0, 0, 0, 0, 0]
	field_491 = -1
	slot_cooldowns = [0, 0]
	field_494 = -1
	field_495 = -1
	field_583_588 = [0, 0, 0, 0, 0, 0]
	portrait_slots = []
	portrait_slots.resize(MAX_PORTRAIT_SLOTS)
	portrait_slots.fill(-1)
	portrait_coords = []
	portrait_coords.resize(MAX_PORTRAIT_SLOTS)
	portrait_coords.fill(Vector2i.ZERO)


# @orig_method: 0x007E923A CNormalGameStrategy::~CNormalGameStrategy
# @c_ref: ca_part1.c:828499-828512 (sub_7E923A)
func dispose() -> void:
	portrait_slots.clear()
	portrait_coords.clear()
	super.dispose()


# @orig_method: 0x007E8B4E CNormalGameStrategy::ResetHudSubobjects
# @c_ref: ca_part1.c:828099-828103 (sub_7E8B4E)
func reset_hud_subobjects() -> void:
	if hud_subobject_reset_cb.is_valid():
		hud_subobject_reset_cb.call()


# @orig_method: 0x007E936A CNormalGameStrategy::PackTeamPortraitSlots
# @c_ref: ca_part1.c:828551-828638 (sub_7E936A)
@warning_ignore("integer_division")
static func pack_team_portrait_slots(game_ctx: GameContext, reverse_teams: bool = false) -> Array[int]:
	var out: Array[int] = []
	out.resize(MAX_PORTRAIT_SLOTS)
	out.fill(-1)
	if game_ctx == null:
		return out
	var team_rank: Array[int] = []
	team_rank.resize(13)
	team_rank.fill(-1)
	var team_count: int = 0
	var count: int = game_ctx.get_bomber_count()
	for i: int in range(count):
		var b: GOBomber = game_ctx.get_bomber(i)
		if b == null:
			continue
		var tid: int = clampi(b.team_color, 0, 12)
		if team_rank[tid] == -1:
			team_rank[tid] = 0
			team_count += 1
	var rank_idx: int = 0
	for step_idx: int in range(13):
		var tid: int = (12 - step_idx) if reverse_teams else step_idx
		if team_rank[tid] != -1:
			team_rank[tid] = rank_idx
			rank_idx += 1
	if team_count <= 0:
		return out
	var group_stride: int = 8 / team_count
	var team_cursor: Array[int] = []
	team_cursor.resize(13)
	team_cursor.fill(0)
	for i: int in range(mini(count, MAX_PORTRAIT_SLOTS)):
		var b: GOBomber = game_ctx.get_bomber(i)
		if b == null:
			continue
		var tid: int = clampi(b.team_color, 0, 12)
		if team_rank[tid] != -1:
			var slot_pos: int = team_cursor[tid] + group_stride * team_rank[tid]
			team_cursor[tid] += 1
			var b_slot: int = clampi(b.player_slot if b.player_slot >= 0 else i, 0, MAX_PORTRAIT_SLOTS - 1)
			if out[b_slot] == -1:
				out[b_slot] = slot_pos
	return out


# @orig_method: 0x007E94B8 CNormalGameStrategy::AssignPortraitSlots
# @c_ref: ca_part1.c:828641-828704 (sub_7E94B8 -> sub_7E930F / sub_7E936A)
func assign_portrait_slots(game_ctx: GameContext, reverse_teams: bool = false) -> Array[int]:
	portrait_slots.resize(MAX_PORTRAIT_SLOTS)
	portrait_slots.fill(-1)
	if game_ctx == null:
		return portrait_slots
	if super_fighter_variant == 1:
		portrait_slots = pack_team_portrait_slots(game_ctx, reverse_teams)
		return portrait_slots
	var count: int = mini(game_ctx.get_bomber_count(), MAX_PORTRAIT_SLOTS)
	# sub_7E930F (default) maps each active bomber slot index <= 11 to itself.
	for i: int in range(count):
		var b: GOBomber = game_ctx.get_bomber(i)
		if b != null:
			portrait_slots[i] = i
	return portrait_slots


# @orig_method: 0x007EBA12 CNormalGameStrategy::StepStrategy
# @c_ref: ca_part1.c:830283-830309 (sub_7EBA12)
func step_strategy() -> void:
	var n: int = mini(local_player_count, slot_cooldowns.size())
	for i: int in range(n):
		if slot_cooldowns[i] > 0:
			slot_cooldowns[i] -= 1
