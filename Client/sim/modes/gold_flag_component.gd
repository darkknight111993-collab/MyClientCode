# @orig_class: CGoldFlagComponent
# @c_ref: ca_part1.c:773706-773721 (code_0382.c: sub_7AC40B dtor), 773981-774001 (sub_7AC92F ctor)
# @status: partial
class_name GoldFlagComponent
extends GameComponent

const TIMER_INTERVAL_MS: int = 4000 # sub_6D7113(this + 31, 4000) in sub_7AC92F
const RULE_TABLE_COUNT: int = 43    # loop i = 0..42 calling sub_9711CB(i, 7)
const RULE_TABLE_MODE_TAG: int = 7  # sub_9711CB(i, 7)

var c_field_14: int = 0 # this[14] = 0
var c_field_72: int = 1 # this[72] = 1
var c_slot_buf_15: Array[int] = [] # memset(this + 15, 0, 0x40u) -> 16 dwords

# TODO_VERIFY: local flag-hold simulation helpers (distinct from native timer/rule-table state).
var enabled: bool = false
var flag_cell: Vector2i = Vector2i(7, 6)
var holder_slot: int = -1
var hold_ticks_by_slot: Dictionary = {}
var target_hold_ticks: int = 300
var display: GOGoldFlagDisplay = null


# @orig_method: 0x007AC92F CGoldFlagComponent::CGoldFlagComponent
# @c_ref: ca_part1.c:773981-774001 (sub_7AC92F -> sub_73D1FF(7))
func _init(p_target_ticks: int = 300) -> void:
	super._init(7, "CGoldFlagComponent")
	c_field_14 = 0
	c_field_72 = 1
	c_slot_buf_15 = []
	c_slot_buf_15.resize(16)
	c_slot_buf_15.fill(0)
	enabled = false
	flag_cell = Vector2i(7, 6)
	holder_slot = -1
	hold_ticks_by_slot = {}
	target_hold_ticks = maxi(p_target_ticks, 10)
	display = GOGoldFlagDisplay.new()


# @orig_method: 0x007AC40B CGoldFlagComponent::~CGoldFlagComponent
# @c_ref: ca_part1.c:773706-773721 (sub_7AC40B -> resets 43 entries via sub_9711CB(i, 0), sub_6D710C, sub_73D26E)
func dispose() -> void:
	hold_ticks_by_slot.clear()
	c_slot_buf_15.clear()
	display = null


# @c_ref: ca_part1.c:sub_7AC5A7 (vtable+20), sub_7AC7F4 (item_id == 19), sub_7AC9D8 (pkt 181)
const GOLD_FLAG_ITEM_ID: int = 19
const PKT_REVIVE_COMPLETE_154: int = 154
const PKT_GOLD_FLAG_181: int = 181
const SOUND_GOLD_FLAG_REVIVE: int = 131

var respawn_timers_ms: Dictionary = {} # slot -> remaining_ms (this + 31)
var emitted_revive_packets: Array[int] = []
var emitted_sounds: Array[int] = []


# @orig_method: 0x007AC5A7 CGoldFlagComponent::Step (vtable+20)
# @c_ref: ca_part1.c:sub_7AC5A7: updates 4000ms respawn timers (this+31); on expiry plays sound 131 & emits pkt 154 for local bomber
func step(delta_ms: int) -> void:
	var expired: Array[int] = []
	for slot: int in respawn_timers_ms.keys():
		var rem: int = int(respawn_timers_ms[slot]) - maxi(delta_ms, 0)
		if rem <= 0:
			expired.append(slot)
		else:
			respawn_timers_ms[slot] = rem
	for s: int in expired:
		respawn_timers_ms.erase(s)
		emitted_sounds.append(SOUND_GOLD_FLAG_REVIVE)
		emitted_revive_packets.append(s)
	super.step(delta_ms)


# TODO_VERIFY: local flag helper (NOT ctor 0x007AC92F).
func init_flag(p_cell: Vector2i) -> void:
	enabled = true
	flag_cell = p_cell
	holder_slot = -1
	hold_ticks_by_slot.clear()
	if display != null:
		display.update_flag(-1, 0)


func step_flag(bombers: Array[GOBomber]) -> int:
	if not enabled:
		return -1
	if holder_slot >= 0:
		if holder_slot >= bombers.size() or bombers[holder_slot].is_dead or bombers[holder_slot].is_trapped:
			if holder_slot < bombers.size():
				flag_cell = bombers[holder_slot].get_grid_cell()
			holder_slot = -1
	if holder_slot < 0:
		for b: GOBomber in bombers:
			if b != null and not b.is_dead and not b.is_trapped and b.get_grid_cell() == flag_cell:
				holder_slot = b.player_slot
				break
	if holder_slot >= 0:
		var ticks: int = int(hold_ticks_by_slot.get(holder_slot, 0)) + 1
		hold_ticks_by_slot[holder_slot] = ticks
		if display != null:
			display.update_flag(holder_slot, ticks)
		if ticks >= target_hold_ticks:
			return GameplayEnums.EGameResult.RESULT_WIN if holder_slot == 0 else GameplayEnums.EGameResult.RESULT_LOSE
	elif display != null:
		display.update_flag(-1, 0)
	return -1

