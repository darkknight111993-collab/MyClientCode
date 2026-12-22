# @orig_class: CBomberDecoDlg
# @status: done
class_name BomberDecoDlg
extends UIDialog

const DECO_BUTTON_COUNT: int = 6
const DECO_TAB_COUNT: int = 3
const BTN_ID_EXIT: int = 2
const SPRITE_BT_EXIT: String = "MyInfo/MP_BtExit"
const SPRITE_MP_IMG: String = "MyInfo/MP_Img"

var selected_slot_index: int = -1
var selected_item_id: int = -1
var active_tab_index: int = 0
var preview_character_id: int = GameplayEnums.ECharacterId.CHAR_C00
var equipped_deco_slots: Dictionary = {}
var deco_button_states: Array[int] = [0, 0, 0, 0, 0, 0]


# @orig_method: 0x008709F4 CBomberDecoDlg::CBomberDecoDlg
func _init(p_char_id: int = GameplayEnums.ECharacterId.CHAR_C00) -> void:
	super._init()
	preview_character_id = p_char_id
	selected_slot_index = -1
	selected_item_id = -1
	active_tab_index = 0
	equipped_deco_slots = {}
	deco_button_states = [0, 0, 0, 0, 0, 0]


# @orig_method: 0x00870793 CBomberDecoDlg::~CBomberDecoDlg
func close() -> void:
	equipped_deco_slots.clear()
	selected_slot_index = -1
	selected_item_id = -1
	super.close()


func select_tab(tab_index: int) -> void:
	if tab_index >= 0 and tab_index < DECO_TAB_COUNT:
		active_tab_index = tab_index


func equip_deco(slot_index: int, item_id: int) -> void:
	selected_slot_index = slot_index
	selected_item_id = item_id
	equipped_deco_slots[slot_index] = item_id
	if slot_index >= 0 and slot_index < DECO_BUTTON_COUNT:
		deco_button_states[slot_index] = item_id
