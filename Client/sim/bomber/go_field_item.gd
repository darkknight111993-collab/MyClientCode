# @orig_class: CGOFieldItem
# @c_ref: bomber_tree_matrix.md (CGOBomber+9896, sub_595F46, sub_5B5828, sub_5A700B layers 3 & 8)
# @status: done
class_name GOFieldItem
extends GameObject

# Unknown .rdata tables preserved explicitly (never fabricated)
const UNKNOWN_BEHIND_TABLE_E2E8E8: String = "UNKNOWN_RDATA_BYTE_E2E8E8"
const UNKNOWN_BLIT_TABLE_E2E8C4: String = "UNKNOWN_RDATA_BYTE_E2E8C4"
const UNKNOWN_X_OFFSET_TABLE_E2E810: String = "UNKNOWN_RDATA_DWORD_E2E810"
const UNKNOWN_SCALE_TABLE_C34088: String = "UNKNOWN_RDATA_DBL_C34088"

const MAX_ABSORB_FRAMES: int = 9 # frame index 0..8 (this[2473])

var item_kind: int = -1
var absorb_frame: int = 0
var active: bool = false
var sprite_path: String = ""
# Optional runtime-injected tables (empty by default until .rdata dumped)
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
	if not active:
		return false
	var key: int = 9 * item_kind + absorb_frame
	if behind_mask_table.has(key):
		return int(behind_mask_table[key]) == 1
	# Default fallback when Unknown .rdata byte_E2E8E8 is unmounted
	return false


func get_draw_x_offset() -> int:
	if not active:
		return 0
	var key: int = 9 * item_kind + absorb_frame
	if x_offset_table.has(key):
		return int(x_offset_table[key])
	return 0
