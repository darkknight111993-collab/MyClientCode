# @orig_class: CKartComponent
# @c_ref: ca_part1.c:686501-686510 (code_0341.c: sub_74ABEF dtor), 686950-686964 (sub_74B358 ctor)
# @status: partial
class_name KartComponent
extends GameComponent

const TIMER_INTERVAL_MS: int = 4000 # sub_6D7113(this + 14, 4000) in sub_74B358
const SLOT_FLAGS_COUNT: int = 16    # memset32(this + 157, 1, 0x10u)
const SUBOBJECT_COUNT: int = 2      # sub_9DC18E(this + 173, 36, 2, sub_5ADF2C, sub_5ADF68)

var c_field_155: int = 0 # this[155] = 0
var c_field_156: int = 0 # this[156] = 0
var slot_flags_157: Array[int] = [] # this[157..172] initialized to 1

# TODO_VERIFY: local Kart lap simulation helpers (distinct from 764B native timer/packet sync).
var enabled: bool = false
var total_laps: int = 3
var laps_by_slot: Dictionary = {}
var display: GOKartDisplay = null


# @orig_method: 0x0074B358 CKartComponent::CKartComponent
# @c_ref: ca_part1.c:686950-686964 (sub_74B358 -> sub_73D1FF(1))
func _init(p_total_laps: int = 3) -> void:
	super._init(1, "CKartComponent")
	c_field_155 = 0
	c_field_156 = 0
	slot_flags_157 = []
	slot_flags_157.resize(SLOT_FLAGS_COUNT)
	slot_flags_157.fill(1)
	enabled = false
	total_laps = maxi(p_total_laps, 1)
	laps_by_slot = {}
	display = GOKartDisplay.new()


# @orig_method: 0x0074ABEF CKartComponent::~CKartComponent
# @c_ref: ca_part1.c:686501-686510 (sub_74ABEF -> sub_9DC12B, sub_71E4CB, sub_6D710C, sub_73D26E)
func dispose() -> void:
	laps_by_slot.clear()
	slot_flags_157.clear()
	display = null


# @c_ref: ca_part1.c:sub_74ACD7 (return 1), sub_74AF0F (step: 4000ms respawn slots 0..7 -> sound 131 + pkt 154), sub_74B2D3 (opcodes 179 & 187 -> sound 22)
const PKT_KART_RESPAWN_179: int = 179
const PKT_KART_EVENT_187: int = 187
const PKT_REVIVE_COMPLETE_154: int = 154
const SOUND_KART_REVIVE: int = 131
const SOUND_KART_EVENT: int = 22
const MAX_KART_SLOTS: int = 8

var respawn_timers_ms: Dictionary = {} # slot 0..7 -> remaining_ms (this + 14)
var emitted_revive_packets: Array[int] = []
var emitted_sounds: Array[int] = []
var handled_kart_packets: Array[Dictionary] = []


# @orig_method: 0x0074ACD7 CKartComponent::CanHandleBomberDeath
func can_handle_bomber_death(_bomber: Variant = null) -> bool:
	return true


# @orig_method: 0x0074AF0F CKartComponent::Step
# @c_ref: ca_part1.c:sub_74AF0F: ticks 4000ms respawn timers for slots 0..7 -> sound 131 + pkt 154
func step(delta_ms: int) -> void:
	for i: int in range(MAX_KART_SLOTS):
		if respawn_timers_ms.has(i):
			var rem: int = int(respawn_timers_ms[i]) - maxi(delta_ms, 0)
			if rem <= 0:
				respawn_timers_ms.erase(i)
				emitted_sounds.append(SOUND_KART_REVIVE)
				emitted_revive_packets.append(i)
			else:
				respawn_timers_ms[i] = rem
	super.step(delta_ms)


# @orig_method: 0x0074B2D3 CKartComponent::OnPacket
# @c_ref: ca_part1.c:sub_74B2D3: opcode 179 -> sub_74ACDD; opcode 187 -> sub_74B0B4 (sound 22)
func on_packet(opcode: int, payload: Variant = null) -> bool:
	var data: Dictionary = payload as Dictionary if payload is Dictionary else {}
	if opcode == PKT_KART_RESPAWN_179:
		var slot: int = int(data.get("slot", -1))
		if slot >= 0 and slot < MAX_KART_SLOTS:
			respawn_timers_ms[slot] = int(data.get("delay_ms", TIMER_INTERVAL_MS))
		handled_kart_packets.append({"opcode": opcode, "slot": slot})
		return true
	if opcode == PKT_KART_EVENT_187:
		emitted_sounds.append(SOUND_KART_EVENT)
		handled_kart_packets.append({"opcode": opcode})
		return true
	return super.on_packet(opcode, payload)


# TODO_VERIFY: local lap completion helper (NOT ctor 0x0074B358).
func complete_lap(slot: int) -> int:
	enabled = true
	var lap: int = int(laps_by_slot.get(slot, 0)) + 1
	laps_by_slot[slot] = lap
	if slot == 0 and display != null:
		display.update_lap(mini(lap + 1, total_laps), total_laps)
	if lap >= total_laps:
		return GameplayEnums.EGameResult.RESULT_WIN if slot == 0 else GameplayEnums.EGameResult.RESULT_LOSE
	return -1

