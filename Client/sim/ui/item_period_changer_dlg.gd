# @orig_class: CItemPeriodChangerDlg
# @c_ref: sub_633328 (init controls), RTTI 0xE339E4
# @status: partial
class_name ItemPeriodChangerDlg
extends UIDialog

const BTN_ID_OK: int = 8000     # Etc/BtOk      (84, 433)
const BTN_ID_CANCEL: int = 2    # Etc/BtCancel  (200, 433)
const BTN_ID_LEFT: int = 8001   # Shop/S_BtScrLeft (105, 305)

const SPRITE_BT_OK: String = "Etc/BtOk"
const SPRITE_BT_CANCEL: String = "Etc/BtCancel"
const SPRITE_BT_SCR_LEFT: String = "Shop/S_BtScrLeft"
const SPRITE_BT_SCR_RIGHT: String = "Shop/S_BtScrRight"

const KEY_TIP: String = "ItemPeriodChangeTip"
const KEY_ITEM_NAME: String = "ItemPeriodChangeDlg_ItemName"
const KEY_CATEGORY_1: String = "ItemPeriodChangeDlg_Category1"
const KEY_CATEGORY_2: String = "ItemPeriodChangeDlg_Category2"
const KEY_COUPON_DATE: String = "ItemPeriodChangeDlg_CouponDate"

const BUTTON_DEFS: Array[Dictionary] = [
	{"id": BTN_ID_OK, "name": "OK Button", "sprite": SPRITE_BT_OK, "x": 84, "y": 433},
	{"id": BTN_ID_CANCEL, "name": "Cancel Button", "sprite": SPRITE_BT_CANCEL, "x": 200, "y": 433},
	{"id": BTN_ID_LEFT, "name": "Button Left", "sprite": SPRITE_BT_SCR_LEFT, "x": 105, "y": 305},
]
