# @orig_class: CGOBomber (embedded absorbed-item slot at +9896; no standalone .?AVCGOFieldItem@@ in ca.exe RTTI)
# @c_ref: ca_part1.c:sub_595F46, sub_5B5828, sub_5A700B (layers 3 & 8), sub_599099
# @status: done
class_name GOFieldItem
extends GameObject

# Resolved .rdata tables from ca_unpacked.exe (bomber_tree_matrix.md §4.2)
const HELD_SCALE: float = 0.55        # dbl_C34088 @ 0x00C34088 (sub_599099)
const HELD_X_OFFSET: int = 12         # drawn at (x + 12, y)
const HELD_ALPHA: int = 153           # 0x99 alpha when bomber holds field item

# byte_E2E8E8 @ 0x00E2E8E8 (4x9 behind-body mask, index = 9 * item_kind + frame)
const BEHIND_BODY_MASK_E2E8E8: Array[int] = [
	1, 1, 1, 1, 1, 0, 0, 0, 0, # item_kind 0
	1, 1, 1, 1, 1, 1, 1, 1, 1, # item_kind 1
	1, 1, 1, 1, 1, 0, 0, 0, 0, # item_kind 2
	1, 1, 1, 1, 1, 0, 0, 0, 0, # item_kind 3
]

# byte_E2E8C4 @ 0x00E2E8C4 (4x9 blit mode: 1=sub_A270D0, 0=sub_A270C0)
const BLIT_MODE_E2E8C4: Array[int] = [
	1, 1, 1, 1, 1, 1, 1, 0, 0, # item_kind 0
	1, 1, 1, 1, 1, 1, 1, 1, 1, # item_kind 1
	1, 1, 1, 1, 1, 1, 1, 0, 0, # item_kind 2
	1, 1, 1, 1, 1, 1, 1, 0, 0, # item_kind 3
]

# dword_E2E810 @ 0x00E2E810 (4x9 int32 X offset in px)
const X_OFFSET_E2E810: Array[int] = [
	12, 12, 12, 5, 5, -8, -8, -16, -16, # item_kind 0
	12, 12, 12, 10, 10, 7, 7, 5, 5,     # item_kind 1
	12, 12, 12, 13, 13, 20, 20, 27, 27, # item_kind 2
	12, 12, 12, 10, 10, 7, 7, 5, 5,     # item_kind 3
]

# dbl_E2E910 @ 0x00E2E910 (double[9] W/H scale per frame 0..8)
const FRAME_SCALE_E2E910: Array[float] = [
	0.55, 0.55, 0.55, 0.65, 0.65, 0.9, 0.9, 1.0, 1.0,
]

const MAX_ABSORB_FRAMES: int = 9 # frame index 0..8 (this[2473])
const MAX_ITEM_KINDS: int = 4

var item_kind: int = -1
var absorb_frame: int = 0
var active: bool = false
var sprite_path: String = ""
# Optional runtime override dictionaries (fall back to resolved .rdata tables above)
var behind_mask_table: Dictionary = {}
var x_offset_table: Dictionary = {}


# @c_ref: CGOFieldItem::CGOFieldItem
func _init() -> void:
	super._init()
	item_kind = -1
	absorb_frame = 0
	active = false
	sprite_path = ""


# @c_ref: sub_595F46, sub_5B5828 (start absorbed field item draw on bomber)
func start_absorb(p_item_kind: int, p_sprite_path: String = "") -> void:
	item_kind = p_item_kind
	absorb_frame = 0
	active = true
	sprite_path = p_sprite_path.strip_edges()
	set_valid(true)


# @c_ref: sub_5A700B (step 0..8)
func step_absorb() -> bool:
	if not active:
		return false
	absorb_frame += 1
	if absorb_frame >= MAX_ABSORB_FRAMES:
		stop_absorb()
		return false
	return true


func stop_absorb() -> void:
	active = false
	item_kind = -1
	absorb_frame = 0
	set_valid(false)


# @c_ref: sub_5A700B layer 3 (behind body when byte_E2E8E8[9*item+f] == 1) vs layer 8 (in front)
func is_drawn_behind_body() -> bool:
	if not active or item_kind < 0 or item_kind >= MAX_ITEM_KINDS:
		return false
	var f: int = clampi(absorb_frame, 0, MAX_ABSORB_FRAMES - 1)
	var key: int = 9 * item_kind + f
	if behind_mask_table.has(key):
		return int(behind_mask_table[key]) == 1
	return BEHIND_BODY_MASK_E2E8E8[key] == 1


# @c_ref: byte_E2E8C4 (1=sub_A270D0, 0=sub_A270C0)
func get_blit_mode() -> int:
	if not active or item_kind < 0 or item_kind >= MAX_ITEM_KINDS:
		return 0
	var f: int = clampi(absorb_frame, 0, MAX_ABSORB_FRAMES - 1)
	return BLIT_MODE_E2E8C4[9 * item_kind + f]


# @c_ref: dword_E2E810 (X offset px)
func get_draw_x_offset() -> int:
	if not active or item_kind < 0 or item_kind >= MAX_ITEM_KINDS:
		return 0
	var f: int = clampi(absorb_frame, 0, MAX_ABSORB_FRAMES - 1)
	var key: int = 9 * item_kind + f
	if x_offset_table.has(key):
		return int(x_offset_table[key])
	return X_OFFSET_E2E810[key]


# @c_ref: dbl_E2E910 (W/H scale per absorb frame 0..8)
func get_draw_scale() -> float:
	if not active:
		return HELD_SCALE
	var f: int = clampi(absorb_frame, 0, MAX_ABSORB_FRAMES - 1)
	return FRAME_SCALE_E2E910[f]
