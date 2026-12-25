# @orig_class: CSurvivalComponent
# @c_ref: ca_part1.c:sub_74C35C (0x0074C35C ctor, L687677-687695), sub_74BAEC (0x0074BAEC dtor, L687310-687321)
# @status: partial
class_name SurvivalComponent
extends GameComponent

# @c_ref: ca_part1.c:sub_74C35C (0x0074C35C) — mode 10, 16 x 320B pools at this+92 & this+1372 via sub_9DC18E
const MODE_ID: int = 10
const ZONE_ENTRY_COUNT: int = 16
const ZONE_ENTRY_STRIDE: int = 320
const SLOT_BUF_LEN: int = 16

var enabled: bool = false
var display: GOSurvivalDisplay = null
var headcount: GOSurvivalHeadcount = null
var elimination_order: Array[int] = []

# @c_ref: ca_part1.c:sub_74C35C (0x0074C35C) — raw ctor scalar & buffer initializations
var c_field_14: int = 8
var c_field_3292: int = -1
var c_field_3293: int = 0
var c_slot_buf_60: Array[int] = []
var c_slot_buf_76: Array[int] = []
var c_slot_buf_3390: Array[int] = []


# @orig_method: 0x0074C35C CSurvivalComponent::CSurvivalComponent
# @c_ref: ca_part1.c:sub_74C35C (L687677-687695)
func _init() -> void:
	super._init(MODE_ID, "CSurvivalComponent")
	enabled = false
	display = GOSurvivalDisplay.new()
	headcount = GOSurvivalHeadcount.new()
	elimination_order = []
	c_field_14 = 8
	c_field_3292 = -1
	c_field_3293 = 0
	c_slot_buf_60 = []
	c_slot_buf_60.resize(SLOT_BUF_LEN)
	c_slot_buf_60.fill(0)
	c_slot_buf_76 = []
	c_slot_buf_76.resize(SLOT_BUF_LEN)
	c_slot_buf_76.fill(0)
	c_slot_buf_3390 = []
	c_slot_buf_3390.resize(SLOT_BUF_LEN)
	c_slot_buf_3390.fill(0)


# @orig_method: 0x0074BAEC CSurvivalComponent::~CSurvivalComponent
# @c_ref: ca_part1.c:sub_74BAEC (L687310-687321)
func dispose() -> void:
	display = null
	headcount = null
	elimination_order.clear()
	c_slot_buf_60.clear()
	c_slot_buf_76.clear()
	c_slot_buf_3390.clear()
	addons.clear()


# @c_ref: ca_part1.c:sub_74BBBB (16-slot respawn timer loop -> sound 131 + pkt 154), sub_74BB91 (sub_6D7238 query)
const PKT_REVIVE_COMPLETE_154: int = 154
const SOUND_SURVIVAL_REVIVE: int = 131

var respawn_timers_ms: Dictionary = {} # slot 0..15 -> remaining_ms (this + 15)
var emitted_revive_packets: Array[int] = []
var emitted_sounds: Array[int] = []


# @orig_method: 0x0074BB91 CSurvivalComponent::IsSlotRespawning
func is_slot_respawning_c(slot: int) -> bool:
	return respawn_timers_ms.has(slot)


# @orig_method: 0x0074BBBB CSurvivalComponent::Step
# @c_ref: ca_part1.c:sub_74BBBB: updates 16-slot timers (this+15); on expiry plays sound 131 & emits pkt 154 for local slot
func step(delta_ms: int) -> void:
	for slot: int in range(SLOT_BUF_LEN):
		if respawn_timers_ms.has(slot):
			var rem: int = int(respawn_timers_ms[slot]) - maxi(delta_ms, 0)
			if rem <= 0:
				respawn_timers_ms.erase(slot)
				emitted_sounds.append(SOUND_SURVIVAL_REVIVE)
				emitted_revive_packets.append(slot)
			else:
				respawn_timers_ms[slot] = rem
	super.step(delta_ms)


# TODO_VERIFY: update_survival is a sim wrapper; exact elimination/ranking logic not yet mapped to C
func update_survival(bombers: Array[GOBomber]) -> int:
	enabled = true
	var alive: int = 0
	var last_alive_slot: int = -1
	for b: GOBomber in bombers:
		if b == null:
			continue
		if b.is_dead:
			if not elimination_order.has(b.player_slot):
				elimination_order.append(b.player_slot)
		else:
			alive += 1
			last_alive_slot = b.player_slot
	headcount.set_headcount(alive, bombers.size())
	display.update_rank(maxi(alive, 1))
	if alive <= 1:
		if last_alive_slot == 0:
			return GameplayEnums.EGameResult.RESULT_WIN
		return GameplayEnums.EGameResult.RESULT_DRAW if alive == 0 else GameplayEnums.EGameResult.RESULT_LOSE
	return -1

