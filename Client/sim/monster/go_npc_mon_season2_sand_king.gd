# @orig_class: CGONpcMonSeason2SandKing
# @c_ref: ca_part1.c:sub_7DA070 (L815378 ctor -> calls CGONpcAttackMon::sub_75AD93), sub_7D9CBD (L815155 dtor), sub_7DA13E (L815410 action dispatch cases 25/26/37/38), sub_7DA193 (L815433 rand%5+5 cooldown), sub_7DA3EA (L815525 state 31 / state 43 timer 333)
# @status: done
class_name GONpcMonSeason2SandKing
extends GONpcAttackMon

# Exact C++ constants from ca_part1.c:sub_7DA13E, sub_7DA193, sub_7DA3EA:
const ACTION_CASE_25: int = 25
const ACTION_CASE_26: int = 26
const ACTION_CASE_37: int = 37
const ACTION_CASE_38: int = 38
const STATE_COMMIT_31: int = 31
const STATE_SPECIAL_43: int = 43
const STATE_43_TIMER_TICKS: int = 333      # sub_7DA3EA L815577: this[391] = 333
const QUEUE_COMMIT_DELAY_TICKS: int = 100  # sub_7DA3EA L815560: this[381] > this[382] + 100
const COOLDOWN_MIN_TICKS: int = 5          # sub_7DA193 L815439: v2 % 5 + 5
const COOLDOWN_RANGE_TICKS: int = 5

# Exact C++ fields initialized in sub_7DA070 (this[378..391]):
var queued_actions: Array[Dictionary] = [] # this[378..379]
var queue_active: bool = false             # this[380]
var queue_tick: int = 0                    # this[381]
var queue_start_tick: int = 0              # this[382]
var queue_committed: bool = false          # this[383]
var last_cooldown_tick: int = 0            # this[388]
var random_cooldown_ticks: int = 0         # this[389]
var state_43_timer_ticks: int = 0          # this[391]
var last_action_case: int = -1
var nuclear_casts: int = 0


# @orig_method: 0x007DA070 CGONpcMonSeason2SandKing::CGONpcMonSeason2SandKing
# @c_ref: ca_part1.c:sub_7DA070 (L815378); dtor is sub_7D9CBD (L815155).
# HP/Anger/speed come from StageClearScriptObjectInfo (MonInfo XML); SandKing MonInfo XML is absent from archive (UNKNOWN).
func _init(p_id: int = 0) -> void:
	super._init(p_id)
	npc_type_id = NpcObjectFactory.TYPE_MONS2_SAND_KING
	monster_name = "MonSeason2SandKing"
	is_boss = true
	collide_strategy = AttackMonCollider.new()
	queued_actions = []
	queue_active = false
	queue_tick = 0
	queue_start_tick = 0
	queue_committed = false
	last_cooldown_tick = 0
	random_cooldown_ticks = 0
	state_43_timer_ticks = 0
	last_action_case = -1
	nuclear_casts = 0


# @orig_method: 0x007DA13E CGONpcMonSeason2SandKing::HandleActionCase
# @c_ref: ca_part1.c:sub_7DA13E (L815410): dispatches cases 25, 26, 37, 38 (else falls back to CGONpcAttackMon::sub_75C218).
func handle_action_case(action_case: int) -> bool:
	match action_case:
		ACTION_CASE_25, ACTION_CASE_26, ACTION_CASE_37, ACTION_CASE_38:
			last_action_case = action_case
			return true
		_:
			return false


# @orig_method: 0x007DA193 CGONpcMonSeason2SandKing::RollRandomCooldown
# @c_ref: ca_part1.c:sub_7DA193 (L815433): this[388] = tick; this[389] = rand() % 5 + 5
func roll_random_cooldown(current_tick: int, rand_value: int) -> int:
	last_cooldown_tick = current_tick
	random_cooldown_ticks = (absi(rand_value) % COOLDOWN_RANGE_TICKS) + COOLDOWN_MIN_TICKS
	return random_cooldown_ticks


# @orig_method: 0x007DA3EA CGONpcMonSeason2SandKing::OnStateChange
# @c_ref: ca_part1.c:sub_7DA3EA (L815525-815579): commits queued action when state == 31 or
# queue_tick > queue_start_tick + 100; sets state_43_timer_ticks = 333 when state == 43.
func on_sand_king_state_change(new_state: int) -> void:
	if queue_active and not queued_actions.is_empty():
		if new_state == STATE_COMMIT_31 or queue_tick > queue_start_tick + QUEUE_COMMIT_DELAY_TICKS:
			queued_actions.pop_front()
			queue_committed = true
	if new_state == STATE_SPECIAL_43:
		state_43_timer_ticks = STATE_43_TIMER_TICKS
	set_state(new_state)


# Spawns GOMonS2SkillThrowNuclearEffect driven by script/packet event (no fabricated 45/75 cooldown or 0.5 phase split).
func spawn_nuclear_effect(target_col: int, target_row: int, radius: int = 2, duration_ticks: int = 30) -> GOMonS2SkillThrowNuclearEffect:
	nuclear_casts += 1
	var fx: GOMonS2SkillThrowNuclearEffect = GOMonS2SkillThrowNuclearEffect.new()
	fx.cast_at(target_col, target_row, radius, duration_ticks)
	return fx
