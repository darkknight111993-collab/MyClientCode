# @orig_class: CTakeCareOfEventComponent
# @c_ref: ca_part1.c:sub_675D79 (0x00675D79, L509657-509674 ctor), sub_675DE0 (0x00675DE0, L509677-509681 dtor)
# @status: partial
class_name TakeCareOfEventComponent
extends RefCounted

# NOTE: Verified from sub_675D79 — CTakeCareOfEventComponent is a standalone root class,
# NOT a subclass of CComponent (no sub_73D1FF call, no this[2] secondary vtable).
const SLOT_COUNT: int = 36
const SLOT_ENTRY_SIZE_BYTES: int = 28
const SLOT_PTR_TABLE_BYTES: int = 288 # 36 * 8B at this+254

const UNKNOWN_EVENT_THRESHOLDS: String = "UNKNOWN_SERVER_TAKECAREOFEVENT_THRESHOLDS"

# Exact layout initialized in sub_675D79 (L509662-509673)
var c_field_1: int = 0
var c_slots: Array = [] # 36 entries of 28B (sub_9DC18E)
var c_slot_refs: Array = [] # 36 zeroed pairs (8B each, 288B total at this+254)


# @orig_method: 0x00675D79 CTakeCareOfEventComponent::CTakeCareOfEventComponent
# @c_ref: ca_part1.c:sub_675D79 (L509657-509674)
func _init() -> void:
	c_field_1 = 0
	c_slots = []
	c_slots.resize(SLOT_COUNT)
	c_slot_refs = []
	c_slot_refs.resize(SLOT_COUNT)
	for i: int in range(SLOT_COUNT):
		c_slots[i] = null
		c_slot_refs[i] = null


# @c_ref: Drive vtables.txt CTakeCareOfEventComponent (+0=sub_676259, +4=sub_675563); subclasses Cat (+4=sub_676C98), Dog (+4=sub_6767B4)
# TODO_VERIFY: exact pet-care step thresholds & asset table inside sub_676C98 / sub_6767B4.
var step_event_cb: Callable = Callable()


# @orig_method: 0x00675DE0 CTakeCareOfEventComponent::~CTakeCareOfEventComponent
# @c_ref: ca_part1.c:sub_675DE0 (L509677-509681): tears down 36x28B array at this+2 via sub_9DC12B
func dispose() -> void:
	c_slots.clear()
	c_slot_refs.clear()
	c_field_1 = 0

