# @note: Godot-only synthetic shared base class (no CGOTileBox RTTI in ca.exe; real classes extend CGOTileFixed).
# @status: done
class_name GOTileBox
extends GOTileFixed

const PEEK_MAX_ALPHA_STEP: int = 16
const BREAK_TIMER_START: int = 14
const MAX_DAMAGE_THRESHOLD: int = 255

var box_movability: int = MapEnums.EBoxMovability.BOX_FIXED
var item_drop_slot_id: int = -1
var item_type_id: int = -1
var peek_visible: bool = false
var broken: bool = false
var peek_alpha_step: int = 0
var peek_phase: int = 0
var damage_count: int = 0
var destroy_effect: String = ""
var break_style: int = 0
var drop_trigger_flag: int = 0
var break_timer: int = -1
var item_preview_icon_id: int = 0

var _tile_grid_ref: TileGrid = null
var spawned_items: Array[Dictionary] = []
var cleared_item_slots: Array[int] = []
var break_events: Array[Dictionary] = []


func _init() -> void:
	super._init()
	box_movability = MapEnums.EBoxMovability.BOX_FIXED
	item_drop_slot_id = -1
	item_type_id = -1
	peek_visible = false
	broken = false
	peek_alpha_step = 0
	peek_phase = 0
	damage_count = 0
	destroy_effect = ""
	break_style = 0
	drop_trigger_flag = 0
	break_timer = -1
	item_preview_icon_id = 0


# @orig_method: 0x005BF1B3 CGOTileFixedBox::NextHitState
static func step_hit_state(cur_state: int) -> int:
	var st: int = s32(cur_state)
	if st < 1:
		return 2
	if (st & 1) != 0:
		return s32(st + 1)
	return st


func _step_break_timer() -> void:
	if break_timer < 0:
		return
	if break_timer == BREAK_TIMER_START:
		set_state_and_reset(step_hit_state(get_state()))
	elif break_timer == 0:
		var target_st: int = maxi(1 - 2 * damage_count + _template_states.size(), 1)
		set_state_and_reset(target_st)
	break_timer = s32(break_timer - 1)


func _step_peek_phase() -> void:
	if peek_phase == 1:
		peek_alpha_step = s32(peek_alpha_step + 1)
		if peek_alpha_step >= PEEK_MAX_ALPHA_STEP:
			peek_alpha_step = PEEK_MAX_ALPHA_STEP
			peek_visible = false
			peek_phase = 2
	elif peek_phase == 2:
		peek_alpha_step = s32(peek_alpha_step - 1)
		if peek_alpha_step <= 0:
			peek_alpha_step = 0
			peek_phase = 0
