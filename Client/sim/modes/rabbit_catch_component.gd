# @orig_class: CRabbitCatchComponent
# @c_ref: ca_part1.c:sub_77CE74 (0x0077CE74 ctor, L729486-729520), sub_77C3DA (0x0077C3DA dtor, L728886-728902)
# @status: partial
class_name RabbitCatchComponent
extends GameComponent

# @c_ref: ca_part1.c:sub_77CE74 (0x0077CE74) — 16 x 160B pool at this+14 via sub_9DC18E
const MODE_ID: int = 4
const SLOT_POOL_COUNT: int = 16
const SLOT_POOL_STRIDE: int = 160
const SLOT_BUF_675_LEN: int = 16
const SLOT_BUF_695_LEN: int = 13
# Verified via Drive strings.txt / globals.txt (0xC5FB40..0xC5FAF0) & assets_compact.txt (fx/Game/SmallBird00..04/ [FIMST]):
const SMALLBIRD_KEY_SYMBOLS: Array[String] = [
	"Game/SmallBird00", # 0xC5FB40 aGameSmallbird0
	"Game/SmallBird01", # 0xC5FB2C aGameSmallbird0_0
	"Game/SmallBird02", # 0xC5FB18 aGameSmallbird0_1
	"Game/SmallBird03", # 0xC5FB04 aGameSmallbird0_2
	"Game/SmallBird04", # 0xC5FAF0 aGameSmallbird0_3
]

var enabled: bool = false
var target_catches: int = 5 # TODO_VERIFY: server/gameplay target count not present in ctor sub_77CE74
var rabbits: Array[GORabbit] = []
var counter: RabbitCatchCounter = null
var display: GORabbitCatchDisplay = null
var headcount: GORabbitCatchHeadcount = null

# @c_ref: ca_part1.c:sub_77CE74 (0x0077CE74) — raw ctor scalar & buffer initializations
var c_field_674: int = 0
var c_field_691: int = 0
var c_field_692: int = 0
var c_field_693: int = 0
var c_field_694: int = 0
var c_field_849: int = 0
var c_slot_buf_675: Array[int] = []
var c_slot_buf_695: Array[int] = []


# @orig_method: 0x0077CE74 CRabbitCatchComponent::CRabbitCatchComponent
# @c_ref: ca_part1.c:sub_77CE74 (L729486-729520)
func _init(p_target: int = 5) -> void:
	super._init(MODE_ID, "CRabbitCatchComponent")
	enabled = false
	target_catches = maxi(p_target, 1)
	rabbits = []
	counter = RabbitCatchCounter.new()
	display = GORabbitCatchDisplay.new()
	headcount = GORabbitCatchHeadcount.new()
	c_field_674 = 0
	c_field_691 = 0
	c_field_692 = 0
	c_field_693 = 0
	c_field_694 = 0
	c_field_849 = 0
	c_slot_buf_675 = []
	c_slot_buf_675.resize(SLOT_BUF_675_LEN)
	c_slot_buf_675.fill(0)
	c_slot_buf_695 = []
	c_slot_buf_695.resize(SLOT_BUF_695_LEN)
	c_slot_buf_695.fill(0)


# @orig_method: 0x0077C3DA CRabbitCatchComponent::~CRabbitCatchComponent
# @c_ref: ca_part1.c:sub_77C3DA (L728886-728902)
func dispose() -> void:
	rabbits.clear()
	counter = null
	display = null
	headcount = null
	c_slot_buf_675.clear()
	c_slot_buf_695.clear()
	addons.clear()


# @c_ref: ca_part1.c:sub_77C66C (return 1), sub_77CA80 (respawn timer -> sound 131 + pkt 154), sub_77C8A5 (opcodes 175 & 179)
const PKT_RABBIT_SYNC_175: int = 175
const PKT_RABBIT_RESPAWN_179: int = 179
const PKT_REVIVE_COMPLETE_154: int = 154
const SOUND_RABBIT_REVIVE: int = 131
const DEFAULT_RESPAWN_MS: int = 4000

var respawn_timers_ms: Dictionary = {} # slot -> remaining_ms (this + 708)
var emitted_revive_packets: Array[int] = []
var emitted_sounds: Array[int] = []
var handled_rabbit_packets: Array[Dictionary] = []


# @orig_method: 0x0077C66C CRabbitCatchComponent::CanHandleBomberDeath
func can_handle_bomber_death(_bomber: Variant = null) -> bool:
	return true


# @orig_method: 0x0077CA80 CRabbitCatchComponent::Step
# @c_ref: ca_part1.c:sub_77CA80: updates respawn timers (this+708) -> sound 131 + pkt 154; ticks countdown (this+749)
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
		emitted_sounds.append(SOUND_RABBIT_REVIVE)
		emitted_revive_packets.append(s)
	super.step(delta_ms)


# @orig_method: 0x0077C8A5 CRabbitCatchComponent::OnPacket
# @c_ref: ca_part1.c:sub_77C8A5: opcode 175 (rabbit/bird sync 5x u16 + u8 -> sub_77D0D7) & opcode 179 (sub_77C672 respawn timer)
func on_packet(opcode: int, payload: Variant = null) -> bool:
	var data: Dictionary = payload as Dictionary if payload is Dictionary else {}
	if opcode == PKT_RABBIT_SYNC_175:
		handled_rabbit_packets.append({"opcode": opcode, "payload": data.duplicate()})
		return true
	if opcode == PKT_RABBIT_RESPAWN_179:
		var slot: int = int(data.get("slot", -1))
		if slot >= 0 and slot < SLOT_POOL_COUNT:
			respawn_timers_ms[slot] = int(data.get("delay_ms", DEFAULT_RESPAWN_MS))
		handled_rabbit_packets.append({"opcode": opcode, "slot": slot})
		return true
	return super.on_packet(opcode, payload)


# TODO_VERIFY: spawn_rabbits is a sim wrapper; exact packet/spawn logic not yet mapped to C
func spawn_rabbits(cells: Array[Vector2i]) -> void:
	enabled = true
	rabbits.clear()
	counter = RabbitCatchCounter.new()
	for i in range(cells.size()):
		var rab: GORabbit = GORabbit.new(80 + i)
		rab.spawn_at_cell(cells[i].x, cells[i].y)
		rabbits.append(rab)
	headcount.set_remaining(rabbits.size())
	display.update_captured(0, target_catches)


# TODO_VERIFY: step_rabbits is a sim wrapper; capture/win conditions require C verification
func step_rabbits(bombers: Array[GOBomber]) -> int:
	if not enabled:
		return -1
	var rem: int = 0
	for rab: GORabbit in rabbits:
		if not rab.is_valid or rab.captured:
			continue
		var rc: Vector2i = rab.get_grid_cell()
		var caught_now: bool = false
		for b: GOBomber in bombers:
			if b != null and not b.is_dead and b.get_grid_cell() == rc:
				if rab.capture(b.player_slot):
					counter.increment(b.player_slot)
					caught_now = true
					break
		if not caught_now:
			rem += 1
	headcount.set_remaining(rem)
	display.update_captured(counter.total_caught, target_catches)
	if counter.get_slot_count(0) >= target_catches or rem == 0:
		return GameplayEnums.EGameResult.RESULT_WIN if counter.get_slot_count(0) > 0 else GameplayEnums.EGameResult.RESULT_DRAW
	return -1

