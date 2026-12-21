# @orig_class: CGONpcBasicMon
# @c_ref: sub_75ED92, sub_75F186, sub_75E814 (all 21 sub-codes v3), sub_75D1DE/75D2B8, vtable+368/+372/+480..+500 (game_unknown_13)
# @status: done
class_name GONpcBasicMon
extends GONpcObject

const FREEZE_DURATION_MS: int = 5000
const PACKET_OP_MON_FREEZE: int = 125
const PACKET_SUBOP_FREEZE: int = 24
const SFX_KICKED_EFFECT: int = 232
const SFX_SPECIAL_SUBCODE_35: int = 286
const SFX_FREEZE: int = 290
const HIT_FLASH_TICKS: int = 16

# Resolved game_unknown_13: CGONpcBasicMon vtable slots
const VTABLE_368_FREEZE_ON_NOOP: String = "nullsub_2016"
const VTABLE_372_UNFREEZE_OFF: String = "sub_75C92A"
const ATTACK_ANIM_VTABLE_OFFSETS: Dictionary = {
	480: 11, # dir + 11
	484: 15, # dir + 15
	488: 19, # dir + 19
	492: 27, # dir + 27
	496: 23, # dir + 23
	500: 31, # fixed state 31
}

var is_frozen: bool = false
var freeze_remaining_ms: int = 0
var hit_flash_ticks: int = 0
var hidden_flag: bool = false
var last_freeze_sfx: int = -1
var last_subcode_v3: int = -1
var emitted_freeze_packets: Array[Dictionary] = []


# @orig_method: 0x0075ED92 CGONpcBasicMon::CGONpcBasicMon
func _init(p_id: int = 1) -> void:
	super._init(p_id, "BasicMon", 1, 2.0, false)
	collide_strategy = BasicMonCollider.new()
	bind_template("Monster/BasicMon", -1, [])
	is_frozen = false
	freeze_remaining_ms = 0
	hit_flash_ticks = 0
	hidden_flag = false
	last_freeze_sfx = -1
	last_subcode_v3 = -1
	emitted_freeze_packets = []


# @c_ref: vtable+480..+500 (resolved attack animation state calculation)
static func compute_attack_anim_state(vtable_offset: int, dir: int) -> int:
	if vtable_offset == 500:
		return 31
	if ATTACK_ANIM_VTABLE_OFFSETS.has(vtable_offset):
		return dir + int(ATTACK_ANIM_VTABLE_OFFSETS[vtable_offset])
	return dir


# @c_ref: sub_75E814 (all 21 resolved sub-codes v3, game_unknown_13)
func handle_pattern_subcode(subcode: int, payload: Dictionary = {}) -> Dictionary:
	last_subcode_v3 = subcode
	var action: String = PatternHandler.describe_subcode(subcode)
	match subcode:
		PatternHandler.SUBCODE_HP_HIT:
			if payload.has("hp"):
				hp = maxi(0, int(payload["hp"]))
		PatternHandler.SUBCODE_HIT_FLASH:
			hit_flash_ticks = HIT_FLASH_TICKS
		PatternHandler.SUBCODE_STATE_BYTE:
			if payload.has("state"):
				set_state(int(payload["state"]))
		PatternHandler.SUBCODE_SHOW_HIDE:
			hidden_flag = not bool(payload.get("visible", true))
		PatternHandler.SUBCODE_VANISH:
			set_valid(false)
		PatternHandler.SUBCODE_KICKED_EFFECT:
			last_freeze_sfx = SFX_KICKED_EFFECT
		PatternHandler.SUBCODE_POS:
			set_pos(int(payload.get("x", pos_x)), int(payload.get("y", pos_y)))
		PatternHandler.SUBCODE_FREEZE_TOGGLE:
			if bool(payload.get("freeze", true)):
				freeze(int(payload.get("duration_ms", FREEZE_DURATION_MS)))
			else:
				unfreeze()
		PatternHandler.SUBCODE_SFX_286:
			last_freeze_sfx = SFX_SPECIAL_SUBCODE_35
		_:
			pass
	return {
		"subcode": subcode,
		"known": PatternHandler.is_known_subcode(subcode),
		"action": action,
	}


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
	if hit_flash_ticks > 0:
		hit_flash_ticks -= 1
	if is_frozen:
		step_freeze_timer(GameObject.TICK_MS)
		return
	step_monster(grid, bombers)
