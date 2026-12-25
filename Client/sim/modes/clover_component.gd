# @orig_class: CCloverComponent
# @c_ref: ca_part1.c:774452-774469 (code_0383.c: sub_7AD120 dtor), 774917-774942 (sub_7AD98D ctor)
# @status: partial
class_name CloverComponent
extends GameComponent

const TIMER_INTERVAL_MS: int = 4000 # sub_6D7113(this + 14, 4000) in sub_7AD98D
const RULE_TABLE_COUNT: int = 43    # loop i = 0..42 calling sub_9711CB(i, 6)
const RULE_TABLE_MODE_TAG: int = 6  # sub_9711CB(i, 6)

var c_field_163: int = 0
var c_field_164: int = 0
var c_field_165: int = 0
var c_field_166: int = 0
var c_field_175: int = 0
var c_slot_buf_167: Array[int] = [] # memset(this + 167, 0, 0x20u) -> 8 dwords

# TODO_VERIFY: local clover counter helpers (distinct from native timer/rule-table state).
var enabled: bool = false
var target_clovers: int = 15
var clovers_by_team: Dictionary = {}
var display: GOCloverDisplay = null


# @orig_method: 0x007AD98D CCloverComponent::CCloverComponent
# @c_ref: ca_part1.c:774917-774942 (sub_7AD98D -> sub_73D1FF(8))
func _init(p_target: int = 15) -> void:
	super._init(8, "CCloverComponent")
	c_field_163 = 0
	c_field_164 = 0
	c_field_165 = 0
	c_field_166 = 0
	c_field_175 = 0
	c_slot_buf_167 = []
	c_slot_buf_167.resize(8)
	c_slot_buf_167.fill(0)
	enabled = false
	target_clovers = maxi(p_target, 1)
	clovers_by_team = {
		GameplayEnums.ETeamColor.TEAM_RED: 0,
		GameplayEnums.ETeamColor.TEAM_BLUE: 0,
	}
	display = GOCloverDisplay.new()


# @orig_method: 0x007AD120 CCloverComponent::~CCloverComponent
# @c_ref: ca_part1.c:774452-774469 (sub_7AD120 -> resets 43 entries via sub_9711CB(i, 0), sub_71E4CB, sub_6D710C, sub_73D26E)
func dispose() -> void:
	clovers_by_team.clear()
	c_slot_buf_167.clear()
	display = null


# @c_ref: ca_part1.c:sub_7AD212 (+20), sub_7AE1CA (+64: opcodes 179 & 525 sub 0..7), sub_7ACECE (+100: return 1)
const PKT_CLOVER_RESPAWN_179: int = 179
const PKT_CLOVER_SYNC_525: int = 525
const PKT_REVIVE_COMPLETE_154: int = 154
const SOUND_CLOVER_REVIVE: int = 131
const MAX_CLOVER_SLOTS: int = 8

var respawn_timers_ms: Dictionary = {} # slot 0..7 -> remaining_ms (this + 14)
var countdown_remaining_ms: int = 0    # this + 55
var emitted_revive_packets: Array[int] = []
var emitted_sounds: Array[int] = []
var handled_clover_packets: Array[Dictionary] = []


# @orig_method: 0x007ACECE CCloverComponent::CanHandleBomberDeath (vtable+100)
func can_handle_bomber_death(_bomber: Variant = null) -> bool:
	return true


# @orig_method: 0x007AD212 CCloverComponent::Step (vtable+20)
# @c_ref: ca_part1.c:sub_7AD212: ticks 4000ms respawn timers for slots 0..7 -> sound 131 + pkt 154; ticks countdown -> c_field_163 = 1
func step(delta_ms: int) -> void:
	for i: int in range(MAX_CLOVER_SLOTS):
		if respawn_timers_ms.has(i):
			var rem: int = int(respawn_timers_ms[i]) - maxi(delta_ms, 0)
			if rem <= 0:
				respawn_timers_ms.erase(i)
				emitted_sounds.append(SOUND_CLOVER_REVIVE)
				emitted_revive_packets.append(i)
			else:
				respawn_timers_ms[i] = rem
	if countdown_remaining_ms > 0:
		countdown_remaining_ms = maxi(0, countdown_remaining_ms - maxi(delta_ms, 0))
		if countdown_remaining_ms == 0:
			c_field_163 = 1
	super.step(delta_ms)


# @orig_method: 0x007AE1CA CCloverComponent::OnPacket (vtable+64)
# @c_ref: ca_part1.c:sub_7AE1CA: opcode 179 -> sub_7AD07E; opcode 525 -> sub_cmd 0..7 dispatch
func on_packet(opcode: int, payload: Variant = null) -> bool:
	var data: Dictionary = payload as Dictionary if payload is Dictionary else {}
	if opcode == PKT_CLOVER_RESPAWN_179:
		var slot: int = int(data.get("slot", -1))
		if slot >= 0 and slot < MAX_CLOVER_SLOTS:
			respawn_timers_ms[slot] = int(data.get("delay_ms", TIMER_INTERVAL_MS))
		handled_clover_packets.append({"opcode": opcode, "slot": slot})
		return true
	if opcode == PKT_CLOVER_SYNC_525:
		var sub_cmd: int = int(data.get("sub_cmd", -1))
		handled_clover_packets.append({"opcode": opcode, "sub_cmd": sub_cmd})
		return sub_cmd >= 0 and sub_cmd <= 7
	return super.on_packet(opcode, payload)


# TODO_VERIFY: local clover collection helper (NOT ctor 0x007AD98D).
func collect_clover(team_color: int, delta: int = 1) -> int:
	enabled = true
	var cur: int = maxi(int(clovers_by_team.get(team_color, 0)) + delta, 0)
	clovers_by_team[team_color] = cur
	var r: int = int(clovers_by_team.get(GameplayEnums.ETeamColor.TEAM_RED, 0))
	var b: int = int(clovers_by_team.get(GameplayEnums.ETeamColor.TEAM_BLUE, 0))
	if display != null:
		display.update_clovers(r, b)
	if r >= target_clovers:
		return GameplayEnums.EGameResult.RESULT_WIN
	if b >= target_clovers:
		return GameplayEnums.EGameResult.RESULT_LOSE
	return -1

