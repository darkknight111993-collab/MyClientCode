# @orig_class: CRegisterItemDlg
# @c_ref: sub_85FF9C (init buttons), RTTI 0xE47928
# @status: partial
class_name RegisterItemDlg
extends UIDialog

const BTN_ID_CLEAR_PREVIEW: int = 6200 # kIdBtClearPreview (528, 311)
const BTN_ID_RESET_PREVIEW: int = 6201 # kIdBtResetPreview (528, 287)
const BTN_ID_SEARCH: int = 6202        # kIdBtSearch       (470, 46)
const BTN_ID_REGISTER_ITEM: int = 6203 # kIdBtRegisterItem (557, 509)
const BTN_ID_CHANGE_LUCCI: int = 6204  # kIdBtChangeLucci  (621, 382)

const SPRITE_BT_HIDE: String = "Shop/S_BtHide"                     # 0x00C6D2A4
const SPRITE_BT_UNDO: String = "Shop/S_BtUndo"                     # 0x00C6D280
const SPRITE_BT_SEARCH: String = "Shop/S_BtSearch"                 # 0x00C6D25C
const SPRITE_BT_REGISTER: String = "UserMarket/UM_BtItemRegistration" # 0x00C73EF8
const SPRITE_BT_LUCCI: String = "UserMarket/UM_BtLucci"            # 0x00C73ECC

const BUTTON_DEFS: Array[Dictionary] = [
	{"id": BTN_ID_CLEAR_PREVIEW, "name": "kIdBtClearPreview", "sprite": SPRITE_BT_HIDE, "x": 528, "y": 311},
	{"id": BTN_ID_RESET_PREVIEW, "name": "kIdBtResetPreview", "sprite": SPRITE_BT_UNDO, "x": 528, "y": 287},
	{"id": BTN_ID_SEARCH, "name": "kIdBtSearch", "sprite": SPRITE_BT_SEARCH, "x": 470, "y": 46},
	{"id": BTN_ID_REGISTER_ITEM, "name": "kIdBtRegisterItem", "sprite": SPRITE_BT_REGISTER, "x": 557, "y": 509},
	{"id": BTN_ID_CHANGE_LUCCI, "name": "kIdBtChangeLucci", "sprite": SPRITE_BT_LUCCI, "x": 621, "y": 382},
]
