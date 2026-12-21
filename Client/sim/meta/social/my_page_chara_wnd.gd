# @orig_class: CMyPageCharaWnd
# @c_ref: character_costume_matrix.md §6.2, myinfo_dialog_matrix.md (sub_80B4F7, sub_80B5F8, sub_8284B6, sub_82855A, sub_827F52)
# @status: done
class_name MyPageCharaWnd
extends UIDialog

const PAPER_DOLL_SLOTS: int = 12
const CELL_SIZE: Vector2i = Vector2i(64, 57)
const GRID_COL_X: Array[int] = [253, 328, 403, 478]
const GRID_ROW_Y: Array[int] = [118, 196, 274]

# Resolved 4x3 paper-doll layout from sub_80B4F7 / sub_8284B6 (dword_E46040 table 5 AvatarDeco)
# & sub_82855A (dword_E46340 table 10 CharDeco) + sub_827F52 (slot 12 -> 10).
# Labels MP_CharSlot00..09 exist on cells 0..9; cells 10..11 have no label.
# Hidden (0,0,0,0) slots: AvatarDeco [0,7,8,9,12], table 10 [2,5,7].
const HIDDEN_AVATAR_DECO_SLOTS: Array[int] = [0, 7, 8, 9, 12]
const HIDDEN_CHAR_DECO_SLOTS: Array[int] = [2, 5, 7]
const UNKNOWN_VN_FXLANG_CHAR_SLOT_LABELS: String = "unknown_fxlang_mp_charslot_00_09"

const PAPER_DOLL_SLOT_MAP: Array[Dictionary] = [
	{"cell": 0,  "pos": Vector2i(253, 118), "label_key": "MP_CharSlot00", "avatar_slots": [1],     "char_deco_slots": []},
	{"cell": 1,  "pos": Vector2i(328, 118), "label_key": "MP_CharSlot01", "avatar_slots": [4, 11], "char_deco_slots": []},
	{"cell": 2,  "pos": Vector2i(403, 118), "label_key": "MP_CharSlot02", "avatar_slots": [6],     "char_deco_slots": [0, 1]},
	{"cell": 3,  "pos": Vector2i(478, 118), "label_key": "MP_CharSlot03", "avatar_slots": [5],     "char_deco_slots": []},
	{"cell": 4,  "pos": Vector2i(253, 196), "label_key": "MP_CharSlot04", "avatar_slots": [2, 10, 12], "char_deco_slots": []},
	{"cell": 5,  "pos": Vector2i(328, 196), "label_key": "MP_CharSlot05", "avatar_slots": [3],     "char_deco_slots": [3]},
	{"cell": 6,  "pos": Vector2i(403, 196), "label_key": "MP_CharSlot06", "avatar_slots": [],      "char_deco_slots": [4]},
	{"cell": 7,  "pos": Vector2i(478, 196), "label_key": "MP_CharSlot07", "avatar_slots": [],      "char_deco_slots": [6]},
	{"cell": 8,  "pos": Vector2i(253, 274), "label_key": "MP_CharSlot08", "avatar_slots": [],      "char_deco_slots": [9]},
	{"cell": 9,  "pos": Vector2i(328, 274), "label_key": "MP_CharSlot09", "avatar_slots": [],      "char_deco_slots": [8]},
	{"cell": 10, "pos": Vector2i(403, 274), "label_key": "",              "avatar_slots": [],      "char_deco_slots": [10]},
	{"cell": 11, "pos": Vector2i(478, 274), "label_key": "",              "avatar_slots": [],      "char_deco_slots": [11]},
]

var slot_items: Array[UserItem] = []
var avatar_ctx: AvatarContextMyInfo = null


# @c_ref: CMyPageCharaWnd::CMyPageCharaWnd
func _init(p_ctx: AvatarContextMyInfo = null) -> void:
	super._init()
	avatar_ctx = p_ctx if p_ctx != null else AvatarContextMyInfo.new()
	slot_items = []
	slot_items.resize(PAPER_DOLL_SLOTS)
	for i in range(PAPER_DOLL_SLOTS):
		slot_items[i] = null


func bind_slot(slot_idx: int, item: UserItem) -> bool:
	if slot_idx < 0 or slot_idx >= PAPER_DOLL_SLOTS:
		return false
	slot_items[slot_idx] = item
	return true


# @c_ref: sub_8284B6, sub_82855A, sub_827F52
static func get_slot_binding(cell_idx: int) -> Dictionary:
	if cell_idx < 0 or cell_idx >= PAPER_DOLL_SLOT_MAP.size():
		return {}
	return PAPER_DOLL_SLOT_MAP[cell_idx]
