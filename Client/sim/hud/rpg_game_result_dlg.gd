# @orig_class: CRPGGameResultDlg
# @c_ref: ca_part1.c:sub_603A29 (0x00603A29 ctor, L424714-424827), sub_6038A6 (0x006038A6 dtor, L424637-424647), sub_603938 (0x00603938 result header init, L424656-424680), sub_603CBD (0x00603CBD reward slot formatter, L424830-424885)
# @status: partial
class_name RPGGameResultDlg
extends UIDialog

const ORIG_VTABLE_ADDR: int = 0x00C3E88C
const ORIG_SUB_VTABLE_144: int = 0x00C3E860
const ORIG_SUB_VTABLE_208: int = 0x00C3E73C
const ORIG_RTTI_TD_ADDR: int = 0x00E31900
const ORIG_SIZE_BYTES: int = 3616

# Verified layout constants from sub_603A29 / sub_603938 / sub_603CBD (ca_part1.c)
const RESULT_HEADER_DEFAULT_MODE: int = 2       # *header = 2 in sub_603938
const RESULT_HEADER_DEFAULT_SLOT: int = 255     # header[3] = 255, header[9] = 255 in sub_603938
const SLOT_INDEX_COUNT: int = 12                # memset(this + 3072, 0xFF, 0x30) -> 12 x int32 = -1
const REWARD_SLOT_COUNT: int = 12               # 12 x 32B (0x20) copied into this + 3120
const REWARD_SLOT_STRIDE: int = 32
const REWARD_QTY_CAP: int = 99999               # *v5 && *v5 < 99999 in sub_603CBD
const WND_DEFAULT_METRIC: int = 0x10000000      # v26[9..12] = 0x10000000 in sub_603A29
const WND_STYLE_TYPE: int = 2                   # v28 = 2 in sub_603A29

# Verified C literal symbol references in sub_603A29 / sub_603CBD (verified in assets_compact.txt):
#   aRpgRpgResultdl -> "RPG/RPG_ResultDlg" (fx/RPG/RPG_ResultDlg/ [MS])
#   aRpgResultDialo, aRpggameresultq, aRpgresultwinit, aRpgresultwinit_0 (UI/string table keys)

# Singleton pointer analog (dword_E6402C = this in sub_603A29, cleared to 0 in sub_6038A6)
static var active_instance: RPGGameResultDlg = null

# Exact C scalar/array layout (sub_603A29 / sub_603938)
var open_tick: int = 0                 # this[53] = sub_8F2ADB(dword_E6092C)
var c_field_54: int = 0                # this[54] = 0
var c_field_55: int = 0                # this[55] = (a3[0] == 0 ? 1 : 0)
var slot_indices: Array[int] = []      # this + 3072: 12 x int32 initialized to -1
var reward_slots: Array[Dictionary] = [] # this + 3120: 12 x 32B entries
var result_header: Dictionary = {}     # this[876] via sub_603938
var quest_messages: Array[String] = [] # this[891] via sub_41C229 / freed via sub_41BD83
var c_field_895: int = 0               # this[895] = 0
var c_field_896: int = 0               # this[896] = 0
var c_field_897: int = 0               # this[897] = 0
var c_field_898: int = 0               # this[898] = 0
var c_field_899: int = 0               # this[899] = 0
var c_field_901: int = 0               # this[901] = 0
var c_field_902: int = 0               # this[902] = 0
var c_field_903: int = 0               # this[903] = 0

# Local sim compatibility fields (used by test_matrix_batches_004_019.gd)
var stage_cleared: bool = false
var reward_exp: int = 0
var reward_items: Array[RPGItem] = []


# @orig_method: 0x00603A29 CRPGGameResultDlg::CRPGGameResultDlg
# @c_ref: ca_part1.c:sub_603A29 (L424714-424827), sub_603938 (L424656-424680)
func _init() -> void:
	super._init()
	active_instance = self
	open_tick = 0
	c_field_54 = 0
	c_field_55 = 0
	slot_indices = []
	for _i: int in range(SLOT_INDEX_COUNT):
		slot_indices.append(-1)
	reward_slots = []
	for _i: int in range(REWARD_SLOT_COUNT):
		reward_slots.append({})
	result_header = {
		"field_0": RESULT_HEADER_DEFAULT_MODE,
		"field_3": RESULT_HEADER_DEFAULT_SLOT,
		"field_9": RESULT_HEADER_DEFAULT_SLOT,
		"byte_56": 0,
	}
	quest_messages = []
	c_field_895 = 0
	c_field_896 = 0
	c_field_897 = 0
	c_field_898 = 0
	c_field_899 = 0
	c_field_901 = 0
	c_field_902 = 0
	c_field_903 = 0
	stage_cleared = false
	reward_exp = 0
	reward_items = []


# @orig_method: 0x006038A6 CRPGGameResultDlg::~CRPGGameResultDlg
# @c_ref: ca_part1.c:sub_6038A6 (L424637-424647)
func dispose() -> void:
	quest_messages.clear()
	reward_slots.clear()
	if active_instance == self:
		active_instance = null


# @orig_method: 0x00603CBD CRPGGameResultDlg::FormatRewardSlot
# @c_ref: ca_part1.c:sub_603CBD (L424830-424885)
# Returns whether slot has a finite quantity (< 99999) for aRpgresultwinit vs aRpgresultwinit_0.
func has_finite_reward_quantity(qty: int) -> bool:
	return qty > 0 and qty < REWARD_QTY_CAP


# TODO_VERIFY: local sim helper; full UI control binding & sub_603CBD rendering not yet ported.
func set_rpg_result(p_cleared: bool, p_exp: int, p_items: Array[RPGItem] = []) -> void:
	stage_cleared = p_cleared
	reward_exp = maxi(0, p_exp)
	reward_items = p_items.duplicate()
	open()
