# @orig_class: CFighterOfLegendComponent
# @c_ref: ca_part1.c:sub_489E65 (0x00489E65, L111191-111208 ctor, code_0051.c), sub_489EEF (0x00489EEF, L111217-111222 dtor), factory case 26 (L674576)
# @status: partial
class_name FighterOfLegendComponent
extends AIBattleComponent

# Verified from ca_part1.c:L674576 (factory case 26) and sub_489E65 (L111206: sub_7B96F0(3))
const MODE_ID: int = 26
const MODE_SUB_FLAG: int = 3

# Exact fields initialized in sub_489E65 (L111198-111206): this[26], this[27] = 0; 56B subobj via sub_7B9701()
# TODO_VERIFY: concrete class for 56B sub_7B9701() is not yet mapped in GDScript.
var c_subobj_26: Variant = null
var c_field_27: int = 0
var mode_sub_flag: int = 0


# @orig_method: 0x00489E65 CFighterOfLegendComponent::CFighterOfLegendComponent
# @c_ref: ca_part1.c:sub_489E65 (L111191-111208): calls sub_785845(a2) (CAIBattleComponent)
func _init() -> void:
	super._init(MODE_ID, "CFighterOfLegendComponent")
	c_subobj_26 = null
	c_field_27 = 0
	mode_sub_flag = MODE_SUB_FLAG


# @c_ref: ca_part1.c:sub_7815EF (+100=1), sub_7856F3 (+64: 13 opcodes + fallthrough sub_73C6B2), sub_489F4C (+20 step)
const FOL_PACKET_OPCODES: Array[int] = [107, 151, 152, 155, 157, 158, 161, 195, 301, 317, 318, 348, 349]

var handled_fol_packets: Array[int] = []


# @orig_method: 0x007815EF CFighterOfLegendComponent::CanHandleBomberDeath (vtable+100)
func can_handle_bomber_death(_bomber: Variant = null) -> bool:
	return true


# @orig_method: 0x007856F3 CAIBattleComponent::OnPacket (inherited vtable+64)
# @c_ref: ca_part1.c:sub_7856F3: dispatches 13 opcodes (107..349), then always falls through to sub_73C6B2
func on_packet(opcode: int, payload: Variant = null) -> bool:
	var matched: bool = FOL_PACKET_OPCODES.has(opcode)
	if matched:
		handled_fol_packets.append(opcode)
	return super.on_packet(opcode, payload) or matched


# @orig_method: 0x00489EEF CFighterOfLegendComponent::~CFighterOfLegendComponent
# @c_ref: ca_part1.c:sub_489EEF (L111217-111222): releases this[27] (sub_401BFB), calls sub_785988()
func dispose() -> void:
	c_subobj_26 = null
	c_field_27 = 0
	active = false
	addons.clear()

