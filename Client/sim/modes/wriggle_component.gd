# @orig_class: CWriggleComponent
# @c_ref: ca_part1.c:sub_7A2B66 (0x007A2B66 ctor, L765272-765296), sub_7A2C27 (0x007A2C27 dtor, L765305-765314)
# @status: partial
class_name WriggleComponent
extends GameComponent

# @c_ref: ca_part1.c:sub_7A2B66 (0x007A2B66) — mode 5, sub_6D7113(this+700, 4000), 2 subobjects at this+488
const MODE_ID: int = 5
const TIMER_INTERVAL_MS: int = 4000
const SUBOBJECT_COUNT: int = 2

var enabled: bool = false
var target_kills: int = 6 # TODO_VERIFY: server/gameplay kill target not present in ctor sub_7A2B66
var wriggles: Array[GOWriggleMon] = []
var defeated_count: int = 0
var display: GOWriggleDisplay = null

# @c_ref: ca_part1.c:sub_7A2B66 (0x007A2B66) — raw ctor scalar initializations
var timer_interval_ms: int = TIMER_INTERVAL_MS
var c_field_668: int = 0
var c_field_696: int = 0


# @orig_method: 0x007A2B66 CWriggleComponent::CWriggleComponent
# @c_ref: ca_part1.c:sub_7A2B66 (L765272-765296)
func _init(p_target: int = 6) -> void:
	super._init(MODE_ID, "CWriggleComponent")
	enabled = false
	target_kills = maxi(p_target, 1)
	wriggles = []
	defeated_count = 0
	display = GOWriggleDisplay.new()
	timer_interval_ms = TIMER_INTERVAL_MS
	c_field_668 = 0
	c_field_696 = 0


# @orig_method: 0x007A2C27 CWriggleComponent::~CWriggleComponent
# @c_ref: ca_part1.c:sub_7A2C27 (L765305-765314)
func dispose() -> void:
	wriggles.clear()
	display = null
	addons.clear()


# @c_ref: ca_part1.c:sub_7A166B (+100=1), sub_7A3C95 (+20 step: 4000ms timer -> sound 131 + pkt 154), sub_7A3A26 (+64: opcodes 179 & 346), sub_7A1D60/7A1E0E/7A2CE5 (outbound pkt 169), sub_7A3B83/7A1EF7 (sounds 219/221/222)
const PKT_WRIGGLE_OUT_169: int = 169
const PKT_WRIGGLE_RESPAWN_179: int = 179
const PKT_WRIGGLE_SYNC_346: int = 346
const PKT_REVIVE_COMPLETE_154: int = 154
const SOUND_WRIGGLE_REVIVE: int = 131
const SOUND_WRIGGLE_219: int = 219
const SOUND_WRIGGLE_221: int = 221
const SOUND_WRIGGLE_222: int = 222

var respawn_timers_ms: Dictionary = {} # slot -> remaining_ms (this + 175)
var emitted_revive_packets: Array[int] = []
var emitted_sounds: Array[int] = []
var handled_wriggle_packets: Array[Dictionary] = []


# @orig_method: 0x007A166B CWriggleComponent::CanHandleBomberDeath (vtable+100)
func can_handle_bomber_death(_bomber: Variant = null) -> bool:
	return true


# @orig_method: 0x007A3C95 CWriggleComponent::Step (vtable+20)
# @c_ref: ca_part1.c:sub_7A3C95: ticks countdown (this+216) & 4000ms respawn timers (this+175) -> sound 131 + pkt 154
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
		emitted_sounds.append(SOUND_WRIGGLE_REVIVE)
		emitted_revive_packets.append(s)
	super.step(delta_ms)


# @orig_method: 0x007A3A26 CWriggleComponent::OnPacket (vtable+64)
# @c_ref: ca_part1.c:sub_7A3A26: opcode 179 -> sub_7A2F23; opcode 346 -> sub_7A368E
func on_packet(opcode: int, payload: Variant = null) -> bool:
	var data: Dictionary = payload as Dictionary if payload is Dictionary else {}
	if opcode == PKT_WRIGGLE_RESPAWN_179:
		var slot: int = int(data.get("slot", -1))
		if slot >= 0:
			respawn_timers_ms[slot] = int(data.get("delay_ms", TIMER_INTERVAL_MS))
		handled_wriggle_packets.append({"opcode": opcode, "slot": slot})
		return true
	if opcode == PKT_WRIGGLE_SYNC_346:
		handled_wriggle_packets.append({"opcode": opcode, "payload": data.duplicate()})
		return true
	return super.on_packet(opcode, payload)


# TODO_VERIFY: spawn_wriggle is a sim wrapper; exact spawn logic not yet mapped to C
func spawn_wriggle(col: int, row: int, is_golden: bool = false) -> GOWriggleMon:
	enabled = true
	var w: GOWriggleMon = GOWriggleMon.new(90 + wriggles.size(), is_golden)
	w.spawn_at_cell(col, row)
	wriggles.append(w)
	display.update_count(defeated_count, target_kills)
	return w


# TODO_VERIFY: hit_at_cell is a sim wrapper; exact damage/win logic not yet mapped to C
func hit_at_cell(col: int, row: int, dmg: int = 1) -> int:
	for w: GOWriggleMon in wriggles:
		if w.is_valid and w.get_grid_cell() == Vector2i(col, row):
			if w.take_damage(dmg):
				defeated_count += 1
	display.update_count(defeated_count, target_kills)
	if defeated_count >= target_kills:
		return GameplayEnums.EGameResult.RESULT_WIN
	return -1

