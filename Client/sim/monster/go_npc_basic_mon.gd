# @orig_class: CGONpcBasicMon
# @c_ref: sub_75ED92, sub_75F186, sub_75D1DE (freeze), sub_75D2B8 (unfreeze), pkt 125/24, 5000ms, SFX 290
# @status: done
class_name GONpcBasicMon
extends GONpcObject

const FREEZE_DURATION_MS: int = 5000
const PACKET_OP_MON_FREEZE: int = 125
const PACKET_SUBOP_FREEZE: int = 24
const SFX_FREEZE: int = 290

var is_frozen: bool = false
var freeze_remaining_ms: int = 0
var last_freeze_sfx: int = -1
var emitted_freeze_packets: Array[Dictionary] = []


# @orig_method: 0x0075ED92 CGONpcBasicMon::CGONpcBasicMon
func _init(p_id: int = 1) -> void:
	super._init(p_id, "BasicMon", 1, 2.0, false)
	collide_strategy = BasicMonCollider.new()
	bind_template("Monster/BasicMon", -1, [])
	is_frozen = false
	freeze_remaining_ms = 0
	last_freeze_sfx = -1
	emitted_freeze_packets = []


# @c_ref: sub_75D1DE (freeze NPC via pkt 125/24, 5000 ms timer, SFX 290)
func freeze(duration_ms: int = FREEZE_DURATION_MS) -> Dictionary:
	is_frozen = true
	freeze_remaining_ms = maxi(0, duration_ms)
	last_freeze_sfx = SFX_FREEZE
	var pkt: Dictionary = {
		"opcode": PACKET_OP_MON_FREEZE,
		"subop": PACKET_SUBOP_FREEZE,
		"frozen": true,
		"duration_ms": freeze_remaining_ms,
		"sfx_id": SFX_FREEZE,
	}
	emitted_freeze_packets.append(pkt)
	return pkt


# @c_ref: sub_75D2B8 (unfreeze NPC)
func unfreeze() -> Dictionary:
	is_frozen = false
	freeze_remaining_ms = 0
	var pkt: Dictionary = {
		"opcode": PACKET_OP_MON_FREEZE,
		"subop": PACKET_SUBOP_FREEZE,
		"frozen": false,
		"duration_ms": 0,
	}
	emitted_freeze_packets.append(pkt)
	return pkt


func step_freeze_timer(delta_ms: int) -> bool:
	if not is_frozen:
		return false
	freeze_remaining_ms = maxi(0, freeze_remaining_ms - maxi(0, delta_ms))
	if freeze_remaining_ms == 0:
		unfreeze()
		return true
	return false


# @orig_method: 0x0075F186 CGONpcBasicMon::StepBasic
func step_basic(grid: TileGrid, bombers: Array[GOBomber]) -> void:
	if is_frozen:
		step_freeze_timer(GameObject.TICK_MS)
		return
	step_monster(grid, bombers)
