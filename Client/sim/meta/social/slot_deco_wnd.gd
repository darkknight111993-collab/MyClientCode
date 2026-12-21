# @orig_class: CSlotDecoWnd
# @c_ref: game_slot_matrix.md, myinfo_dialog_matrix.md (CSlotDecoWnd 5x2 grid + Ladder checkbox)
# @status: done
class_name SlotDecoWnd
extends UIDialog

const GRID_COLS: int = 5
const GRID_ROWS: int = 2
const SLOT_COUNT: int = 10

var preview_slot: GameSlot = null
var ladder_checkbox_enabled: bool = true
var equipped_deco_ids: Array[int] = []


# @c_ref: CSlotDecoWnd::CSlotDecoWnd
func _init() -> void:
	super._init()
	preview_slot = GameSlot.new(0)
	ladder_checkbox_enabled = true
	equipped_deco_ids = []
	equipped_deco_ids.resize(SLOT_COUNT)
	equipped_deco_ids.fill(-1)


func set_ladder_visible(enabled: bool) -> void:
	ladder_checkbox_enabled = enabled


func equip_slot_deco(slot_idx: int, layer_idx: int, item_num: int) -> bool:
	if slot_idx < 0 or slot_idx >= SLOT_COUNT:
		return false
	equipped_deco_ids[slot_idx] = item_num
	if layer_idx >= 0 and preview_slot != null and preview_slot.slot_decorator != null:
		preview_slot.slot_decorator.set_slot_layer(layer_idx, item_num)
	return true
